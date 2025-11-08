//
//  YcoreBGMManager.h
//  YcoreBGMManager
//
//  Created by glw on 2021/8/25.
//

#import <Foundation/Foundation.h>
#import "YCOBaseRTCManager.h"

NS_ASSUME_NONNULL_BEGIN

typedef void(^YcoreBGMPlayProgressBlock)(NSInteger index, CGFloat progress);

@interface YcoreBGMManager : NSObject

@property (nonatomic,strong) YCOBaseRTCManager *rtcManager;

@property (nonatomic,copy) YcoreBGMPlayProgressBlock progress;

/** BGM播放结束回调 */
@property (nonatomic,copy) void(^playfinishedBlock)(YCOBaseError * _Nullable error);

- (void)addAudioPath:(NSString *)audioPath;

- (void)startBGM;

- (void)stopBGM;

- (void)pauseBGM;

- (void)resumeBGM;

@end

NS_ASSUME_NONNULL_END
