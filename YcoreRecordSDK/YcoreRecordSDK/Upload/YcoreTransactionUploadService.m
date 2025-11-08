//
//  YcoreTransactionUploadService.m
//  YcoreVideoCapture
//
//  Created by 苟欣 on 2018/1/3.
//  Copyright © 2018年 苟欣. All rights reserved.
//

#import "YcoreTransactionUploadService.h"

///define
#import "YCOCommonEnum.h"
#import "YcoreRecordSDKDef.h"

///util
#import "YcoreFileUtil.h"
#import "YcoreDeviceUtil.h"
#import "YcoreEncryptUtil.h"

///DB
#import "YcoreFileBean.h"
#import "YcoreFileDAO.h"
#import "YcoreTipDAO.h"

///api
#import "YcoreGetCmsTokenService.h"
#import "YcoreCmsFileUploadService.h"
#import "YcoreCommitTransactionService.h"

///model
#import "YcoreUserModel.h"
#import <YYModel/YYModel.h>

///manager
#import "YcoreUserManager.h"
#define FirstNotUploadFileIndexNotFound -1
@interface YcoreTransactionUploadService()<YcoreCmsFileUploadServiceDelegate,YcoreCommitTransactionServiceDelegate>

/** 业务单 */
@property(nonatomic,strong)YcoreTransactionBean *transaction;

@property(nonatomic,assign)int64_t allFileTotalSize;

/** 所有的文件 */
@property(nonatomic,strong)NSMutableArray <YcoreFileBean *> *allFileArray;
/** 当前的上传任务 */
@property(nonatomic,strong)YcoreCmsFileUploadService *currentUploadService;

/** app上传业务单的service，如果是只被驳回图片，那么需要app自己提交业务单 */
@property(nonatomic,strong)YcoreCommitTransactionService *commitTransactionService;

@end


@implementation YcoreTransactionUploadService

#pragma mark - 初始化
-(instancetype)initWithTransaction:(YcoreTransactionBean *)transaction {
    self = [super init];
    if(self != nil){
        _transaction = transaction;
        NSArray *allFiles = [YcoreFileDAO getAllFileWithTransactionId:_transaction.transactionId];
        if(allFiles == nil || allFiles.count == 0){
            _allFileArray = [[NSMutableArray alloc] init];
        }else{
            _allFileArray = [allFiles mutableCopy];
        }
        
        _allFileTotalSize = 0;
        for (YcoreFileBean *file in allFiles) {
            _allFileTotalSize += file.fileSize;
        }
        
    }
    return self;
}
/** lazy初始化，大多数情况下并不需要自己提交业务单 */
-(YcoreCommitTransactionService *)commitTransactionService {
    if(_commitTransactionService == nil){
        _commitTransactionService = [[YcoreCommitTransactionService alloc] init];
        _commitTransactionService.delegate = self;
    }
    return _commitTransactionService;
}

#pragma mark - 上传相关

-(void)beginUpload {

    NSInteger firstNotUploadFileIndex = [self getFirstNotUploadFileIndex];
    if(firstNotUploadFileIndex == FirstNotUploadFileIndexNotFound){//所有文件都已经传成功了，提交业务单
        /** 如果是只驳回了图片，那么需要自己手动提交业务单 */
        if(self.transaction.rejectType == YcoreRejectTypePhoto){
            [self.commitTransactionService commitTransaction:self.transaction];
        }else{
            [self.delegate transactionUploadSuccessWithTransactionId:self.transaction.transactionId];
        }
    }else{
        [self uploadFileAtIndex:firstNotUploadFileIndex];
    }
    
}

-(void)cancelUpload {
    if(_currentUploadService != nil){
        [_currentUploadService cancelUpload];
    }
}

