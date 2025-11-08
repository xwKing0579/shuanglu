//
//  YcoreCacheUtil.m
//  YcoreRecordSDK
//
//  Created by glw on 2021/7/2.
//

#import "YcoreCacheUtil.h"

@implementation YcoreCacheUtil

+(NSString *)getCacheDirPath {
    NSString *documentPath = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES)[0];
    NSString *cacheDir = [documentPath stringByAppendingString:@"/ycCache"];
    return cacheDir;
}

+ (NSString *)getCacheFilePathWithUUID:(NSString *)uuid {
    NSString *cacheDir = [self getCacheDirPath];
    NSFileManager *fileManager = [NSFileManager defaultManager];
    if(![fileManager fileExistsAtPath:cacheDir]){
        [fileManager createDirectoryAtPath:cacheDir withIntermediateDirectories:YES attributes:nil error:nil];
    }
    return [NSString stringWithFormat:@"%@/%@", cacheDir, uuid];
}

+ (void)cacheData:(NSData *)data UUID:(NSString *)uuid {
    NSString *path = [self getCacheFilePathWithUUID:uuid];
    if ([[NSFileManager defaultManager] fileExistsAtPath:path]) {
        [[NSFileManager defaultManager] removeItemAtPath:path error:nil];
    }
    [data writeToFile:path atomically:NO];
}

+ (void)deleteCacheByUUID:(NSString *)uuid {
    NSString *path = [self getCacheFilePathWithUUID:uuid];
    if ([[NSFileManager defaultManager] fileExistsAtPath:path]) {
        [[NSFileManager defaultManager] removeItemAtPath:path error:nil];
    }
}

+ (void)deleteAllCache {
    NSString *cacheDir = [self getCacheDirPath];
    [[NSFileManager defaultManager] removeItemAtPath:cacheDir error:nil];
}

@end
