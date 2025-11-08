//
//  YcoreASRManager.m
//  YcoreRecordSDK
//
//  Created by glw on 2020/12/23.
//

#import "YcoreCustomASRManager.h"
#import "YCOBaseError.h"
#import "YcoreUserManager.h"
#import "YcoreRecordSDKDef.h"
#import "YcoreStringUtil.h"

@interface YcoreCustomASRManager ()<QCloudRealTimeRecognizerDelegate>
@property (nonatomic,strong) QCloudRealTimeRecognizer *recognizer;
@property (nonatomic,strong) YcoreASRAudioDataSource *dataSource;
@property (nonatomic,strong) NSArray<NSString *> *keywords;
@property (nonatomic,copy) YcoreASRBlock block;
/** 是否正在识别 */
@property (nonatomic,assign) BOOL isASR;

@property (nonatomic,strong) dispatch_queue_t queue;
@property (nonatomic,strong) dispatch_source_t timer;

@end

@implementation YcoreCustomASRManager

- (instancetype)init {
    self = [super init];
    if (self) {
        NSString *appId = [YcoreUserManager sharedInstance].appId;
        NSString *secretId = [YcoreUserManager sharedInstance].secretId;
        NSString *secretKey = [YcoreUserManager sharedInstance].secretKey;
        QCloudConfig *config = [[QCloudConfig alloc] initWithAppId:appId secretId:secretId secretKey:secretKey projectId:0];
        config.sliceTime = 600;//语音分片时长600ms
        config.enableDetectVolume = NO; //是否检测音量
        config.endRecognizeWhenDetectSilence = NO; //是否检测到静音停止识别
        config.requestTimeout = 10;
        
        ///设置识别语音引擎类型
        NSString *engineType = nil;
        switch ([YcoreUserManager sharedInstance].languageType) {
            case YcoreASRLanguageType_YueYu:
                engineType = @"16k_ca";
                break;
                
            default:
                break;
        }
        if (Ycore_ValidString(engineType)) config.engineType = engineType;
        
        _dataSource = [[YcoreASRAudioDataSource alloc] init];
        
        _recognizer = [[QCloudRealTimeRecognizer alloc] initWithConfig:config dataSource:_dataSource];
        _recognizer.delegate = self;
        
        _queue = dispatch_queue_create("YcoreASRManager", DISPATCH_QUEUE_SERIAL);
    }
    return self;
}

#pragma mark — Public
- (void)startASRWithKeywords:(NSArray<NSString *> *)keywords completion:(YcoreASRBlock)completion {
    [self startTimer];
    
    self.keywords = keywords;
    self.block = completion;
    [self.recognizer start];
    self.isASR = YES;
//    NSLog(@"ASR Queue, start == %@", [NSThread currentThread]);
}

- (void)stopASR {
//    NSLog(@"ASR Queue, stop == %@", [NSThread currentThread]);
    [self stopTimer];
    
    [self.recognizer stop];
    self.isASR = NO;
}

-(void)sendAduioData:(NSData *)pcmData {
    Ycore_WeakSelf(self)
    dispatch_async(weakself.queue, ^{
        [weakself.dataSource sendAudioData:pcmData];
    });
    
}

#pragma mark - QCloudRealTimeRecognizerDelegate
- (void)realTimeRecognizerOnSliceRecognize:(QCloudRealTimeRecognizer *)recognizer result:(QCloudRealTimeResult *)result
{
    if (result.code == 0 && self.isASR) {
        NSString *text = result.text;
        text = [YcoreStringUtil deleteCharacters:text];
        if (Ycore_ValidString(text)) {
            NSLog(@"realTimeRecognizerOnSliceRecognize result text: %@", result.text);
            if ([self.keywords containsObject:text]) {
                [self performBlockWithKeyword:text error:nil];
            }
            else {
                YCOBaseError *error = [[YCOBaseError alloc] initWithErrorType:YcoreBaseErrorType_ASR_Fail];
                [self performBlockWithKeyword:text error:error];
            }
        }
    }
    else if (self.isASR) {
        YCOBaseError *error = [[YCOBaseError alloc] initWithErrorType:YcoreBaseErrorType_ASR_Error localizedDesc:[NSString stringWithFormat:@"%@(%ld)", result.message, result.code]];
        [self performBlockWithKeyword:nil error:error];
    }
}


