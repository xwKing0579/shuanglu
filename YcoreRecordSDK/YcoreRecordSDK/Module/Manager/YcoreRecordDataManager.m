//
//  YcoreRecordDataManager.m
//  YcoreRecordSDK
//
//  Created by glw on 2022/8/5.
//

#import "YcoreRecordDataManager.h"

#import "YcoreVideoMergeManager.h"

#import "YcLogTool.h"
#import "YcoreFileUtil.h"
#import "YcoreDateUtil.h"
#import "YcoreStringUtil.h"

@implementation YcoreRecordDataManager
{
    NSString *_waitRecordTip;
    BOOL _shouldContinue;///是否有节点可续录
}

- (void)setTransactionId:(NSString *)transactionId {
    _transactionId = transactionId;

    YcoreTransactionBean *transaction = [YcoreTransactionDAO getTransactionById:self.transactionId];
    YcLogInfo(@"%@ %@, transaction == %@", NSStringFromClass([self class]), NSStringFromSelector(_cmd), [transaction yy_modelToJSONString]);
    
    self.tip = nil;
}


- (NSString *)waitRecordTip {
    return _isContinue ? _waitRecordTip : self.tip;
}

- (NSInteger)startDuration {
    __block NSInteger duration = 0;
    NSArray *files = [YcoreFileDAO getAllFileWithTransactionId:self.transactionId andFileType:YcoreFileTypeVideo];
    [files enumerateObjectsUsingBlock:^(YcoreFileBean *  _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        duration += obj.videoDuration;
    }];
    return duration;
}

- (BOOL)shouldMerge {
    NSArray *videoFiles = [YcoreFileDAO getAllFileWithTransactionId:self.transactionId andFileType:YcoreFileTypeVideo];
    __block BOOL res = videoFiles.count > 1;
    
    [videoFiles enumerateObjectsUsingBlock:^(YcoreFileBean *  _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        BOOL isExit = [[NSFileManager defaultManager] fileExistsAtPath:[obj getFullFilePath]];
        YcLogInfo(@"shouldMerge, res == %ld, 视频文件个数 == %ld,  视频文件%@, file %ld == %@", (NSInteger)res, videoFiles.count, isExit ? @"存在" : @"不存在", idx, [obj yy_modelToJSONString]);
        res = res && isExit;
    }];
    
    YcLogInfo(@"shouldMerge, res == %ld", (NSInteger)res);
    return res;
}

- (BOOL)shouldContinue {
    [self updateWaitRecordTip];
    return _shouldContinue;
}

- (void)mergeDataWithCompletion:(YcoreRecordCompletion)completion {
    YcLogInfo(@"%@ %@", NSStringFromClass([self class]), NSStringFromSelector(_cmd));
    [self mergeVideoWithCompletion:completion];
}

#pragma mark — Private

/** 合并视频 */
- (void)mergeVideoWithCompletion:(YcoreRecordCompletion)completion {
    
    NSArray<YcoreFileBean *> *videoFiles = [YcoreFileDAO getAllFileWithTransactionId:self.transactionId andFileType:YcoreFileTypeVideo];
    
    YcLogInfo(@"%@ %@, 视频文件个数：%ld", NSStringFromClass([self class]), NSStringFromSelector(_cmd), videoFiles.count);
    
    if (videoFiles.count >= 2) {
        
        videoFiles = @[videoFiles[0], videoFiles[1]];
        
        Ycore_WeakSelf(self)
        
        for (YcoreFileBean *videoFile in videoFiles) {
            if (!videoFile.videoDuration && completion) {
                NSString *startTime = [[YcoreDateUtil sharedInstance] stringFromDate:videoFile.videoStartTime formatter:YcoreDateFormatterTypeDefault];
                completion([[YCOBaseError alloc] initWithErrorType:YcoreBaseErrorType_Null localizedDesc:[NSString stringWithFormat:@"%@的视频无效，无法完成合并。请自定查看鉴定后，选择删除重录或续录。", startTime]]);
                YcLogError(@"%@的视频无效，无法完成合并。请自定查看鉴定后，选择删除重录或续录。", startTime);
                return;
            }
        }
        
        [[YcoreVideoMergeManager sharedInstance] mergeVideo:videoFiles.firstObject.filePath
                                                  filePath2:videoFiles.lastObject.filePath
                                               processBlock:^(float process) {
//            NSLog(@"视频合并进度 === %lf", process);
        }
                                            completionBlock:^(NSError * _Nonnull error, NSString * _Nonnull outPutPath) {
//            NSLog(@"视频合并结束 error == %@", error);
            
            if (!error) {
                ///删除之前的视频
                [YcoreFileDAO deleteAllFileWithTransactionId:weakself.transactionId];
                [videoFiles enumerateObjectsUsingBlock:^(YcoreFileBean * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
                    if (idx != 0)
                        [obj clearFileResource];
                    else {
                        [obj clearFileData];
                        [obj clearUploadId];
                    }
                }];
                
                ///保存合并后的视频
                YcoreFileBean *file = videoFiles.firstObject;
                file.filePath = outPutPath;
                NSString *fullPath = [file getFullFilePath];
                file.fileSize = [YcoreFileUtil getFileSizeWithPath:fullPath];
                file.videoDuration = [YcoreFileUtil getVideoDurationWithPath:fullPath];
                [YcoreFileDAO insertFileWith:file];
                
                //合并话术
                NSMutableArray *tipRecordInfo = [NSMutableArray array];
                NSMutableArray *tipSnapshotInfo = [NSMutableArray array];
                for (NSInteger i = 0; i < videoFiles.count; i++) {
                    
                    YcoreTipBean *t = [YcoreTipDAO getAllTipWithFileId:videoFiles[i].fileId].firstObject;
                    
                    NSArray *arr = [NSArray yc_arrayWithJsonString:t.allTips];
                    if (Ycore_ValidArray(arr)) [tipRecordInfo addObjectsFromArray:arr];
                    
                    NSArray *snapArr = [NSArray yc_arrayWithJsonString:t.allFiles];
                    if (Ycore_ValidArray(snapArr)) [tipSnapshotInfo addObjectsFromArray:snapArr];
                }
                
                YcoreTipBean *tip = [YcoreTipDAO getAllTipWithFileId:file.fileId].firstObject;
                tip.tip = weakself.tip;
                tip.allTips = [tipRecordInfo yc_jsonString];
                tip.allFiles = [tipSnapshotInfo yc_jsonString];
                
                ///删除旧的话术，更新合并后的话术
                [YcoreTipDAO deleteAllTipWithTransactionId:weakself.transactionId];
                [YcoreTipDAO insertTip:tip];
                
                YcLogInfo(@"YcoreTransactionBean == %@", [[YcoreTransactionDAO getTransactionById:weakself.transactionId] yy_modelToJSONString]);
                YcLogInfo(@"YcoreFileBean == %@", [file yy_modelToJSONString]);
//                YcLogInfo(@"YcoreTipBean == %@", [tip yy_modelToJSONString]);
                
                if (completion) completion(nil);
            }
            else {
                YcLogError(@"合并视频失败：error == %@", error);
                if (completion) completion([[YCOBaseError alloc] initWithErrorType:YcoreBaseErrorType_Null localizedDesc:[NSString stringWithFormat:@"合并视频失败：%@", error.localizedDescription]]);
            }
        }];
    }
    else if (completion) {
        completion(nil);
    }
}

