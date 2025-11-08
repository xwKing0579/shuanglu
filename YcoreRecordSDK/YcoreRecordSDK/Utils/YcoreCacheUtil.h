//
//  YcoreCacheUtil.h
//  YcoreRecordSDK
//
//  Created by glw on 2021/7/2.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface YcoreCacheUtil : NSObject

/**
 通过文件名称生成缓存的路径
 @param uuid    缓存标识
 */
+ (NSString *)getCacheFilePathWithUUID:(NSString *)uuid;

/**
 缓存数据的方法
 @param data    缓存内容
 @param uuid    缓存标识
 */
+ (void)cacheData:(NSData *)data UUID:(NSString *)uuid;

/**
 删除某一缓存数据的方法
 @param uuid    缓存标识
 */
+ (void)deleteCacheByUUID:(NSString *)uuid;

/**
 清除所有的缓存
 */
+ (void)deleteAllCache;

@end

NS_ASSUME_NONNULL_END
