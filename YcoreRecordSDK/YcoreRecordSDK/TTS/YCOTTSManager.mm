//
//  YcoreTTSManager.m
//  AliyunOSSiOS
//
//  Created by glw on 2020/12/22.
//

#import "YCOTTSManager.h"
#import <AVFoundation/AVFoundation.h>
#import "YcoreRecordSDKDef.h"
#import "YcoreUserManager.h"
#import "YcoreUserManager.h"

#import "YcoreStringUtil.h"

#import "YCOTencentRTCManager.h"

///SDK
#import <QCloudTTS/QCloudTTSEngine.h>
#import "QCloudCustomMediaPlayer.h"


@interface YCOTTSManager ()<QCloudTTSEngineDelegate, QCloudPlayerDelegate>

@property (nonatomic,strong) QCloudTTSEngine *ttsEngine;

@property(strong) QCloudCustomMediaPlayer *player;

@property (nonatomic, assign) YcoreTTSStatus currentStatus;

@property (nonatomic,strong) NSMutableArray<YcoreQTTSTextSliceModel *> *textSliceList;

@property (nonatomic,assign) NSInteger currentIndex;

///bgm播报是否正在播报
@property (nonatomic,assign) BOOL isBGMPlaying;

// 最大失败尝试次数
@property (nonatomic,assign) NSInteger maxFailTryCount;
// 当前尝试次数
@property (nonatomic,assign) NSInteger tryCount;

@property (nonatomic,strong) YCOBaseError *error;

// 文字总长度
@property (nonatomic,assign) CGFloat totalLength;
// 文字已完成播报分片总长度
@property (nonatomic,assign) CGFloat finishedLength;
// 当前文字分片的已完成播报的长度
@property (nonatomic,assign) CGFloat speakedLength;

@end

@implementation YCOTTSManager
{
    ///已合成的语音文件地址
    NSMutableDictionary *_cacheDic;
    YcoreQTTSTextSliceModel *_currentPlayerTextmodel;
}

+ (NSString *)titleWithSpeedType:(YcoreTTSSSpeedType)speed {
    NSString *title = nil;
    switch (speed) {
        case YcoreTTSSSpeedType_VerySlow:
            title = @"超低速";
            break;
        case YcoreTTSSSpeedType_Slow:
            title = @"低速";
            break;
        case YcoreTTSSSpeedType_Normal:
            title = @"正常";
            break;
        case YcoreTTSSSpeedType_Fast:
            title = @"高速";
            break;
        case YcoreTTSSSpeedType_VeryFast:
            title = @"超高速";
            break;
            
        default:
            break;
    }
    return title;
}

+ (float)valueWithSpeedType:(YcoreTTSSSpeedType)speed {
    switch (speed) {
        case YcoreTTSSSpeedType_VerySlow:
            return -2;
            break;
        case YcoreTTSSSpeedType_Slow:
            return 0;
            break;
        case YcoreTTSSSpeedType_Normal:
            return 2;
            break;
        case YcoreTTSSSpeedType_Fast:
            return 4;
            break;
        case YcoreTTSSSpeedType_VeryFast:
            return 6;
            break;
            
        default:
            return 2
            ;
            break;
    }
}

+ (NSString *)titleWithVoiceType:(YcoreTTSSVoiceType)voice {
    NSString *title = nil;
    switch (voice) {
        case YcoreTTSSVoiceType_Default:
            title = @"情感女声";
            break;
        case YcoreTTSSVoiceType_1:
            title = @"通用男声";
            break;
        case YcoreTTSSVoiceType_2:
            title = @"通用女声";
            break;
        case YcoreTTSSVoiceType_3:
            title = @"客服女声";
            break;
        case YcoreTTSSVoiceType_4:
            title = @"阅读男声";
            break;
            
        default:
            break;
    }
    return title;
}