-(void)uploadFileAtIndex:(NSInteger)index {
    if(index >=0 && index < _allFileArray.count){
        YcoreFileBean *file = _allFileArray[index];
        NSLog(@"开始上传文件%@",file.fileId);
        //生成Uploadobject
        YcoreUploadObject *uploadObject = [[YcoreUploadObject alloc] init];
        uploadObject.baseUrl = self.cmsBaseUrl;
        if(file.fileType == YcoreFileTypeVideo){
            uploadObject.bucketName = self.videoBucketName;
        }else if(file.fileType == YcoreFileTypeImage){
            uploadObject.bucketName = self.imageBucketName;
        }
        NSString *fullPath = [[YcoreFileUtil getDocumentDirPath] stringByAppendingString:file.filePath];
        uploadObject.filePath = fullPath;
        uploadObject.encrypt = self.encrypt;
        uploadObject.objectId = file.fileId;
        uploadObject.objectMeta = [self getUploadObjectHeaderWithFile:file];
        [self.transaction saveCommitParam:uploadObject.objectMeta];
        
        //开始上传
        _currentUploadService = [[YcoreCmsFileUploadService alloc] initWithUploadObject:uploadObject];
        _currentUploadService.cmsTokenProvider = [[YcoreGetCmsTokenService alloc] init];
        _currentUploadService.delegate = self;
        [_currentUploadService beginUpload];
        
    }

}

/** 重置文件上传的信息。下次重头开始上传 */
- (void)resetUploadFileWithFileId:(NSString *)fileId {
    [_allFileArray enumerateObjectsUsingBlock:^(YcoreFileBean * _Nonnull file, NSUInteger idx, BOOL * _Nonnull stop) {
        if([file.fileId isEqualToString:fileId]){
            file.uploadedSize = 0;
            ///清除上传文件时缓存的uploadId
            [[NSUserDefaults standardUserDefaults] removeObjectForKey:fileId];
            [YcoreFileDAO updateFileWith:file];
            *stop = YES;
        }
    }];
}

#pragma mark - delegate相关
/** 进度变化 */
-(void)fileUploadProgressChangedWithObjectId:(NSString *)objectId andCurrentSize:(int64_t)currentSize andTotalSize:(int64_t)totalSize {
    NSLog(@"object:%@==%lld===%lld",objectId,currentSize,totalSize);
    int64_t currentUploadedSize = [self updateFileUploadSizeAndReturnAllUploadedSizeWith:objectId size:currentSize];
    [self.delegate transactionUploadProgressChangedWithTransactionId:_transaction.transactionId andCurrentSize:currentUploadedSize andTotalSize:_allFileTotalSize];
}

/** 上传文件合并中 */
- (void)fileMergeWaitingWithObjectId:(NSString *)objectId {
    NSLog(@"object:%@==mergeing",objectId);
    [self.delegate transactionUploadMergingWithTransactionId:_transaction.transactionId];
}

/** 上传文件合并失败 */
- (void)fileMergeErrorWithObjectId:(NSString *)objectId andMsg:(NSString *)msg{
    NSLog(@"object:%@==merge failed",objectId);
    
    ///上传文件合并失败，需要重头上传
    [self resetUploadFileWithFileId:objectId];
    
    [self.delegate transactionUploadFailedWithTransactionId:_transaction.transactionId andMsg:msg];
}

/** 上传失败 */
-(void)fileUploadFailedWithObjectId:(NSString *)objectId andMsg:(NSString *)msg {
    NSLog(@"object:%@==failed:%@",objectId,msg);
    [self.delegate transactionUploadFailedWithTransactionId:_transaction.transactionId andMsg:msg];
}

/** 上传成功,上传下一个文件 */
-(void)fileUploadSuccessWithObjectId:(NSString *)objectId {
    NSLog(@"object:%@==success",objectId);
    /** 更新文件状态 */
    for (YcoreFileBean *file in _allFileArray) {
        if([file.fileId isEqualToString:objectId]){
            file.fileUploadState = YcoreFileUploadStateUploaded;
            [YcoreFileDAO updateFileWith:file];
            break;
        }
    }
    [[NSUserDefaults standardUserDefaults] removeObjectForKey:objectId];
    _currentUploadService = nil;
    /** 上传下一个文件 */
    [self beginUpload];
}

