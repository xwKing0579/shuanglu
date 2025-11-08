//
//  YcoreBaiduTTSManager.m
//  YcoreRecordSDK
//
//  Created by glw on 2022/10/20.
//

#import "YcoreBaiduTTSManager.h"

#import <AVFoundation/AVFoundation.h>

#import "YcoreRecordSDKDef.h"
#import "YcoreUserManager.h"

#import "YcoreFileUtil.h"
#import "YcoreAudioUtil.h"
#import "YcoreStringUtil.h"
#import "YcoreConfiguration.h"

#import "YcoreLoginInfoModel.h"

@interface YcoreBaiduTTSManager ()<BDSSpeechSynthesizerDelegate>

@property (nonatomic,strong) NSArray *textSliceList;

@property (nonatomic,assign) NSInteger currentIndex;

@property (nonatomic, assign) YcoreTTSStatus currentStatus;

///bgm播报是否正在播报
@property (nonatomic,assign) BOOL isBGMPlaying;

@property (nonatomic,strong) YCOBaseError *error;

@property (nonatomic,copy) NSString *pcmPath;
@property (nonatomic,copy) NSString *wavPath;

// 最大失败尝试次数
@property (nonatomic,assign) NSInteger maxFailTryCount;
// 当前尝试次数
@property (nonatomic,assign) NSInteger tryCount;


// 文字总长度
@property (nonatomic,assign) CGFloat totalLength;
// 文字已完成播报分片总长度
@property (nonatomic,assign) CGFloat finishedLength;
// 当前文字分片的已完成播报的长度
@property (nonatomic,assign) CGFloat speakedLength;

@end

@implementation YcoreBaiduTTSManager

#pragma mark —---------------------------------------------- Public

- (instancetype)init {
    self = [super init];
    if (self) {
        [self configureSDK];
        _maxFailTryCount = 3;
    }
    return self;
}

- (void)startSpeak {
    [self setupParam];
    
    self.textSliceList = [self breakUpString:self.speakString];
    
    self.currentIndex = 0;
    self.tryCount = 0;
    
    self.totalLength = self.speakString.length;
    self.finishedLength = 0;
    self.speakedLength = 0;
    
    self.error = nil;
    
    _currentStatus = YcoreTTSStatusStart;
    
    [self.bgmManager startBGM];
    
    if (self.bgmManager) {
        self.isBGMPlaying = NO;
        Ycore_WeakSelf(self)
        
        self.bgmManager.progress = ^(NSInteger index, CGFloat progress) {
            if (Ycore_ValidArrayCountGreaterNum(weakself.textSliceList, index)) {
                if (progress == 1 && index > 0) {
                    NSString *str = weakself.textSliceList[index - 1];
                    weakself.finishedLength += str.length;
                }
                
                NSString *str = weakself.textSliceList[index];
                weakself.speakedLength = str.length * progress;
                [weakself updateProgres];
            }
        };
        
        self.bgmManager.playfinishedBlock = ^(NSInteger index, YCOBaseError * _Nullable error) {
            NSLog(@"BGM finished xxxxxxxxx");
            
            if (Ycore_ValidArrayCountGreaterNum(weakself.textSliceList, index)) {
                NSString *str = weakself.textSliceList[index];
                weakself.finishedLength += str.length;
            }
            
            weakself.isBGMPlaying = NO;
            [weakself finishHandler:error];
        };
    }
    
    [self createAudioPath];
    [self speakContent];
}


- (BOOL)stopSpeak {
    switch (_currentStatus) {
        case YcoreTTSStatusStart:
        case YcoreTTSStatusPause:
        case YcoreTTSStatusResume:
            self.currentStatus = YcoreTTSStatusFinish;
            NSLog(@"++++ tts stop");
            [[BDSSpeechSynthesizer sharedInstance] cancel];
            [self.bgmManager stopBGM];
            return YES;
            break;
            
        default:
            return NO;
            break;
    }
}

- (BOOL)pauseSpeak {
    switch (_currentStatus) {
        case YcoreTTSStatusStart:
        case YcoreTTSStatusResume:
            self.currentStatus = YcoreTTSStatusPause;
            [[BDSSpeechSynthesizer sharedInstance] pause];
            [self.bgmManager pauseBGM];
            return YES;
            break;
            
        default:
            return NO;
            break;
    }
}

- (void)resumeSpeak {
    switch (self.currentStatus) {
        case YcoreTTSStatusPause:
            _currentStatus = YcoreTTSStatusResume;
            [[BDSSpeechSynthesizer sharedInstance] resume];
            [self.bgmManager resumeBGM];
            break;
            
        default:
            break;
    }
}

+ (NSString *)titleWithVoiceType:(NSInteger)voice {
    NSString *title = nil;
    switch (voice) {
        case BDS_SYNTHESIZER_SPEAKER_FEMALE:
            title = @"度小美，普通女声";
            break;
        case BDS_SYNTHESIZER_SPEAKER_MALE:
            title = @"度小宇，成熟男声";
            break;
        case BDS_SYNTHESIZER_SPEAKER_MALE_3:
            title = @"度逍遥，磁性男声";
            break;
        case BDS_SYNTHESIZER_SPEAKER_DYY:
            title = @"度丫丫，可爱女童";
            break;
            
        default:
            break;
    }
    return title;
}

