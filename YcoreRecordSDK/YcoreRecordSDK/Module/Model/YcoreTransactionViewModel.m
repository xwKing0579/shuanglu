//
//  YcoreTransactionViewModel.m
//  YcoreVideoCapture
//
//  Created by 苟欣 on 2018/1/5.
//  Copyright © 2018年 苟欣. All rights reserved.
//

#import "YcoreTransactionViewModel.h"
#import "YcoreTransactionBean.h"
#import "YcoreTransactionDAO.h"
#import "YcoreUserManager.h"
#import "YcoreTransactionDAO.h"
#import "YcoreFileDAO.h"
#import "YcoreRecordSDKDef.h"
#import "YcoreResourcesBundleUtil.h"
@interface YcoreTransactionViewModel()

@property(nonatomic,strong)NSDateFormatter *dateFormater;
@property(nonatomic,assign)YcoreTransactionViewModelType viewModelType;
@property(nonatomic,strong)NSMutableArray <YcoreTransactionBean *> *allTransaction;

@end


@implementation YcoreTransactionViewModel

-(instancetype)initWithViewModelType:(YcoreTransactionViewModelType)type {
    self = [super init];
    if(self != nil){
        _viewModelType = type;
        _dateFormater = [[NSDateFormatter alloc] init];
        _dateFormater.dateFormat = @"yyyy-MM-dd HH:mm:ss";
        _allTransaction = [[NSMutableArray alloc] init];
    }
    return self;
}

-(void)loadAllTransactions {
    NSString *currentUserName = [YcoreUserManager sharedInstance].agentCode;
    switch (_viewModelType) {
        case YcoreTransactionViewModelTypeUploaded:
            _allTransaction = [[YcoreTransactionDAO getUploadedTransactionsByUserName:currentUserName] mutableCopy];
            break;
        case YcoreTransactionViewModelTypeHome:{
            _allTransaction = [[YcoreTransactionDAO getNotUploadTransactionsByUserName:currentUserName] mutableCopy];
            break;
        }
        case YcoreTransactionViewModelTypeReject:
            _allTransaction = [[YcoreTransactionDAO getAllRejectTransactionByUserName:currentUserName] mutableCopy];
            break;
    }
}

/**获取所有业务单的数目*/
-(NSInteger)getAllTransactionCount {
    return _allTransaction.count;
}

/** 获取某个index的transaction */
-(YcoreTransactionBean *)getTransactionAtIndex:(NSInteger)index {
    if(index >= 0 && index < _allTransaction.count){
        return _allTransaction[index];
    }
    return nil;
}

/** 获取某个transactionid的index */
-(NSInteger)getTransactionIndexWithId:(NSString *)transactionId {
    __block NSInteger index = YcoreTransactionIndexNotFound;
    [_allTransaction enumerateObjectsUsingBlock:^(YcoreTransactionBean * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        if([obj.transactionId isEqualToString:transactionId]){
            index = idx;
            *stop = YES;
        }
    }];
    return index;
}

/** 从业务单中获取投保单号 */
-(NSString *)getInsuranceNoAtIndex:( NSInteger)index {
    if(index >= 0 && index < _allTransaction.count){
        YcoreTransactionBean *transaction = _allTransaction[index];
        if(transaction.wechatBusinessKey == nil || [transaction.wechatBusinessKey isEqualToString:@""]){
            return [NSString stringWithFormat:@"投保单号:%@",transaction.businessKey];
        }else{
            return [NSString stringWithFormat:@"微投单号:%@",transaction.wechatBusinessKey];
        }
    }
    return @"单号:";
}

