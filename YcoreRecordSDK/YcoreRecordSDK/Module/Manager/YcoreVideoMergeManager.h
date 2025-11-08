//
//  YcoreVideoMergeManager.h
//  YcoreRecordSDK
//
//  Created by glw on 2022/8/6.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface YcoreVideoMergeManager : NSObject

- (void)mergeVideo:(NSString *)filePath1
         filePath2:(NSString *)filePath2
      processBlock:(void (^)(float process))processBlock
   completionBlock:(void (^)(NSError *error,NSString *outPutPath))completionBlock;

+ (instancetype)sharedInstance;
// 设置总时长
+ (void)setDuration:(long long)time;

// 设置当前时间
+ (void)setCurrentTime:(long long)time;

// 转换停止
+ (void)stopRuning;

@end

NS_ASSUME_NONNULL_END