+ (NSString *)titleWithSpeedType:(NSInteger)speed {
    
    
    
    __block NSString *title = nil;
    
    YcoreClientSpeedsModel *model = [YcoreUserManager sharedInstance].clientSpeeds.firstObject;
    title = model.speedName;
    
    [[YcoreUserManager sharedInstance].clientSpeeds enumerateObjectsUsingBlock:^(YcoreClientSpeedsModel *  _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        if (obj.spdValue == speed) {
            title = obj.speedName;
            *stop  = YES;
        }
    }];
    
    return title;
    
//    NSString *title = nil;
//    speed = MAX(0, speed);
//    speed = MIN(9, speed);
//    if (speed <= 1) {
//        title = @"超低速";
//    }
//    else if (speed <= 3) {
//        title = @"低速";
//    }
//    else if (speed <= 5) {
//        title = @"正常";
//    }
//    else if (speed <= 7) {
//        title = @"高速";
//    }
//    else {
//        title = @"超高速";
//    }
//    return title;
}

#pragma mark —---------------------------------------------- Private
-(void)configureSDK{
    NSString *apiKey = [YcoreConfiguration sharedInstance].bdApiKey;
    NSString *secretKey = [YcoreConfiguration sharedInstance].bdSecretKey;
    
    [BDSSpeechSynthesizer setLogLevel:BDS_PUBLIC_LOG_VERBOSE];
    [[BDSSpeechSynthesizer sharedInstance] setSynthesizerDelegate:self];
    [[BDSSpeechSynthesizer sharedInstance] setPlayerVolume:1.0];
    [[BDSSpeechSynthesizer sharedInstance] setApiKey:apiKey withSecretKey:secretKey];
    [[BDSSpeechSynthesizer sharedInstance] setSynthParam:@(NO) forKey:BDS_SYNTHESIZER_PARAM_ENABLE_AVSESSION_MGMT];
    [[BDSSpeechSynthesizer sharedInstance] setSynthParam:@(0) forKey:BDS_SYNTHESIZER_PARAM_ONLINE_OPEN_XML];
    
    ///设置扬声器播报
    [[AVAudioSession sharedInstance] setCategory:AVAudioSessionCategoryPlayAndRecord error:nil];
    [[AVAudioSession sharedInstance] overrideOutputAudioPort:AVAudioSessionPortOverrideSpeaker error:nil];
}

-(void)setupParam{
    NSInteger voiceRole = [YcoreUserManager sharedInstance].ttsVoiceRole;
    [[BDSSpeechSynthesizer sharedInstance] setSynthParam:@(voiceRole) forKey:BDS_SYNTHESIZER_PARAM_SPEAKER];
    
    NSInteger voice = [YcoreUserManager sharedInstance].ttsSpeed;
    [[BDSSpeechSynthesizer sharedInstance] setSynthParam:@(voice) forKey:BDS_SYNTHESIZER_PARAM_SPEED];
}

- (void)speakContent {
    self.tryCount++;
    if (Ycore_ValidArrayCountGreaterNum(self.textSliceList, self.currentIndex))
        [self speakText:self.textSliceList[self.currentIndex]];
}

- (void)continueSpeak {
    if (Ycore_ValidArrayCountGreaterNum(self.textSliceList, self.currentIndex + 1)) {
        
        self.currentIndex++;
        self.tryCount = 0;
        [self speakContent];
    }
    else {
        if (!self.bgmManager) {
            [self finishHandler:nil];
        }
    }
}

- (void)speakText:(NSString *)text {
    NSError *error = nil;
    if (self.bgmManager) {
        [[BDSSpeechSynthesizer sharedInstance] synthesizeSentence:text withError:&error];
    }
    else {
        [[BDSSpeechSynthesizer sharedInstance] speakSentence:text withError:&error];
    }
    
    if (error)
        [self finishHandler:[[YCOBaseError alloc] initWithErrorType:YcoreBaseErrorType_TTS_RequestFailed systermError:error]];
}

- (void)finishHandler:(YCOBaseError *)error {
    if (!self.error) self.error = error;
    
    if (self.bgmManager && self.isBGMPlaying)
        return;
    
    self.currentStatus = YcoreTTSStatusFinish;
    
    if (self.finishedBlock) self.finishedBlock(self.error);
}

