//
//  YcoreCmsFileUploadTask.m
//  YcHttpTool
//
//  Created by 苟欣 on 2018/1/2.
//  Copyright © 2018年 苟欣. All rights reserved.
//

#import "YcoreCmsFileUploadService.h"
#import "YcoreUploadObject.h"
#import "YcoreGetUploadIdService.h"
#import "YcoreGetProfileService.h"
#import "YcoreUploadFileChunkService.h"
#import "YcoreMergeFileService.h"
#import "YcoreGetMergeStateService.h"
#import "YcoreCmsConst.h"
#import "YcoreHttpManager.h"
#import "YcLogTool.h"
#import "YcoreUserManager.h"
@interface YcoreCmsFileUploadService ()<YcoreGetUploadIdServiceDelegate,YcoreGetProfileServiceDelegate,YcoreUploadFileChunkServiceDelegate,
YcoreMergeFileServiceDelegate,YcoreGetMergeStateServiceDelegate>

@property(nonatomic,strong)YcoreGetUploadIdService *getUploadIdService;//获取uploadid
@property(nonatomic,strong)YcoreGetProfileService *getProfileService;//获取profile
@property(nonatomic,strong)YcoreUploadFileChunkService *uploadFileChunkService;//上传某个分片
@property(nonatomic,strong)YcoreMergeFileService *mergeFileService;//提交合并文件的请求
@property(nonatomic,strong)YcoreGetMergeStateService *getMergeStateService;//获取merge的状态

/** 上传文件的大小 */
@property(nonatomic,assign)int64_t uploadFileSize;
/** 分块大小 */
@property(nonatomic,assign)int64_t blockSize;
/** 总的分块数 */
@property(nonatomic,assign)int totalBlockCount;

@property(nonatomic,strong)NSMutableArray *blockStateList;


@end

@implementation YcoreCmsFileUploadService

-(instancetype)initWithUploadObject:(YcoreUploadObject *)uploadObject {
    self = [super initWithUploadObject:uploadObject];
    if(self != nil){
        _getUploadIdService = [[YcoreGetUploadIdService alloc] initWithUploadObject:uploadObject];
        _getProfileService = [[YcoreGetProfileService alloc] initWithUploadObject:uploadObject];
        _uploadFileChunkService = [[YcoreUploadFileChunkService alloc] initWithUploadObject:uploadObject];
        _mergeFileService = [[YcoreMergeFileService alloc] initWithUploadObject:uploadObject];
        _getMergeStateService = [[YcoreGetMergeStateService alloc] initWithUploadObject:uploadObject];
        _getUploadIdService.delegate = self;
        _getProfileService.delegate = self;
        _uploadFileChunkService.delegate = self;
        _mergeFileService.delegate = self;
        _getMergeStateService.delegate = self;
        
        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(getNewCmsToken:) name:YcoreCmsGetNewCmsTokenNotification object:nil];
    }
    return self;
}

-(void)setCmsToken:(NSString *)cmsToken {
    [super setCmsToken:cmsToken];
    _getUploadIdService.cmsToken = cmsToken;
    _getProfileService.cmsToken = cmsToken;
    _uploadFileChunkService.cmsToken = cmsToken;
    _mergeFileService.cmsToken = cmsToken;
    _getMergeStateService.cmsToken = cmsToken;
}

-(void)setCmsTokenProvider:(id<YcoreCmsTokenProviderProtocol>)cmsTokenProvider {
    [super setCmsTokenProvider:cmsTokenProvider];
    _getUploadIdService.cmsTokenProvider = cmsTokenProvider;
    _getProfileService.cmsTokenProvider = cmsTokenProvider;
    _uploadFileChunkService.cmsTokenProvider = cmsTokenProvider;
    _mergeFileService.cmsTokenProvider = cmsTokenProvider;
    _getMergeStateService.cmsTokenProvider = cmsTokenProvider;
}

/** 停止上传 */
-(void)cancelUpload {
    NSURLSession *session = [YcoreHttpManager shareInstance].cmsSession;
    [session getTasksWithCompletionHandler:^(NSArray<NSURLSessionDataTask *> * _Nonnull dataTasks, NSArray<NSURLSessionUploadTask *> * _Nonnull uploadTasks, NSArray<NSURLSessionDownloadTask *> * _Nonnull downloadTasks) {
        for (NSURLSessionDataTask *dataTask in dataTasks) {
            [dataTask cancel];
        }
    }];
}


