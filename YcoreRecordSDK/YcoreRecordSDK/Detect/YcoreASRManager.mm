//
//  YcoreASRManager.m
//  YcoreRecordSDK
//
//  Created by glw on 2020/12/23.
//

#import "YcoreASRManager.h"
#import "YCOBaseError.h"
#import "YcoreRecordSDKDef.h"
#import "YcoreConfiguration+URL.h"
#import "YcoreUserManager.h"
#import "YcoreStringUtil.h"

#import <AVFoundation/AVFoundation.h>

#import <QCloudRealTime/QCloudRealTimeRecognizer.h>
#import <QCloudRealTime/QCloudConfig.h>
#import <QCloudRealTime/QCloudRealTimeResult.h>
#import <QCloudRealTime/QCloudAudioDataSource.h>

@interface YcoreASRManager ()<QCloudRealTimeRecognizerDelegate>

@property (nonatomic,strong) QCloudRealTimeRecognizer *realTimeRecognizer;
@property (nonatomic,strong) NSArray<NSString *> *keywords;
@property (nonatomic,copy) YcoreASRBlock block;
/** 是否正在识别 */
@property (nonatomic,assign) BOOL isASR;

@end

@implementation YcoreASRManager

- (instancetype)init {
    return [self initWithEndRecognizeWhenDetectSilence:YES];;
}

- (instancetype)initWithEndRecognizeWhenDetectSilence:(BOOL)endRecognizeWhenDetectSilence {
    self = [super init];
    if (self) {
        [self config:endRecognizeWhenDetectSilence];
    }
    return self;
}

#pragma mark — Public
- (void)startASRWithKeywords:(NSArray<NSString *> *)keywords completion:(YcoreASRBlock)completion {
    self.keywords = keywords;
    self.block = completion;
    self.isASR = YES;
    
    [_realTimeRecognizer start];
}

- (void)stopASR {
    [_realTimeRecognizer stop];
    self.isASR = NO;
}

- (void)performBlockWithKeyword:(NSString * _Nullable)keyword error:(YCOBaseError * _Nullable)error {
    Ycore_WeakSelf(self)
    dispatch_async(dispatch_get_main_queue(), ^{
        [weakself stopASR];
        if (weakself.block) {
            weakself.block(error ? NO : YES, keyword, error);
        }
    });
}

#pragma mark —---------------------------------------------- Private
- (void)config:(BOOL)endRecognizeWhenDetectSilence {
    {
        
        //1.创建QCloudConfig实例
        NSString *appId = [YcoreUserManager sharedInstance].appId;
        NSString *secretId = [YcoreUserManager sharedInstance].secretId;
        NSString *secretKey = [YcoreUserManager sharedInstance].secretKey;
        NSString *token = nil;
        QCloudConfig *config = [[QCloudConfig alloc] initWithAppId:appId
                                                          secretId:secretId
                                                         secretKey:secretKey
                                                             token:token
                                                         projectId:0];
        config.sliceTime = 600;                             //语音分片时长600ms
        config.enableDetectVolume = NO; //是否检测音量
        config.endRecognizeWhenDetectSilence = YES; //是否检测到静音停止识别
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
        
        //2.创建QCloudRealTimeRecognizer实例
        _realTimeRecognizer = [[QCloudRealTimeRecognizer alloc] initWithConfig:config];
        
        //3.设置delegate
        _realTimeRecognizer.delegate = self;
        
        [[AVAudioSession sharedInstance] setCategory:AVAudioSessionCategoryPlayAndRecord error:nil];
        [[AVAudioSession sharedInstance] setActive:YES error:nil];
    }
}

#pragma mark - QCloudRealTimeRecognizerDelegate
- (void)realTimeRecognizerOnSliceRecognize:(QCloudRealTimeRecognizer *)recognizer result:(QCloudRealTimeResult *)result
{
    if (result.code == 0 && self.isASR) {
        NSString *text = result.text;
        text = [YcoreStringUtil deleteCharacters:text];
        if (Ycore_ValidString(text)) {
            NSLog(@"***************ASR OnSliceRecognize：%@", text);
            if ([self.keywords containsObject:text]) {
                [self performBlockWithKeyword:text error:nil];
            }
        }
    }
    else if (self.isASR) {
        YCOBaseError *error = [[YCOBaseError alloc] initWithErrorType:YcoreBaseErrorType_ASR_Fail];
        [self performBlockWithKeyword:nil error:error];
    }
}

- (void)realTimeRecognizerOnSegmentSuccessRecognize:(QCloudRealTimeRecognizer *)recognizer result:(QCloudRealTimeResult *)result
{
    if (result.code == 0 && self.isASR) {
        NSString *text = result.text;
        text = [YcoreStringUtil deleteCharacters:text];
        if (Ycore_ValidString(text)) {
            NSLog(@"***************ASR OnSegmentRecognize：%@", text);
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
        NSLog(@"***************ASR 失败：%ld", result.code);
        YCOBaseError *error = [[YCOBaseError alloc] initWithErrorType:YcoreBaseErrorType_ASR_Error localizedDesc:[NSString stringWithFormat:@"%@(%ld)", result.message, result.code]];
        [self performBlockWithKeyword:nil error:error];
    }
}

- (void)realTimeRecognizerDidFinish:(QCloudRealTimeRecognizer *)recognizer result:(NSString *)result {
    if (self.isASR) {
        NSString *text = result;
        text = [YcoreStringUtil deleteCharacters:text];
        
        NSLog(@"realTimeRecognizerDidFinish  == %@", result);
        
        if (Ycore_ValidString(text) && [self.keywords containsObject:text]) {
            [self performBlockWithKeyword:text error:nil];
        }
        else {
            YCOBaseError *error = [[YCOBaseError alloc] initWithErrorType:YcoreBaseErrorType_ASR_Fail];
            [self performBlockWithKeyword:text error:error];
        }
    }
}

- (void)realTimeRecognizerDidStartRecord:(QCloudRealTimeRecognizer *)recognizer error:(NSError *)error {
    NSLog(@"-- realTimeRecognizerDidStartRecord error == %@", error);
    if (error) {
        YCOBaseError *ybErr = [[YCOBaseError alloc] initWithErrorType:YcoreBaseErrorType_ASR_Fail localizedDesc:error.localizedDescription];
        
        [self performBlockWithKeyword:nil error:ybErr];
    }
    
    Ycore_WeakSelf(self)
    dispatch_async(dispatch_get_main_queue(), ^{
        if (weakself.didStartRecordBlock) weakself.didStartRecordBlock(error);
    });
}

@end
