//
//  YcoreFileModel.m
//  YcoreVideoCapture
//
//  Created by 苟欣 on 2017/12/22.
//  Copyright © 2017年 苟欣. All rights reserved.
//

#import "YcoreFileBean.h"
#import <WCDB/WCDB.h>
#import "YcoreRecordSDKDef.h"
#import "YcoreFileUtil.h"
#import "YcLogTool.h"
#import <YYModel.h>
@implementation YcoreFileBean

WCDB_IMPLEMENTATION(YcoreFileBean)
WCDB_SYNTHESIZE(YcoreFileBean, fileId)
WCDB_SYNTHESIZE(YcoreFileBean, transactionId)
WCDB_SYNTHESIZE(YcoreFileBean, title)
WCDB_SYNTHESIZE(YcoreFileBean, filePath)
WCDB_SYNTHESIZE(YcoreFileBean, fileSize)
WCDB_SYNTHESIZE(YcoreFileBean, fileMd5)
WCDB_SYNTHESIZE(YcoreFileBean, posterPath)
WCDB_SYNTHESIZE(YcoreFileBean, fileType)
WCDB_SYNTHESIZE(YcoreFileBean, videoType)
WCDB_SYNTHESIZE(YcoreFileBean, videoDuration)
WCDB_SYNTHESIZE(YcoreFileBean, videoStartTime)
WCDB_SYNTHESIZE(YcoreFileBean, uploadedSize)
WCDB_SYNTHESIZE(YcoreFileBean, fileUploadState)
WCDB_PRIMARY(YcoreFileBean, fileId)
WCDB_SYNTHESIZE(YcoreFileBean, isPlayedVoice)
WCDB_SYNTHESIZE(YcoreFileBean, isTRTC)
WCDB_SYNTHESIZE(YcoreFileBean, roomId)

- (NSString *)getFullFilePath {
    return [self generateFullPathWithRelativePath:self.filePath];
}

- (NSString *)getFullPosterPath {
    return [self generateFullPathWithRelativePath:self.posterPath];
}

/** 根据相对路径生成完整路径 */
- (NSString *)generateFullPathWithRelativePath:(NSString *)relativePath {
    if (Ycore_ValidString(relativePath)) {
        return [[YcoreFileUtil getDocumentDirPath] stringByAppendingString:relativePath];
    }
    return nil;
}

- (void)clearFileResource {
    YcLogInfo(@"%@ %@, file == %@", NSStringFromClass([self class]), NSStringFromSelector(_cmd), [self yy_modelToJSONString]);
    [self clearFileData];
    [self clearPosterData];
    [self clearUploadId];
}

- (void)clearFileData {
    ///文件地址
    NSString *filePath = [self getFullFilePath];
    [[NSFileManager defaultManager] removeItemAtPath:filePath error:nil];
}

- (void)clearPosterData {
    ///缩略图地址
    NSString *posterPath = [self getFullPosterPath];
    [[NSFileManager defaultManager] removeItemAtPath:posterPath error:nil];
}

- (void)clearUploadId {
    ///上传文件时缓存的uploadId
    [[NSUserDefaults standardUserDefaults] removeObjectForKey:self.fileId];
}

@end