///开始上传
-(void)beginUpload {
    if(self.cmsTokenProvider == nil){
        NSLog(@"未设置cmsTokenProvider");
        return;
    }
    //如果cmstoken为空,那么去获取
    if(self.cmsToken == nil || [self.cmsToken isEqualToString:@""]){
        __weak typeof(self) weakSelf = self;
        [self.cmsTokenProvider getCmsTokenWithComleteBlock:^(NSString *cmsToken,NSError *err) {
            if(err != nil){//获取cmstoken失败,返回
                NSString *errMsg = [NSString stringWithFormat:@"获取cmsToken失败:%@",err.localizedDescription];
                [weakSelf failedUploadWithMsg:errMsg];
                return ;
            }
            weakSelf.cmsToken = cmsToken;//重写过set函数，所以其他service中的所有cmstoken都更新了
            //开始上传
            [weakSelf analyzeUploaObject];
        }];
    }else{//有token，开始上传
        [self analyzeUploaObject];
    }
}

/** 分析上传对象，看是新上传的还是需要续传 */
-(void)analyzeUploaObject {
    /**  获取文件大小 */
    NSFileManager * fileManager = [NSFileManager defaultManager];
    NSError * error = nil;
    NSDictionary *fileAttributes = [fileManager attributesOfItemAtPath:self.uploadObject.filePath error:&error];
    if(error != nil){
        NSString *errMsg = @"获取文件大小失败";
        [[YcLogTool logger] log:YcLogLevelError message:errMsg];
        [self failedUploadWithMsg:errMsg];
        return;
    }
    _uploadFileSize = [[fileAttributes objectForKey:NSFileSize] longLongValue];
    /**  确定分块大小和分片数量 */
    if(_uploadFileSize >= 1024 * 1024 *1024){//大于1G，
        _blockSize = 2 * 1024 * 1024;
    }else if(_uploadFileSize > 400 * 1024 *1024 && _uploadFileSize < 1024 * 1024 *1024){
        _blockSize =  1024 * 1024;
    }else{
        _blockSize = 512 * 1024;
    }
    _blockSize = (int64_t)[YcoreUserManager sharedInstance].uploadLimit;//后台配置分块大小
    _totalBlockCount = (int)(_uploadFileSize / _blockSize) + (_uploadFileSize % _blockSize != 0 ? 1:0);//块数
    /**  根据是否有uploadid，执行不同的操作 */
    NSString *uploadId = [[NSUserDefaults standardUserDefaults] stringForKey:self.uploadObject.objectId];
    if(uploadId == nil || [uploadId isEqualToString:@""]){//没有uploadid,去获取
        [_getUploadIdService getUploadIdWithFileSize:_uploadFileSize andChunkCount:_totalBlockCount];
    }else{//去调用getprofile
        [_getProfileService getProfileWithUploadId:uploadId];
    }
}


#pragma mark - delegate相关
#pragma mark  ---------getUploadId---------
/** 获取uploadid失败了，终止上传 */
-(void)getUploadIdFailedWithMsg:(NSString *)msg {
    [self failedUploadWithMsg:msg];
}
/** 获取到了某个responsecode */
-(void)getUploadIdWithResponseCode:(YcoreCmsResponseCode)responseCode andData:(id)data {
    if(responseCode == YcoreCmsResponseCodeSuccess){
        NSString *uploadId = data;
        [_getProfileService getProfileWithUploadId:uploadId];
    }
}

///上传失败
-(void)failedUploadWithMsg:(NSString *)msg {
    __weak typeof(self) weakSelf = self;
    dispatch_async(dispatch_get_main_queue(), ^{
        [weakSelf.delegate fileUploadFailedWithObjectId:weakSelf.uploadObject.objectId andMsg:msg];
    });
}
#pragma mark  ------getprofile------
/** 不能继续下去的错误 */
-(void)getProfileFailedWithMsg:(NSString *)msg {
    [self failedUploadWithMsg:msg];
}

/** profile找不到了，需要重新获取uploadid */
-(void)getProfileFailedWithProfileNotExist {
    [_getUploadIdService getUploadIdWithFileSize:_uploadFileSize andChunkCount:_totalBlockCount];
}

/** 所有分片都上传成功,执行合并 */
-(void)getProfileSuccessWithAllBlockFinished {
    [_mergeFileService sendMergeRequest];
}

/** 得到所有的分片 */
-(void)getProfileSuccessWithBlockStateList:(NSMutableArray *)blockStateList {
    if(blockStateList.count != _totalBlockCount){
        NSString *errMsg = [NSString stringWithFormat:@"上传失败,本地分片与服务器分片数不一致:%d,%ld",_totalBlockCount,blockStateList.count];
        [[YcLogTool logger] log:YcLogLevelError message:errMsg];
        [self failedUploadWithMsg:errMsg];
        return;
    }
    _blockStateList = blockStateList;
    
    NSInteger firstNotUploadIndex = [self getFirstNotUploadIndex];
    if(firstNotUploadIndex == FirstNotUploadIndexNotFound){//所有都已经上传了，直接merge
        [_mergeFileService sendMergeRequest];
    }else{
        [_uploadFileChunkService uploadBlockAtIndex:firstNotUploadIndex withBlockSize:_blockSize];
    }
}