#pragma mark — Private
- (void)performBlockWithKeyword:(NSString * _Nullable)keyword error:(YCOBaseError * _Nullable)error {
    [self stopASR];
    Ycore_WeakSelf(self)
    dispatch_async(dispatch_get_main_queue(), ^{
        if (weakself.block) {
            weakself.block(error ? NO : YES, keyword, error);
        }
    });
}

- (void)startTimer {
    if (!self.timer) {
        ///延时执行时间
        NSTimeInterval delayInterval = 5;
        dispatch_time_t delayTime = dispatch_time(DISPATCH_TIME_NOW, (int64_t)(delayInterval * NSEC_PER_SEC));
        
        self.timer = dispatch_source_create(DISPATCH_SOURCE_TYPE_TIMER, 0, 0, dispatch_get_global_queue(0, 0));
        dispatch_source_set_timer(self.timer, delayTime, 1.0f * NSEC_PER_SEC, 0.0f * NSEC_PER_SEC);
        
        Ycore_WeakSelf(self)
        dispatch_source_set_event_handler(self.timer, ^{
            NSLog(@"+++++ ASR 识别超时");
            YCOBaseError *error = [[YCOBaseError alloc] initWithErrorType:YcoreBaseErrorType_ASR_Error localizedDesc:@"识别超时"];
            [weakself performBlockWithKeyword:nil error:error];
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

@end

@interface YcoreASRAudioDataSource ()

@property (nonatomic, strong) NSMutableData *data;
@property (nonatomic, strong) NSLock *lock;
@property (nonatomic, assign) NSInteger offset;
@property (nonatomic, assign) BOOL recording;
@property (nonatomic, assign) BOOL isRunning;

@end

@implementation YcoreASRAudioDataSource

@synthesize running = _running;
@synthesize audioFilePath;

- (instancetype)init
{
    self = [super init];
    if (self) {
        _lock = [[NSLock alloc] init];
    }
    return self;
}

- (void)start:(nonnull void (^)(BOOL, NSError *))completion {
    [_lock lock];
    _isRunning = YES;
    _recording = YES;
    _offset = 0;
    _data = [[NSMutableData alloc] init];
    [_lock unlock];
    if (completion) {
        completion(YES, nil);
    }
    
//    NSLog(@"ASR Queue, start datasource == %@", [NSThread currentThread]);
}

- (void)stop {
//    NSLog(@"ASR Queue, stop datasource == %@", [NSThread currentThread]);
    [_lock lock];
    _isRunning = NO;
    _recording = NO;
    _data = nil;
    [_lock unlock];
}

- (nullable NSData *)readData:(NSInteger)expectLength {
    if (!_isRunning) {
        return nil;
    }
    NSData *data = nil;
    [_lock lock];
    if (([_data length] >= _offset + expectLength)) {
        data = [_data subdataWithRange:NSMakeRange(_offset, expectLength)];
        [_data replaceBytesInRange:NSMakeRange(_offset, expectLength) withBytes:NULL length:0];
    }
    [_lock unlock];
    return data;
}

- (BOOL)running {
    return _recording;
}

-(void)sendAudioData:(NSData *)pcmData {
    if (!_isRunning) {
        return;
    }
    [_lock lock];
    [_data appendBytes:pcmData.bytes length:pcmData.length];
    [_lock unlock];
    
//    NSLog(@"ASR Queue, send audio == %@", [NSThread currentThread]);
}

@end