/** 从业务单中获取文件大小 */
-(NSString *)getVideoSizeAtIndex:( NSInteger)index {
    if(index >= 0 && index < _allTransaction.count){
        YcoreTransactionBean *transaction = _allTransaction[index];
        NSArray <YcoreFileBean *>*fileArray = [YcoreFileDAO getAllFileWithTransactionId:transaction.transactionId];
        if(fileArray == nil || fileArray.count == 0){
            if(transaction.rejectType == YcoreRejectTypePhoto){
                return @"文件大小:未补录图片";
            }else{
                return @"文件大小:未录制视频";
            }
        }
        int64_t totalSize = 0;
        for (YcoreFileBean *file in fileArray) {
            totalSize += file.fileSize;
        }
        return [NSString stringWithFormat:@"文件大小: %.2fM",totalSize *1.0/1024/1024];
    }
    return @"";
}

/** 从业务单中获取文件大小 */
-(NSString *)getCreateDateAtIndex:( NSInteger)index {
    if(index >= 0 && index < _allTransaction.count){
        YcoreTransactionBean *transaction = _allTransaction[index];
        NSString *timeStr = [NSString stringWithFormat:@"创建时间:%@",[_dateFormater stringFromDate:transaction.createTime]];
        return timeStr;
    }
    return @"";
}

/** 从业务单中获取文件大小 */
-(UIImage *)getVideoImageAtIndex:(NSInteger)index {
    if(index >= 0 && index < _allTransaction.count){
        YcoreTransactionBean *transaction = _allTransaction[index];
        if(transaction.rejectType == YcoreRejectTypePhoto){
            return [self getPhotoImageFromRejectTransaction:transaction];
        }else{
            return [self getVideoImageFromTransaction:transaction];
        }
    }
    return [[YcoreResourcesBundleUtil sharedInstance] imageNamed:@"thumnail_default"];;
}

/** 从业务单中获取上传进度 */
-(float)getUploadProgressAtIndex:(NSInteger)index {
    if(index >= 0 && index < _allTransaction.count){
        YcoreTransactionBean *transaction = _allTransaction[index];
        NSArray <YcoreFileBean *>*fileArray = [YcoreFileDAO getAllFileWithTransactionId:transaction.transactionId];
        if(fileArray == nil || fileArray.count == 0){
            return 0.0;
        }
        int64_t totalSize = 0;
        int64_t uploadedSize = 0;
        for (YcoreFileBean *file in fileArray) {
            totalSize += file.fileSize;
            uploadedSize += file.uploadedSize;
        }
        if(totalSize == 0){ return 0.0; }
        return uploadedSize * 1.0 / totalSize;
    }
    return 0.0;
}

/** 从业务单中获取最后更改时间 */
-(NSString *)getTransactionLastUpdateTimeAtIndex:(NSInteger)index {
    if(index >= 0 && index < _allTransaction.count){
        YcoreTransactionBean *transaction = _allTransaction[index];
        NSString *lastUpdateTimeStr = [_dateFormater stringFromDate:transaction.updateTime];
        return lastUpdateTimeStr;
    }
    return @"";
}