+ (int)valueWithVoiceType:(YcoreTTSSVoiceType)voice {
    switch (voice) {
        case YcoreTTSSVoiceType_1:
            return 1004;
            break;
        case YcoreTTSSVoiceType_2:
            return 1002;
            break;
        case YcoreTTSSVoiceType_3:
            return 1003;
            break;
        case YcoreTTSSVoiceType_4:
            return 100510000;
            break;
            
        default:
            return 1001;
            break;
    }
}

- (instancetype)init
{
    self = [super init];
    if (self) {
        
        [self configTTS];
        
        _cacheDic = [NSMutableDictionary dictionary];
        
//        YcoreBGMManager *bgmManager = [[YcoreBGMManager alloc] init];
//        bgmManager.rtcManager = [[YCOTencentRTCManager alloc] init];
//        [self setBgmManager:bgmManager];
        
        ///设置扬声器播报
        [[AVAudioSession sharedInstance] setCategory:AVAudioSessionCategoryPlayAndRecord error:nil];
        [[AVAudioSession sharedInstance] overrideOutputAudioPort:AVAudioSessionPortOverrideSpeaker error:nil];
    }
    return self;
}

- (void)dealloc {
    //销毁实例
    [QCloudTTSEngine instanceRelease];
}

- (void)setBgmManager:(YcoreBGMManager *)bgmManager {
    
    _bgmManager = bgmManager;
    Ycore_WeakSelf(self)
    _bgmManager.playfinishedBlock = ^(YCOBaseError * _Nullable error) {
        NSLog(@"++++ tts bgm end error == %@", error);
        weakself.isBGMPlaying = NO;
        [weakself finishHandler:error];
    };
    
    _bgmManager.progress = ^(NSInteger index, CGFloat progress) {
        if (Ycore_ValidArrayCountGreaterNum(weakself.textSliceList, index)) {
            YcoreQTTSTextSliceModel *model = weakself.textSliceList[index];
            if (progress == 1) {
                weakself.finishedLength += model.text.length;
                weakself.speakedLength = 0;
            }
            else {
                weakself.speakedLength = model.text.length * progress;
            }
            [weakself updateProgres];
            
        }
    };
}

/**
 开始
 */
- (void)startSpeak
{
    if (!Ycore_ValidString(self.speakString)) {
        if (self.finishedBlock) self.finishedBlock([[YCOBaseError alloc] initWithErrorType:YcoreBaseErrorType_TTS_ContentError]);
        return;
    }
    
    NSLog(@"++++ tts start text == %@", self.speakString);
    
    [self stopSpeak];
    [self.bgmManager startBGM];
    self.isBGMPlaying = NO;
    
    [self.textSliceList removeAllObjects];
    NSArray *texts = [self breakUpString:self.speakString];
    for (NSInteger i = 0; i < texts.count; i++) {
        YcoreQTTSTextSliceModel *model = [[YcoreQTTSTextSliceModel alloc] init];
        model.text = texts[i];
        model.Id = [YcoreStringUtil uuidStr];
        [self.textSliceList addObject:model];
    }
    
    self.currentIndex = 0;
    self.tryCount = 0;
    
    self.finishedLength = 0;
    self.speakedLength = 0;
    self.totalLength = self.speakString.length;
    
    self.error = nil;
    _currentPlayerTextmodel = nil;
    
    _currentStatus = YcoreTTSStatusStart;
    
    [self setTTSParam];
    
    NSString *filePath = _cacheDic[self.speakString];
    if ([[NSFileManager defaultManager] fileExistsAtPath:filePath])
        [self.bgmManager addAudioPath:filePath];
    else
        [self speakContent];
}


/**
 停止，与start对应
 */
- (BOOL)stopSpeak {
    NSLog(@"++++1 tts stop, text == %@", self.speakString);
    switch (_currentStatus) {
        case YcoreTTSStatusStart:
        case YcoreTTSStatusPause:
        case YcoreTTSStatusResume:
        {
            self.currentStatus = YcoreTTSStatusFinish;
            [self.ttsEngine cancel];
            [self.player StopPlay];
            [self.bgmManager stopBGM];
            return YES;
        }
            break;
            
        default:
            return NO;
            break;
    }
}