#pragma mark  ---------upload block---------
/** 上传分片成功了 */
-(void)uploadFileBlockSuccessAtIndex:(NSInteger)index {
    ///修改状态
    _blockStateList[index] = @(BlockStateUploaded);
    ///变更进度
    NSInteger finishedBlockCount = [self getAllFinishBlockCount];
    int64_t finishedSize = 0;
    if(finishedBlockCount == _totalBlockCount){
        finishedSize = _uploadFileSize;
    }else{
        finishedSize = finishedBlockCount * _blockSize;
    }
    __weak typeof(self) weakSelf = self;
    dispatch_async(dispatch_get_main_queue(), ^{
        [weakSelf.delegate fileUploadProgressChangedWithObjectId:weakSelf.uploadObject.objectId andCurrentSize:finishedSize andTotalSize:weakSelf.uploadFileSize];
    });
    ///开始下一块
    NSInteger firstNotUploadIndex = [self getFirstNotUploadIndex];
    if(firstNotUploadIndex == FirstNotUploadIndexNotFound){//所有的都传完了，调用profile查一次
        NSString *uploadId = [[NSUserDefaults standardUserDefaults] stringForKey:self.uploadObject.objectId];
        [_getProfileService getProfileWithUploadId:uploadId];
    }else{
        [_uploadFileChunkService uploadBlockAtIndex:firstNotUploadIndex withBlockSize:_blockSize];
    }
}
/** 上传分片失败了 */
-(void)uploadFileBlockFailedWithMsg:(NSString *)msg {
    [self failedUploadWithMsg:msg];
}

#pragma mark  ---------  merge ---------
/** merge时发现profile找不到了，需要重新获取uploadid */
-(void)sendMergeRequestFailedWithProfileNotExist {
    [_getUploadIdService getUploadIdWithFileSize:_uploadFileSize andChunkCount:_totalBlockCount];
}
/** merge请求成功,开始获取merge状态 */
-(void)sendMergeRequestSuccess {
    [_getMergeStateService getMergeState];
}
/** merge请求失败,退出 */
-(void)sendMergeRequestFailedWithMsg:(NSString *)msg {
    [self failedUploadWithMsg:msg];
}
#pragma mark  ---------  getmergestate ---------
/** 合并中或等待合并 */
- (void)mergeWaiting {
    __weak typeof(self) weakSelf = self;
    dispatch_async(dispatch_get_main_queue(), ^{
        [weakSelf.delegate fileMergeWaitingWithObjectId:weakSelf.uploadObject.objectId];
    });
}

/** merge state为success，文件合并成功 */
-(void)mergeSuccess {
    __weak typeof(self) weakSelf = self;
    dispatch_async(dispatch_get_main_queue(), ^{
        [weakSelf.delegate fileUploadSuccessWithObjectId:weakSelf.uploadObject.objectId];
    });
}

- (void)mergeError:(NSString *)errorMsg {
    __weak typeof(self) weakSelf = self;
    dispatch_async(dispatch_get_main_queue(), ^{
        [weakSelf.delegate fileMergeErrorWithObjectId:weakSelf.uploadObject.objectId andMsg:errorMsg];
    });
}

-(void)getMergeStateFailedWithMsg:(NSString *)msg {
    [self failedUploadWithMsg:msg];
}



#pragma mark - notification
-(void)getNewCmsToken:(NSNotification *)notification {
    NSString *cmsToken = notification.object;
    self.cmsToken = cmsToken;
}

#pragma mark - 其他
-(NSInteger)getFirstNotUploadIndex {
    __block NSInteger firstNotUploadIndex = FirstNotUploadIndexNotFound;
    [_blockStateList enumerateObjectsUsingBlock:^(id  _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        if([obj intValue] == BlockStateNotUpload){
            firstNotUploadIndex = (NSInteger)idx;
            *stop = YES;
        }
    }];
    return firstNotUploadIndex;
}
/** 获取所有完成了的block数目 */
-(NSInteger)getAllFinishBlockCount {
    NSInteger count = 0;
    for (NSNumber *blockState in _blockStateList) {
        if([blockState intValue] == BlockStateUploaded){
            count += 1;
        }
    }
    return count;
}

@end