#pragma mark - app提交业务单相关
/** 提交业务单成功 */
-(void)transactionCommitSuccess {
    [self.delegate transactionUploadSuccessWithTransactionId:self.transaction.transactionId];
}

/** 提交业务单失败 */
-(void)transactionCommitFailedWithMsg:(NSString *)errMsg {
    NSLog(@"本地提交业务单失败:%@",errMsg);
    [self.delegate transactionUploadFailedWithTransactionId:self.transaction.transactionId andMsg:errMsg];
}

#pragma mark - 其他
/** 获取第一个未上传文件的index */
-(NSInteger)getFirstNotUploadFileIndex {
    __block NSInteger firstNotUploadIndex = FirstNotUploadFileIndexNotFound;
    [_allFileArray enumerateObjectsUsingBlock:^(YcoreFileBean * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        if(obj.fileUploadState == YcoreFileUploadStateNotUpload){
            firstNotUploadIndex = (NSInteger)idx;
            *stop = YES;
        }
    }];
    return firstNotUploadIndex;
}

/** 设置某个objectid的size并计算所有的已上传size */
-(int64_t)updateFileUploadSizeAndReturnAllUploadedSizeWith:(NSString *)objectId size:(int64_t)size {
    int64_t totalSize = 0;
    for (YcoreFileBean *file in _allFileArray) {
        if([file.fileId isEqualToString:objectId]){
            file.uploadedSize = size;
            [YcoreFileDAO updateFileWith:file];
        }
        totalSize += file.uploadedSize;
    }
    return totalSize;
}

-(float)getCurrentTransactionUploadProgress {
    int64_t totalSize = 0;
    for (YcoreFileBean *file in _allFileArray) {
        totalSize += file.uploadedSize;
    }
    return totalSize * 1.0 / _allFileTotalSize;
}