/** 更新是否可续录，以及节点是否可续录的状态标识 */
- (void)updateWaitRecordTip {
    
    _shouldContinue = NO;
    YcoreTransactionBean *transaction = [YcoreTransactionDAO getTransactionById:self.transactionId];
    YcoreTipBean *tipBean = [YcoreTipDAO getAllTipWithTransactionId:self.transactionId].firstObject;
    
    
    if (tipBean)
        _shouldContinue = !transaction.isNormalFinishedRecord;
    
    if (_shouldContinue)
        _tip = tipBean.tip;
    
    
    ///已录制的节点点信息
    NSArray *recordedTipInfos = [self getRecordInfo];
    
    if (!Ycore_ValidArray(recordedTipInfos)) {
        _waitRecordTip = self.tip;
    }
    else {
        ///全部节点的话术模型
        NSArray *allTipModels = [NSArray yy_modelArrayWithClass:[YcoreTipModel class] json:self.tip];
        
        ///过滤已录制的节点，选出待录制的节点
        [allTipModels enumerateObjectsUsingBlock:^(YcoreTipModel *  _Nonnull tipModel, NSUInteger idx, BOOL * _Nonnull stop) {
            
            [recordedTipInfos enumerateObjectsUsingBlock:^(YcoreTipRecordInfoModel*  _Nonnull info, NSUInteger idx1, BOOL * _Nonnull stop1) {
                
                if ([tipModel.mainNode isEqualToString:info.mainNode]) {
                    
                    [tipModel.tipsList enumerateObjectsUsingBlock:^(YcoreSubTipModel * _Nonnull subTipModel, NSUInteger idx, BOOL * _Nonnull stop) {
                        
                        // 已录制的节点，标记为不可录状态
                        if ([subTipModel.groupInfo isEqualToString:info.groupInfo]) {
                            subTipModel.selectable = NO;
                            subTipModel.templateContent.state = info.templateResult ? YcoreRecognitionStateSuccess : YcoreRecognitionStateFail;
                            subTipModel.faceLocation.state = info.faceResult ? YcoreRecognitionStateSuccess : YcoreRecognitionStateFail;
                        }
                        
                    }];
                    
                }
                
            }];
            
        }];
        
        // 更新话术
        _waitRecordTip = _shouldContinue ? [allTipModels yy_modelToJSONString] : nil;
    }
    
    YcLogInfo(@"%@ %@, 待续录节点：%@", NSStringFromClass([self class]), NSStringFromSelector(_cmd), [_waitRecordTip yy_modelToJSONString]);
}


/** 获取当前保单的已录制的节点信息集合 */
- (NSArray<YcoreTipRecordInfoModel *> *)getRecordInfo {
    
    ///已录制节点的话术模型
    NSMutableArray *recordedTipInfos = [NSMutableArray array];
    
    NSArray *tipBeans = [YcoreTipDAO getAllTipWithTransactionId:self.transactionId];
    
    [tipBeans enumerateObjectsUsingBlock:^(YcoreTipBean * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        NSArray *info = [NSArray yy_modelArrayWithClass:[YcoreTipRecordInfoModel class] json:obj.allTips];
        [recordedTipInfos addObjectsFromArray:info];
    }];
    
    if (!Ycore_ValidArray(recordedTipInfos)) {
        return nil;
    }
    
    ///去重
    NSArray *recordedTipInfosCopy = [recordedTipInfos copy];
    for (NSInteger i = 0; i < recordedTipInfosCopy.count - 1; i++) {
        YcoreTipRecordInfoModel *info = recordedTipInfosCopy[i];
        for (NSInteger j = i + 1; j < recordedTipInfosCopy.count; j++) {
            YcoreTipRecordInfoModel *info2 = recordedTipInfosCopy[j];
            if ([info.mainNode isEqualToString:info2.mainNode] && [info.groupInfo isEqualToString:info2.groupInfo]) {
                [recordedTipInfos removeObject:info2];
            }
        }
    }
    
    return [recordedTipInfos copy];
}

@end
