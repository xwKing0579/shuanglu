//
//  YcoreCheckCaptureFunctionManager.m
//  YcoreRecordSDK
//
//  Created by glw on 2021/10/20.
//

#import "YcoreCheckCaptureFunctionManager.h"


#import "YcLogTool.h"
#import "YcoreDateUtil.h"
#import "YcoreRecordSDKDef.h"

@interface YcoreCheckCaptureFunctionManager ()

@property (nonatomic,strong) dispatch_queue_t queue;
@property (nonatomic,strong) dispatch_source_t timer;
@property (nonatomic,strong) NSDate *lastDate;
@property (nonatomic,assign) NSInteger count;


@end

@implementation YcoreCheckCaptureFunctionManager

-(instancetype)init
{
    self = [super init];
    if (self) {
        NSString *label = [NSString stringWithFormat:@"com.YcoreCapture.%@", NSStringFromClass([self class])];
        _queue = dispatch_queue_create([label UTF8String], DISPATCH_QUEUE_SERIAL);
        _interval = 20;
    }
    return self;
}

- (void)startCheck {
    Ycore_WeakSelf(self)
    dispatch_async(self.queue, ^{
        weakself.count = 0;
        weakself.lastDate = [NSDate date];
        [weakself startTimer];
    });
}

- (void)updateLastCaptureDate {
    Ycore_WeakSelf(self)
    dispatch_async(self.queue, ^{
        weakself.count++;
        weakself.lastDate = [NSDate date];
    });
}

- (void)stopCheck {
    Ycore_WeakSelf(self)
    dispatch_async(self.queue, ^{
        [weakself stopTimer];
    });
}

#pragma mark — Private
- (void)startTimer {
    if (!self.timer) {
        
        
        ///延时执行时间
        NSTimeInterval delayInterval = self.interval;
        dispatch_time_t delayTime = dispatch_time(DISPATCH_TIME_NOW, (int64_t)(delayInterval * NSEC_PER_SEC));
        
        Ycore_WeakSelf(self)
        self.timer = dispatch_source_create(DISPATCH_SOURCE_TYPE_TIMER, 0, 0, self.queue);
        dispatch_source_set_timer(self.timer, delayTime, self.interval * NSEC_PER_SEC, 0 * NSEC_PER_SEC);
        dispatch_source_set_event_handler(self.timer, ^{
            [weakself checkCaptureFunction];
        });
        dispatch_resume(self.timer);
    }
}

- (void)stopTimer {
    if (self.timer) {
        dispatch_source_cancel(self.timer);
        self.timer = nil;
    }
}

- (BOOL)checkCaptureFunction {
    NSTimeInterval val = [[NSDate date] timeIntervalSinceDate:self.lastDate];
    
    BOOL result = self.count > 0;
    if (!result) {
        YcLogInfo(@"%@ %@：val == %lf, count == %ld, %@", NSStringFromClass([self class]), NSStringFromSelector(_cmd), val, self.count, [[YcoreDateUtil sharedInstance] stringFromDate:self.lastDate formatter:YcoreDateFormatterTypeValue7]);
        [self stopCheck];
    }
    
    self.count = 0;
    
//    if (DEBUG) {
//        if ([self isKindOfClass:[YcoreVideoCheckCaptureFunctionManager class]]) {
//            NSLog(@"+++++ video interval == %lf", val);
//        }
//        else if ([self isKindOfClass:[YcoreAudioCheckCaptureFunctionManager class]]) {
//            NSLog(@"+++++ audio interval == %lf", val);
//        }
//    }
    return result;
}

- (void)perfromBlockWithErrorType:(YcoreBaseErrorType)errorType {
    YCOBaseError *error = nil;
    if (errorType != YcoreBaseErrorType_Null) {
        error = [[YCOBaseError alloc] initWithErrorType:errorType];
    }
    if (self.block) self.block(error);
}

@end

@implementation YcoreVideoCheckCaptureFunctionManager

- (BOOL)checkCaptureFunction {
    BOOL res = [super checkCaptureFunction];
    if (!res) [self perfromBlockWithErrorType:YcoreBaseErrorType_Capture_Video_NoDataReturned];
    return res;
}

@end

@implementation YcoreAudioCheckCaptureFunctionManager

- (instancetype)init {
    self = [super init];
    if (self) {
        [self addAudioNotification];
    }
    return self;
}

- (void)dealloc {
    [self removeAudioNotification];
}

- (BOOL)checkCaptureFunction {
    BOOL res = [super checkCaptureFunction];
    if (!res) [self perfromBlockWithErrorType:YcoreBaseErrorType_Capture_Audio_NoDataReturned];
    return res;
}

#pragma mark — Private

/** 添加音频通知监听 */
- (void)addAudioNotification {
    ///监听外部设备改变
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(audioSessionRouteChangeNotification:) name:AVAudioSessionRouteChangeNotification object:[AVAudioSession sharedInstance]];
    
    ///其他app占用音频通道
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(audioSessionSilenceSecondaryAudioHintNotification:) name:AVAudioSessionSilenceSecondaryAudioHintNotification object:[AVAudioSession sharedInstance]];
    
    ///电话、闹铃等一般性的中断通知
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(audioSessionInterruptionNotification:) name:AVAudioSessionInterruptionNotification object:[AVAudioSession sharedInstance]];
    
}

- (void)removeAudioNotification {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

/** 音频线路变化通知回调 */
- (void)audioSessionRouteChangeNotification:(NSNotification *)notification {
    NSDictionary *info = notification.userInfo;
    AVAudioSessionRouteChangeReason reason = [info[AVAudioSessionRouteChangeReasonKey] intValue];
    if (reason == AVAudioSessionRouteChangeReasonNewDeviceAvailable) {
        [self perfromBlockWithErrorType:YcoreBaseErrorType_Capture_Audio_HeadPhone];
    }
}

/** 音频通道被其他app占用通知回调 */
- (void)audioSessionSilenceSecondaryAudioHintNotification:(NSNotification *)notification {
    NSDictionary *info = notification.userInfo;
    AVAudioSessionSilenceSecondaryAudioHintType reason = [info[AVAudioSessionSilenceSecondaryAudioHintTypeKey] intValue];
    if (reason == AVAudioSessionSilenceSecondaryAudioHintTypeBegin) {
        [self perfromBlockWithErrorType:YcoreBaseErrorType_Capture_Audio_Occupation];
    }
}

/** 音频被中断通知回调 */
- (void)audioSessionInterruptionNotification:(NSNotification *)notification {
    NSDictionary *info = notification.userInfo;
    AVAudioSessionInterruptionType reason = [info[AVAudioSessionInterruptionTypeKey] intValue];
    if (reason == AVAudioSessionInterruptionTypeBegan) {
        [self perfromBlockWithErrorType:YcoreBaseErrorType_Capture_Audio_Interruption];
    }
}

@end