-(NSDictionary *)getUploadObjectHeaderWithFile:(YcoreFileBean *)file {
    NSMutableDictionary *headerDic = [[NSMutableDictionary alloc] init];
    /** 文件id */
    NSString *fileId = file.fileId;
    /** 投保单号 */
    NSString *insuranceNo = self.transaction.businessKey;
    /** 业务单id */
    NSString *transactionId = self.transaction.transactionId;
    /** 业务json */
    NSString *transMeta = @"";
    if(self.transaction.transactionMeta != nil && ![self.transaction.transactionMeta isEqualToString:@""]){
        transMeta = self.transaction.transactionMeta;
    }
    /** 文件类型 */
    NSString *fileType = @"";
    switch (file.fileType) {
        case YcoreFileTypeImage:
            fileType = @"PHOTO";
            break;
        case YcoreFileTypeVideo:
            fileType = @"VIDEO";
            break;
    }
    
    /** 视频类型 */
    NSString *videoType = @"";
    switch (file.videoType) {
        case YcoreVideoTypeRemote:
            videoType = @"REMOTE";
            break;
        case YcoreVideoTypeCapture:
            videoType = @"CAMERA";
            break;
        case YcoreVideoTypeRelayScreen:
            videoType = @"SCREEN";
            break;
    }
    
    /**  录制开始时间 */
    NSString *videoStartTime = [NSString stringWithFormat:@"%ld",(long)([file.videoStartTime timeIntervalSince1970] * 1000)];
    /**  视频长度 */
    NSString *videoLength = [NSString stringWithFormat:@"%ld",(long)file.videoDuration];
    /**  视频大小 */
    NSString *videoSize   = [NSString stringWithFormat:@"%ld",file.fileSize];
    /**  话术  josn字符串 */
    NSArray *tipsArray = [YcoreTipDAO getAllTipWithFileId:file.fileId];
    if (tipsArray.count == 0) tipsArray = [YcoreTipDAO getAllTipWithTransactionId:file.transactionId];
    YcoreTipBean *tipBean = tipsArray.firstObject;
    NSString *tipsJsonStr = tipBean.tip;
    NSString *allTipsJonsStr = tipBean.allTips;
    NSString *allSnapsJosonStr = tipBean.allFiles;
    /**  cmslocation  josn字符串 */
    NSString *cmsLocationJsonStr = [YcoreUserManager sharedInstance].cmsLocationJsonStr;
    /**  所有文件id */
    NSMutableArray *allFileIdArray = [[NSMutableArray alloc] init];
    /** 所有视频文件id */
    NSMutableArray *videoFileIdArray = [[NSMutableArray array] init];
    for (YcoreFileBean *fileBean in _allFileArray) {
        [allFileIdArray addObject:fileBean.fileId];
        if (fileBean.fileType == YcoreFileTypeVideo) {
            [videoFileIdArray addObject:fileBean.fileId];
        }
    }
    
    NSString *videoFileIdStr = [videoFileIdArray componentsJoinedByString:@","];
    NSString *allFileIdStr = [allFileIdArray componentsJoinedByString:@","];
    /** 所有文件数量 */
    NSString *allFileCount = [NSString stringWithFormat:@"%ld",_allFileArray.count];
    /** 用户id */
    NSString *userId = [YcoreUserManager sharedInstance].Id;
    /** 业务单提交地址 */
    NSString *commitUrl = [YcoreUserManager sharedInstance].vcsCommitUrl;
    NSString *clientInfo = [YcoreHttpManager getClientInfoStr];
    
    /** 驳回类型 */
    NSString *rejectType = YcoreRejectTypeNormalValue;
    switch (self.transaction.rejectType) {
        case YcoreRejectTypeNormal:
            rejectType = YcoreRejectTypeNormalValue;
            break;
        case YcoreRejectTypePhoto:
            rejectType = YcoreRejectTypePhotoValue;
            break;
        case YcoreRejectTypeParameter:
            rejectType = YcoreRejectTypeParameterValue;
            break;
    }
    
    [headerDic setObject:[self getUrlEncodedStrWith:fileId] forKey:YcoreHttpHeader_CmsObjectMeta_FileId];
    [headerDic setObject:[self getUrlEncodedStrWith:insuranceNo] forKey:YcoreHttpHeader_CmsObjectMeta_InsuranceNo];
    [headerDic setObject:[self getUrlEncodedStrWith:transactionId] forKey:YcoreHttpHeader_CmsObjectMeta_TransactionId];
    [headerDic setObject:[self getUrlEncodedStrWith:transMeta] forKey:YcoreHttpHeader_CmsObjectMeta_Transaction];
    [headerDic setObject:[self getUrlEncodedStrWith:fileType] forKey:YcoreHttpHeader_CmsObjectMeta_FileType];
    [headerDic setObject:[self getUrlEncodedStrWith:videoType] forKey:YcoreHttpHeader_CmsObjectMeta_VideoType];
    [headerDic setObject:[self getUrlEncodedStrWith:videoStartTime] forKey:YcoreHttpHeader_CmsObjectMeta_VideoStartTime];
    [headerDic setObject:[self getUrlEncodedStrWith:videoLength] forKey:YcoreHttpHeader_CmsObjectMeta_VideoLength];
    [headerDic setObject:[self getUrlEncodedStrWith:videoSize] forKey:YcoreHttpHeader_CmsObjectMeta_VideoSize];
    [headerDic setObject:[self getUrlEncodedStrWith:tipsJsonStr] forKey:YcoreHttpHeader_CmsObjectMeta_Tips];
    [headerDic setObject:[self getUrlEncodedStrWith:allTipsJonsStr] forKey:YcoreHttpHeader_CmsObjectMeta_All_Tips];
    [headerDic setObject:[self getUrlEncodedStrWith:allSnapsJosonStr] forKey:YcoreHttpHeader_CmsObjectMeta_ImageFileList];
    [headerDic setObject:[self getUrlEncodedStrWith:cmsLocationJsonStr] forKey:YcoreHttpHeader_CmsObjectMeta_CmsLocation];
    [headerDic setObject:[self getUrlEncodedStrWith:allFileIdStr] forKey:YcoreHttpHeader_CmsObjectMeta_FileList];
    [headerDic setObject:[self getUrlEncodedStrWith:allFileCount] forKey:YcoreHttpHeader_CmsObjectMeta_TotalFileCount];
    [headerDic setObject:[self getUrlEncodedStrWith:userId] forKey:YcoreHttpHeader_CmsObjectMeta_UserId];
    [headerDic setObject:commitUrl forKey:YcoreHttpHeader_CmsObjectMeta_CommitUrl];
    [headerDic setObject:clientInfo forKey:YcoreHttpHeader_CmsObjectMeta_ClientInfo];
    NSString *istring = Ycore_SafeString([YcoreUserManager sharedInstance].Id);
    NSString *account = Ycore_SafeString([YcoreUserManager sharedInstance].agentName);
    NSString *userName = Ycore_SafeString([YcoreUserManager sharedInstance].agentName);
    NSString *vcstoken = Ycore_SafeString([YcoreUserManager sharedInstance].token);
    NSString *orgId = Ycore_SafeString([YcoreUserManager sharedInstance].orgId);
    NSString *channlleId = Ycore_SafeString([YcoreUserManager sharedInstance].channelId);
    YcoreUserModel *model = [[YcoreUserModel alloc] init];
    model.Id = istring;
    model.account = account;
    model.userName = userName;
    model.vcsToken = vcstoken;
    model.orgId = orgId;
    model.channelId = channlleId;
    NSString *user =[model yy_modelToJSONString];
    NSLog(@"model = %@",model);
    NSLog(@"user = %@",user);
    [headerDic setObject:[self getUrlEncodedStrWith:user] forKey:CmsHeader_UserData];
    if(self.transaction.waitTransactionId != nil && ![self.transaction.waitTransactionId isEqualToString:@""]){
        [headerDic setObject:[self getUrlEncodedStrWith:self.transaction.waitTransactionId] forKey:YcoreHttpHeader_CmsObjectMeta_WaitTaskId];
        [headerDic setObject:rejectType forKey:YcoreHttpHeader_CmsObjectMeta_RejectType];
    }else {
        [headerDic setObject:@"" forKey:YcoreHttpHeader_CmsObjectMeta_RejectType];
    }
    
    
    [headerDic setObject:[NSString stringWithFormat:@"%d",(int)file.isPlayedVoice] forKey:YcoreHttpHeader_CmsObjectMeta_EnableTipsVoice];
    
    //如果是视频通话文件还要加上roomId,通话文件下载链接，source
    if (file.isTRTC && file.roomId) {
        [headerDic setObject:file.roomId forKey:YcoreHttpHeader_CmsObjectMeta_RemoteRecordId];
    }
    
    [headerDic setObject:Ycore_SafeString(self.transaction.insuranceType) forKey:YcoreHttpHeader_CmsObjectMeta_InsuranceType];
    [headerDic setObject:Ycore_SafeString(self.transaction.businessType) forKey:YcoreHttpHeader_CmsObjectMeta_BusinessType];
    [headerDic setObject:Ycore_SafeString(self.transaction.policyNo) forKey:YcoreHttpHeader_CmsObjectMeta_PolicyNo];
    [headerDic setObject:file.isTRTC ? @"1" : @"0" forKey:YcoreHttpHeader_CmsObjectMeta_remoteRecord];
    
    return headerDic;
}

-(NSString *)getUrlEncodedStrWith:(NSString *)str {
    if(str == nil){ return @""; }
    return str;
//    return [YcoreEncryptUtil urlEncodeForStr:str];
}


@end