#pragma mark - 上传相关
/** 必须有视频才能上传 */
-(YcoreTransactionCheckResult)getWhetherCanUploadAtIndex:(NSInteger)index {
    if(index >= 0 && index < _allTransaction.count){
        YcoreTransactionBean *transaction = _allTransaction[index];
        /** 如果只驳回了图片，那么只要有文件就行 */
        if(transaction.rejectType == YcoreRejectTypePhoto){
            NSArray <YcoreFileBean *>*fileArray = [YcoreFileDAO getAllFileWithTransactionId:transaction.transactionId];
            if(fileArray == nil || fileArray.count == 0){
                return YcoreTransactionCheckResultNoPhotoFile;
            }else{
                return YcoreTransactionCheckResultCanUpload;
            }
        }else{/** 其他类型的业务单，必须要有视频而且视频要存在 */
            NSArray <YcoreFileBean *>*videoArray = [YcoreFileDAO getAllFileWithTransactionId:transaction.transactionId andFileType:YcoreFileTypeVideo];
            if(videoArray == nil || videoArray.count == 0){
                return YcoreTransactionCheckResultHasNoVideoFile;
            }
            YcoreFileBean *videoFile = [videoArray firstObject];
            NSString *documentPath = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES)[0];
            NSString *fullPath = [documentPath stringByAppendingPathComponent:videoFile.filePath];
            NSFileManager *fileManager = [NSFileManager defaultManager];
            if(![fileManager fileExistsAtPath:fullPath]){
                return YcoreTransactionCheckResultFileNotExist;
            }
            return YcoreTransactionCheckResultCanUpload;
        }
    }
    return YcoreTransactionCheckResultHasNoVideoFile;
}
//检查YcoreTransactionBean是否可传
-(YcoreTransactionCheckResult)getWhetherCanUpload:(YcoreTransactionBean*)transaction {
    /** 如果只驳回了图片，那么只要有文件就行 */
    if(transaction.rejectType == YcoreRejectTypePhoto){
        NSArray <YcoreFileBean *>*fileArray = [YcoreFileDAO getAllFileWithTransactionId:transaction.transactionId];
        if(fileArray == nil || fileArray.count == 0){
            return YcoreTransactionCheckResultNoPhotoFile;
        }else{
            return YcoreTransactionCheckResultCanUpload;
        }
    }else{/** 其他类型的业务单，必须要有视频而且视频要存在 */
        NSArray <YcoreFileBean *>*videoArray = [YcoreFileDAO getAllFileWithTransactionId:transaction.transactionId andFileType:YcoreFileTypeVideo];
        if(videoArray == nil || videoArray.count == 0){
            return YcoreTransactionCheckResultHasNoVideoFile;
        }
        YcoreFileBean *videoFile = [videoArray firstObject];
        NSString *documentPath = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES)[0];
        NSString *fullPath = [documentPath stringByAppendingPathComponent:videoFile.filePath];
        NSFileManager *fileManager = [NSFileManager defaultManager];
        if(![fileManager fileExistsAtPath:fullPath]){
            return YcoreTransactionCheckResultFileNotExist;
        }
        return YcoreTransactionCheckResultCanUpload;
    }
    return YcoreTransactionCheckResultHasNoVideoFile;
}

/** 普通业务单，显示录制的视频 */
-(UIImage *)getVideoImageFromTransaction:(YcoreTransactionBean *)transaction {
    NSArray <YcoreFileBean *>*videoArray = [YcoreFileDAO getAllFileWithTransactionId:transaction.transactionId andFileType:YcoreFileTypeVideo];
    if(videoArray == nil || videoArray.count == 0){
        return [[YcoreResourcesBundleUtil sharedInstance] imageNamed:@"thumnail_default"];
    }
    
    YcoreFileBean *fileBean = [videoArray firstObject];
    NSString *ducomentPath = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES)[0];
    NSString *imgFullPath = [ducomentPath stringByAppendingString:fileBean.posterPath];
    return  [[UIImage alloc] initWithContentsOfFile:imgFullPath];
}

/** 从图片驳回单，取出补录的图片 */
-(UIImage *)getPhotoImageFromRejectTransaction:(YcoreTransactionBean *)transaction {
    NSArray <YcoreFileBean *>*fileArray = [YcoreFileDAO getAllFileWithTransactionId:transaction.transactionId];
    if(fileArray == nil || fileArray.count == 0){
        return [[YcoreResourcesBundleUtil sharedInstance] imageNamed:@"thumnail_default"];
    }
    
    YcoreFileBean *fileBean = [fileArray firstObject];
    NSString *ducomentPath = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES)[0];
    NSString *imgFullPath = [ducomentPath stringByAppendingString:fileBean.filePath];
    UIImage *originImage = [[UIImage alloc] initWithContentsOfFile:imgFullPath];
    ///生成缩略图
    CGSize size;
    if(originImage.size.width > originImage.size.height){
        size = CGSizeMake(1280/4, 960/4);
    }else{
        size = CGSizeMake(960/4, 1280/4);
    }
    UIGraphicsBeginImageContext(size);
    [originImage drawInRect:CGRectMake(0, 0, size.width, size.height)];
    UIImage *compressedImg = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();

    return compressedImg;
}


@end