//创建百度文字转换成的音频文件地址
-(void)createAudioPath
{
    NSString *documentPath = NSTemporaryDirectory();//NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES).firstObject;
    NSFileManager *fileManager = [NSFileManager defaultManager];
    //pcm格式文件的地址
    self.pcmPath = [documentPath stringByAppendingPathComponent:@"1.pcm"];
    if ([fileManager fileExistsAtPath:self.pcmPath]) {
        [fileManager removeItemAtPath:self.pcmPath error:nil];
    }
    
    //mp3格式文件的地址
    self.wavPath = [documentPath stringByAppendingPathComponent:[NSString stringWithFormat:@"%@.wav", [YcoreStringUtil uuidStr]]];
    if ([fileManager fileExistsAtPath:self.wavPath]) {
        [fileManager removeItemAtPath:self.wavPath error:nil];
    }
}

-(void)writePcmData:(NSData *)data
{
    NSFileHandle *fileHandle = [NSFileHandle fileHandleForWritingAtPath:self.pcmPath];
    if (fileHandle == nil) {
        [data writeToFile:self.pcmPath atomically:YES];
        return;
    }
    [fileHandle seekToEndOfFile];
    [fileHandle writeData:data];
    [fileHandle closeFile];
}

-(void)pcmToWav
{
    if ([YcoreFileUtil getFileSizeWithPath:self.pcmPath] == 0) {
        YCOBaseError *error = [[YCOBaseError alloc] initWithErrorType:YcoreBaseErrorType_Null localizedDesc:@"语音合成原始数据为空"];
        [self finishHandler:error];
        return;
    }
    
    [YcoreAudioUtil pcm2WavWithPcmFilePathWithPcmFilePath:self.pcmPath wavFilePath:self.wavPath];
    
    BOOL result = [[NSFileManager defaultManager] fileExistsAtPath:self.wavPath];
    if (result) {
        self.isBGMPlaying = YES;
        [self.bgmManager addAudioDataFilePath:self.wavPath];
        
        [self createAudioPath];
        
        [self continueSpeak];
    }
    else
    {
        YCOBaseError *error = [[YCOBaseError alloc] initWithErrorType:YcoreBaseErrorType_Null localizedDesc:@"语音合成转码失败"];
        [self finishHandler:error];
    }
}

- (NSArray<NSString *> *)breakUpString:(NSString *)string
{
    ///语音合成最大长度限制
    NSInteger limitLength = 60;
    
    if (string == nil) {
        return nil;
    }
    
    if (string.length <= limitLength) {
        return @[string];
    }
    
    ///过滤空格
    string = [string stringByReplacingOccurrencesOfString:@" " withString:@""];
    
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

- (void)updateProgres {
    Ycore_WeakSelf(self);
    dispatch_async(dispatch_get_main_queue(), ^{
        CGFloat value = (weakself.finishedLength + weakself.speakedLength)/weakself.totalLength;
        if (weakself.progress) weakself.progress(value);
    });
}

#pragma mark — delegate
- (void)synthesizerStartWorkingSentence:(NSInteger)SynthesizeSentence{
    NSLog(@"Did start synth %ld", SynthesizeSentence);
}

- (void)synthesizerFinishWorkingSentence:(NSInteger)SynthesizeSentence{
    NSLog(@"Did finish synth, %ld", SynthesizeSentence);
    if (self.bgmManager)
        [self pcmToWav];
}

- (void)synthesizerSpeechStartSentence:(NSInteger)SpeakSentence{
    NSLog(@"Did start speak %ld", SpeakSentence);
}

- (void)synthesizerTextSpeakLengthChanged:(int)newLength sentenceNumber:(NSInteger)SpeakSentence {
    self.speakedLength = newLength;
    [self updateProgres];
}

- (void)synthesizerSpeechEndSentence:(NSInteger)SpeakSentence{
    NSLog(@"Did end speak %ld", SpeakSentence);
    if(_textSliceList.count == 0){ return; }
    if(_currentIndex == _textSliceList.count - 1){
        [self finishHandler:nil];
        return;
    }
    
    NSString *str = self.textSliceList[self.currentIndex];
    self.finishedLength += str.length;
    
    [self continueSpeak];
}
- (void)synthesizerResumed{
    NSLog(@"Did resume");
}

- (void)synthesizerCanceled{
    NSLog(@"Did cancel");
}

- (void)synthesizerErrorOccurred:(NSError *)error
                        speaking:(NSInteger)SpeakSentence
                    synthesizing:(NSInteger)SynthesizeSentence {
    NSLog(@"synthesizerError: %@，try count == %ld", error, self.tryCount);
    if (self.tryCount < self.maxFailTryCount) {
        [self speakContent];
        return;
    }
    
    [self finishHandler:[[YCOBaseError alloc] initWithErrorType:YcoreBaseErrorType_System localizedDesc:[NSString stringWithFormat:@"%@（code=%ld，%@）", @"语音合成失败", error.code, error.localizedDescription]]];
}

-(void)synthesizerNewDataArrived:(NSData *)newData DataFormat:(BDSAudioFormat)fmt characterCount:(int)newLength sentenceNumber:(NSInteger)SynthesizeSentence
{
    if (!self.bgmManager) {
        return;
    }
    if(_textSliceList.count == 0){ return; }
    if (newData == nil) return;
    
    //将pcm文件片段写入文件中
    [self writePcmData:newData];
}

@end