/**
 暂停
 */
- (BOOL)pauseSpeak{
    switch (_currentStatus) {
        case YcoreTTSStatusStart:
        case YcoreTTSStatusResume:
            self.currentStatus = YcoreTTSStatusPause;
            [self.player PausePlay];
            [self.bgmManager pauseBGM];
            return YES;
            break;
            
        default:
            return NO;
            break;
    }
}


/**
 继续
 */
- (void)resumeSpeak
{
    switch (self.currentStatus) {
        case YcoreTTSStatusPause:
            _currentStatus = YcoreTTSStatusResume;
            [self.player ResumePlay];
            [self.bgmManager resumeBGM];
            break;
            
        default:
            break;
    }
}

#pragma mark — Private
/** 配置SDK初始化参数 */
- (void)configTTS {
    NSString *appId = [YcoreUserManager sharedInstance].appId;
    NSString *secretId = [YcoreUserManager sharedInstance].secretId;
    NSString *secretKey = [YcoreUserManager sharedInstance].secretKey;
    NSString *token = nil;
    
    _ttsEngine = [QCloudTTSEngine getShareInstance];
    
    //获得实例
    [_ttsEngine setOnlineAuthParam:appId.integerValue SecretId:secretId SecretKey:secretKey Token:token];
    [_ttsEngine engineInit:TTS_MODE_ONLINE Delegate:self];
    
    //初始化播放器
    _player = [[QCloudCustomMediaPlayer alloc]init];
    _player.playerDelegate = self;
    
    _textSliceList = [NSMutableArray array];
}

/** 配置语音合成参数 */
- (void)setTTSParam {
    float speed = [[self class] valueWithSpeedType:[YcoreUserManager sharedInstance].ttsSpeed];///语速
    int voiceType = [[self class] valueWithVoiceType:[YcoreUserManager sharedInstance].ttsVoiceRole];///音色
    NSString *code = self.bgmManager ? @"wav" : @"mp3";
    
    [_ttsEngine setOnlineVoiceSpeed:speed];//配置语速
    [_ttsEngine setOnlineVoiceType:voiceType];//配置音色id
    [_ttsEngine setOnlineVoiceLanguage:1];//配置主语言
    [_ttsEngine setOnlineVoiceVolume:10];//配置音量
    [_ttsEngine setTimeoutIntervalForRequest:15 *1000];
    [_ttsEngine setTimeoutIntervalForResource:30 *1000];
    [_ttsEngine setOnlineCodec:code];
}

- (void)speakContent {
    self.tryCount++;
    if (Ycore_ValidArrayCountGreaterNum(self.textSliceList, self.currentIndex)) {
        
        YcoreQTTSTextSliceModel *model = self.textSliceList[self.currentIndex];
        TtsError *error = [self.ttsEngine synthesize:model.text UtteranceId:model.Id];
        if (error) {
            YCOBaseError *err = [[YCOBaseError alloc] initWithErrorType:YcoreBaseErrorType_TTS_RequestFailed localizedDesc:[NSString stringWithFormat:@"%@（code = %ld）", error.msg, error.err_code]];
            [self finishHandler:err];
        }
        
    }
}

- (void)continueSpeak {
    if (Ycore_ValidArrayCountGreaterNum(self.textSliceList, self.currentIndex + 1)) {
        self.currentIndex++;
        self.tryCount = 0;
        [self speakContent];
    }
}

- (void)finishHandler:(YCOBaseError *)error {
    if (!self.error) self.error = error;
    
    if (self.bgmManager && self.isBGMPlaying)
        return;
    
    self.currentStatus = YcoreTTSStatusFinish;
    
    if (self.finishedBlock) self.finishedBlock(self.error);
}

- (void)updateProgres {
    Ycore_WeakSelf(self);
    dispatch_async(dispatch_get_main_queue(), ^{
        CGFloat value = (weakself.finishedLength + weakself.speakedLength)/weakself.totalLength;
        if (weakself.progress) weakself.progress(value);
    });
}

- (void)cacheData:(NSData *)data forText:(NSString *)text {
    NSString *filePath = [self createAudioDataCachePath];
    
    if ([data writeToFile:filePath atomically:YES])
        [_cacheDic setObject:filePath forKey:text];
}

- (NSString *)createAudioDataCachePath {
    NSString *tmpPath = NSTemporaryDirectory();
    NSString *code = self.bgmManager ? @"wav" : @"mp3";
    NSString *fileName = [NSString stringWithFormat:@"%@.%@", [YcoreStringUtil uuidStr], code];
    NSString *filePath = [tmpPath stringByAppendingPathComponent:fileName];
    return filePath;
}

- (NSArray<NSString *> *)breakUpString:(NSString *)string
{
    ///语音合成最大长度限制
    NSInteger limitLength = 150;
    
    if (string == nil) {
        return nil;
    }
    
    if (string.length <= limitLength) {
        return @[string];
    }
    
    ///分隔符
    NSArray *separatorList = @[@"；", @"。", @"，", @"\n", @":"];
    NSString *separatorFirst = separatorList.firstObject;
    for (NSInteger i = 1; i < separatorList.count; i++) {
        @autoreleasepool {
            NSString *separatorStr = separatorList[i];
            string = [string stringByReplacingOccurrencesOfString:separatorStr withString:separatorFirst];
        }
    };
    
    NSArray *subStringList = [string componentsSeparatedByString:separatorFirst];
    
    NSMutableArray *array = [NSMutableArray array];
    NSMutableString *tmp = [NSMutableString string];
    for (NSInteger i = 0; i < subStringList.count; i++) {
        @autoreleasepool {
            NSString *subStr = subStringList[i];
            ///过滤掉空字符串
            if (subStr.length == 0) {
                [tmp appendString:separatorFirst];
                continue;
            }
            
            subStr = [NSString stringWithFormat:@"%@%@", subStr, separatorFirst];
            
            if (tmp.length + subStr.length < limitLength) {
                [tmp appendString:subStr];
            }
            else
            {
                if (tmp.length > 0) [array addObject:[tmp copy]];
                
                while (subStr.length > limitLength) {
                    [array addObject:[subStr substringToIndex:limitLength]];
                    subStr = [subStr substringFromIndex:limitLength];
                }
                
                if (subStr.length > 1) [tmp replaceCharactersInRange:NSMakeRange(0, tmp.length) withString:subStr];
            }
        }
    }
    [array addObject:[tmp copy]];
    return [array copy];
    
}

- (YcoreQTTSTextSliceModel *)getTextSliceWithText:(NSString *)text Id:(NSString *)Id {
    __block YcoreQTTSTextSliceModel *model = nil;
    [self.textSliceList enumerateObjectsUsingBlock:^(YcoreQTTSTextSliceModel * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        if ([obj.text isEqualToString:text] && [obj.Id isEqualToString:Id]) {
            model = obj;
            *stop = YES;
        }
    }];
    
    return model;
}

#pragma mark —---------------------------------------------- QCloudTTSEngineDelegate

/// 合成回调
/// @param data 语音数据
/// @param utteranceId 语句id
/// @param text 文本
/// @param type 引擎类型 0:在线 1:离线
///
-(void) onSynthesizeData:(NSData *_Nullable)data UtteranceId:(NSString *_Nullable)utteranceId Text:(NSString *_Nullable)text EngineType:(NSInteger)type {
    NSLog(@"++++ tts 合成数据 status == %ld, text == %@", self.currentStatus, self.speakString);
    
    if (self.bgmManager) {
        self.isBGMPlaying = YES;
        [self cacheData:data forText:text];
        NSString *filePath = _cacheDic[text];
        [self.bgmManager addAudioPath:filePath];
    }
    else {
        [_player enqueueWithData:data Text:text UtteranceId:utteranceId];
    }
    
    [self continueSpeak];
}

/// 错误回调
/// @param error 错误信息
/// @param utteranceId utteranceId
/// @param text text
-(void) onError:(TtsError *_Nullable)error UtteranceId:(NSString *_Nullable)utteranceId Text:(NSString *_Nullable)text {
    NSString *errMsg = [NSString stringWithFormat:@"%@，code = %ld", error.msg, error.err_code];
    if (error.serviceError)
        errMsg = [NSString stringWithFormat:@"%@（%@，code = %@）", errMsg, error.serviceError.msg, error.serviceError.err_code];
    NSLog(@"++++ tts errorMsg == %@ status == %ld text == %@", errMsg, self.currentStatus, self.speakString);
    
    if (self.tryCount < self.maxFailTryCount) {
        [self speakContent];
        return;
    }
    
    YCOBaseError *err = [[YCOBaseError alloc] initWithErrorType:YcoreBaseErrorType_TTS_RequestFailed localizedDesc:errMsg];
    
    [self stopSpeak];
    [self finishHandler:err];
}

#pragma mark —---------------------------------------------- QCloudPlayerDelegate
//播放开始
-(void) onTTSPlayStart {
    
}

//队列所有音频播放完成，音频等待中
-(void) onTTSPlayWait {
    
    if (!self.bgmManager) {
        //判断是否所有分片均已播报
        __block BOOL allPlayed = YES;
        [self.textSliceList enumerateObjectsUsingBlock:^(YcoreQTTSTextSliceModel * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
            if (!obj.isPlayed) {
                allPlayed = NO;
                *stop = YES;
            }
        }];
        
        if (allPlayed)
            [self finishHandler:nil];
    }
}

//恢复播放
-(void) onTTSPlayResume {
    
}

//暂停播放
-(void) onTTSPlayPause {
    
}

//播放中止
-(void)onTTSPlayStop {
    
}

//即将播放播放下一句，即将播放音频对应的句子，以及这句话utteranceId
/// 即将播放播放下一句，即将播放音频对应的句子，以及这句话utteranceId
/// @param text 当前播放句子的文本
/// @param utteranceId 当前播放音频对应的ID
-(void) onTTSPlayNextWithText:(NSString* _Nullable)text UtteranceId:(NSString* _Nullable)utteranceId {
    NSLog(@"onTTSPlayNextWithText：%@ UtteranceId：%@", text, utteranceId);
    _currentPlayerTextmodel = [self getTextSliceWithText:text Id:utteranceId];
}


//播放器异常
-(void)onTTSPlayError:(QCPlayerError* _Nullable)playError {
    NSString *errMsg = [NSString stringWithFormat:@"%@，code = %ld", playError.message, playError.mCode];
    if (playError.errorMessage)
        errMsg = [NSString stringWithFormat:@"%@（%@，code = %ld）", errMsg, playError.errorMessage.localizedDescription, playError.errorMessage.code];
    NSLog(@"++++ tts errorMsg == %@ status == %ld text == %@", errMsg, self.currentStatus, self.speakString);

    YCOBaseError *err = [[YCOBaseError alloc] initWithErrorType:YcoreBaseErrorType_TTS_RequestFailed localizedDesc:errMsg];
    [self finishHandler:err];
}

/// 当前播放的字符,当前播放的字符在所在的句子中的下标.
/// @param currentWord 当前读到的单个字，是一个估算值不一定准确
/// @param currentIdex 当前播放句子中读到文字的下标
-(void)onTTSPlayProgressWithCurrentWord:(NSString*_Nullable)currentWord CurrentIndex:(NSInteger)currentIdex {
    NSInteger length = currentIdex + 1;
    if (_currentPlayerTextmodel.text.length == length) {
        _currentPlayerTextmodel.isPlayed = YES;
        self.finishedLength += length;
    }
    else
        self.speakedLength = length;
    
    [self updateProgres];
}
@end


@implementation YcoreQTTSTextSliceModel

@end
