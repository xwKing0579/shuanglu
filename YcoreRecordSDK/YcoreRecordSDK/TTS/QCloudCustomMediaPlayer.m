//
//  QCloudCustomMediaPlayer.m
//  YcoreRecordSDK
//
//  Created by glw on 2023/12/15.
//

#import "QCloudCustomMediaPlayer.h"
#import <AVFoundation/AVFoundation.h>


#define MAXQUEUE 9999999
typedef NS_ENUM(NSUInteger, PlayerState) {
    state_init = 0, //初始化
    state_play = 1, //播放中
    state_wait = 2, //缓冲中
    state_complete = 3, //已完成
    state_pause = 4,  //已暂停
    state_resume = 5  //恢复播放
};
@interface QCloudCustomMediaPlayer()<AVAudioPlayerDelegate>
@property (nonatomic, strong) AVAudioPlayer* mediaPlayer;
@property (nonatomic, strong) NSMutableArray *audioQueue; //语音队列
@property (nonatomic, strong) NSMutableArray<NSString *> *audioTextQueue; //语音文本队列
@property (nonatomic, strong) NSMutableArray<NSString *> *utteranceIdQueue; //语音文本队列对应的utteranceId
@property (nonatomic,copy)NSString *currentSentenceString;//正在播放的文本
@property (nonatomic,assign)NSInteger currentTextIndex;//当前播放的文本下标
@property (nonatomic,copy)NSString *utteranceId;
@property (atomic, assign) BOOL isPlaying; //是否正在播放
@property (atomic, assign) BOOL isInterrupt; //是否属于播放被打断
@property (atomic, assign) PlayerState state; //播放器状态
@property (nonatomic,strong)NSTimer* timer;
@property (nonatomic,assign)BOOL isUseData;//默认使用data直接播放，NO 表示使用文件播放


@end
@implementation QCloudCustomMediaPlayer
- (instancetype)init{
    
    self = [super init];
    if (self) {
        self.isPlaying = NO;
        self.audioQueue = [NSMutableArray array];
        self.audioTextQueue = [NSMutableArray array];
        self.utteranceIdQueue = [NSMutableArray array];
        self.currentSentenceString = @"";
        self.currentTextIndex = 0;
        self.state = state_init;
        self.isInterrupt = NO;
        self.isUseData = YES;
        TTSProxyDemo *proxy = [[TTSProxyDemo alloc] initWithObjc:self];
        self.timer = [NSTimer scheduledTimerWithTimeInterval:0.016 target:proxy selector:@selector(ProgressWithCurrentWord) userInfo:nil repeats:YES];
        [[NSRunLoop mainRunLoop] addTimer:self.timer forMode:NSRunLoopCommonModes];
    }
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(audioSessionWasInterrupted:)
                                                 name:AVAudioSessionInterruptionNotification
                                               object:nil];
    return self;

}
-(NSInteger)getAudioQueueSize{
    
    return _audioQueue.count;
}
-(BOOL)showErrorMassage{
    
    //播放队列上限，请在onTTSPlayNext回调后再入参
    if (self.audioQueue.count >= MAXQUEUE) {
        
        BOOL respond = [self.playerDelegate respondsToSelector:@selector(onTTSPlayError:)];
        if (respond) {
            
            [self.playerDelegate onTTSPlayError:[QCPlayerError getQCPlayerErrorWithMcode:QPLAYER_ERROR_CODE_PLAY_QUEUE_IS_FULL ErrorMessage:nil]];
            
        }
        return YES;
    }
    return NO;
}
-(void)addQueueWithText:(NSString*)text UtteranceId:(NSString *_Nullable)utteranceId{
    if (text == nil) {
        [self.audioTextQueue addObject:[NSNull null]];
    } else {
        [self.audioTextQueue addObject:text];
    }
    if (utteranceId == nil) {
        [self.utteranceIdQueue addObject:[NSNull null]];
    } else {
        [self.utteranceIdQueue addObject:utteranceId];
    }
    if (!self.isPlaying) {
        
        self.isPlaying = YES;
        self.currentTextIndex = 0;
        [self playAudioWithData:[self dequeue]];
        
    }

}
-(void)enqueueWithData:(NSData *_Nonnull)data Text:(NSString *_Nullable)text UtteranceId:(NSString *_Nullable)utteranceId{
    
    BOOL full =  [self showErrorMassage];
    if (full) {
        return;
    }
    if (state_complete == self.state) {
        self.state = state_init;
    }
    self.isUseData = YES;
    [self.audioQueue addObject:data];
    [self addQueueWithText:text UtteranceId:utteranceId];
   
    
}
-(void)enqueueWithFile:(NSURL *)file Text:(NSString *)text UtteranceId:(NSString *)utteranceId{
    
    BOOL full =  [self showErrorMassage];
    if (full) {
        return;
    }
    if (state_complete == self.state) {
        self.state = state_init;
    }
    self.isUseData = NO;
    [self.audioQueue addObject:file];
    [self addQueueWithText:text UtteranceId:utteranceId];
   

}
- (id) dequeue
{
    if ([self.audioQueue count] == 0) {
        return nil;
    }
    _currentSentenceString = [self.audioTextQueue objectAtIndex:0];
    _utteranceId = [self.utteranceIdQueue objectAtIndex:0];
    if ([self.playerDelegate respondsToSelector:@selector(onTTSPlayNextWithText:UtteranceId:)]) {
        if([_utteranceId isEqual:[NSNull null]]){
            _utteranceId = nil;
        }
        if([_currentSentenceString isEqual:[NSNull null]]) {
            _currentSentenceString = nil;
        }
        [self.playerDelegate onTTSPlayNextWithText:_currentSentenceString UtteranceId:_utteranceId];
        
    }
    
    //取数据
    if (_isUseData) {
        
        NSData* data = [self.audioQueue objectAtIndex:0];
        [self.audioQueue removeObjectAtIndex:0];
        [self.audioTextQueue removeObjectAtIndex:0];
        [self.utteranceIdQueue removeObjectAtIndex:0];

        return data;
    }else{
        
        NSURL* url = [self.audioQueue objectAtIndex:0];
        [self.audioQueue removeObjectAtIndex:0];
        [self.audioTextQueue removeObjectAtIndex:0];
        [self.utteranceIdQueue removeObjectAtIndex:0];

        return url;
    }
    //出队列
    
    
}
-(void)playAudioWithData:(id)data{
    
    if (!data) {
        
        return;
    }
    NSError *error = nil;
    if (_isUseData) {
        
        self.mediaPlayer = [[AVAudioPlayer alloc]initWithData:data error:&error];
        
    }else{
        
        self.mediaPlayer = [[AVAudioPlayer alloc]initWithContentsOfURL:data error:&error];
    }
    
    if ([self.playerDelegate respondsToSelector:@selector(onTTSPlayError:)] && error) {
        
        [self.playerDelegate onTTSPlayError:[QCPlayerError getQCPlayerErrorWithMcode:QPLAYER_ERROR_CODE_UNKNOW ErrorMessage:error] ];
    
    }
    
    if (_mediaPlayer) {
        _mediaPlayer.delegate = self;
        _mediaPlayer.numberOfLoops = 0;
        [_mediaPlayer play];
    }
    //通知上层开始播放
    if (self.state == state_init) {
        //初始化
        if ([self.playerDelegate respondsToSelector:@selector(onTTSPlayStart)]) {
            [self.playerDelegate performSelector:@selector(onTTSPlayStart) withObject:nil];
        }
    } else if (self.state == state_play) {
        //连续播放

        
    } else if (self.state == state_wait) {
        //缓冲完成
        if ([self.playerDelegate respondsToSelector:@selector(onTTSPlayWait)]) {
            [self.playerDelegate performSelector:@selector(onTTSPlayWait) withObject:nil];
        }
    } else if (self.state == state_resume) {
       
            if ([self.playerDelegate respondsToSelector:@selector(onTTSPlayResume)]) {
                [self.playerDelegate performSelector:@selector(onTTSPlayResume) withObject:nil];
            }
    }
    //修改播放器状态
    self.state = state_play;

    
}
- (void)resetPlay
{
    
    
    if (_mediaPlayer) {
        _mediaPlayer = nil;
    }

}
-(QCPlayerError*)StopPlay{
    
    
    if (_mediaPlayer) {
        [_mediaPlayer stop];
        _mediaPlayer.delegate = nil;
    }
    [self resetPlay];
    self.isPlaying = false;
    [self.audioQueue removeAllObjects];
    [self.audioTextQueue removeAllObjects];
    [self.utteranceIdQueue removeAllObjects];
    self.currentTextIndex = 0;
    
    //修改播放器状态
    self.state = state_complete;
    if ([self.playerDelegate respondsToSelector:@selector(onTTSPlayStop)]) {
        [self.playerDelegate performSelector:@selector(onTTSPlayStop) withObject:nil];
    }
    return NULL;
}
-(QCPlayerError*)ResumePlay{
    
    if (_mediaPlayer && ![_mediaPlayer isPlaying]) {
        
        [_mediaPlayer play];
        self.state = state_play;
        self.isInterrupt = NO;
        // player已恢复播放音频代理出去
        if ([self.playerDelegate respondsToSelector:@selector(onTTSPlayResume)]) {
            [self.playerDelegate performSelector:@selector(onTTSPlayResume) withObject:nil];
        }
    } else {
        self.state = state_resume;
    }
    return NULL;
}
- (QCPlayerError*)PausePlay
{
    if (_mediaPlayer && [_mediaPlayer isPlaying]) {
        
        [_mediaPlayer pause];
        self.state = state_pause;
        if ([self.playerDelegate respondsToSelector:@selector(onTTSPlayPause)]) {
            [self.playerDelegate performSelector:@selector(onTTSPlayPause) withObject:nil];
        }
    }
    return NULL;
}
// ************************* 回调 ***************************
- (void)audioSessionWasInterrupted:(NSNotification *)notification
{
    
    
    NSDictionary *interDict = notification.userInfo;
    NSInteger interType = [interDict[AVAudioSessionInterruptionTypeKey] integerValue];
    NSInteger secReason = [interDict[AVAudioSessionInterruptionOptionKey] integerValue] ;
    if (AVAudioSessionInterruptionTypeBegan == interType && (self.state == state_play || self.state == state_resume)) {
        
        
        self.isInterrupt = YES;
        [self PausePlay];
        if ([self.playerDelegate respondsToSelector:@selector(onTTSPlayStop)]) {
            [self.playerDelegate performSelector:@selector(onTTSPlayStop) withObject:nil];
        }
    }
    else if (AVAudioSessionInterruptionTypeEnded == interType && self.isInterrupt) {
        
        
        if ([self.playerDelegate respondsToSelector:@selector(onTTSPlayResume)]) {
            [self.playerDelegate performSelector:@selector(onTTSPlayResume) withObject:nil];
        }
        [self ResumePlay];
    }
    
    if (secReason == AVAudioSessionInterruptionOptionShouldResume && self.isInterrupt) {
        
        
        if ([self.playerDelegate respondsToSelector:@selector(onTTSPlayResume)]) {
            [self.playerDelegate performSelector:@selector(onTTSPlayResume) withObject:nil];
        }
        [self ResumePlay];
    }
}

- (void)ProgressWithCurrentWord
{
    NSInteger textIndex = self.currentSentenceString.length * _mediaPlayer.currentTime / _mediaPlayer.duration;
    if (self.isPlaying && self.currentTextIndex == textIndex) {//播放状态下需要回调
        self.currentTextIndex++;
        if(self.currentSentenceString.length < 1 ){
            return;
        }
        NSString *currentPlayString =
        [self.currentSentenceString substringWithRange:NSMakeRange((textIndex > self.currentSentenceString.length - 1)?self.currentSentenceString.length - 1:textIndex, 1)];
        BOOL respond = [self.playerDelegate respondsToSelector:@selector(onTTSPlayProgressWithCurrentWord:CurrentIndex:)];
        if (respond) {
            
            [self.playerDelegate onTTSPlayProgressWithCurrentWord:currentPlayString CurrentIndex:_currentTextIndex];
        }
    }
}

#pragma mark - AVAudioPlayerDelegate 代理方法
- (void)audioPlayerDidFinishPlaying:(AVAudioPlayer *)player successfully:(BOOL)flag
{
    
    //回调播放完成时上层已停止播放
    if (state_complete == self.state) {
        [self resetPlay];
        return;
    }
    //1. 释放player
    [self resetPlay];

    //2. 获取下一条数据
    if (_isUseData) {
        
        NSData *data = [self dequeue];
        BOOL noData = (nil == data);
        if (noData) {
            
            [self changeState];
          
        } else {
            self.currentTextIndex = 0;
            [self playAudioWithData:data];
        }

    }else{
        
        NSURL *url = [self dequeue];
        BOOL noData = (nil == url);
        if (noData) {
         
            [self changeState];
        } else {
            self.currentTextIndex = 0;
            [self playAudioWithData:url];
        }
    }
   
}
-(void)changeState{
   
    //设置未播放状态
    self.isPlaying = false;
    //修改播放器状态
    self.state = state_wait;
    //回调onPlayWait
    if ([self.playerDelegate respondsToSelector:@selector(onTTSPlayWait)]) {
        [self.playerDelegate performSelector:@selector(onTTSPlayWait) withObject:nil];
    }
}
/* if an error occurs while decoding it will be reported to the delegate. */
- (void)audioPlayerDecodeErrorDidOccur:(AVAudioPlayer *)player error:(NSError * __nullable)error {
    //设置未播放状态
    self.isPlaying = false;
    //修改播放器状态
    self.state = state_complete;
    self.currentTextIndex = 0;
    if ([self.playerDelegate respondsToSelector:@selector(onTTSPlayError:)] && error) {
        
        [self.playerDelegate onTTSPlayError:[QCPlayerError getQCPlayerErrorWithMcode:QPLAYER_ERROR_CODE_UNKNOW ErrorMessage:error] ];
    
    }
    if ([self.playerDelegate respondsToSelector:@selector(onTTSPlayStop)]) {
        [self.playerDelegate performSelector:@selector(onTTSPlayStop) withObject:nil];
    }
}
// ************************** 内存回收 **********************************

- (void)dealloc
{
    if (_mediaPlayer) {
        _mediaPlayer = nil;
    }
    [[NSNotificationCenter defaultCenter] removeObserver:self name:AVAudioSessionInterruptionNotification object:nil];
    [self.timer invalidate];
    self.timer = nil;
}

@end

@interface TTSProxyDemo()
@property (nonatomic, weak) id object;
@end
@implementation TTSProxyDemo
- (instancetype)initWithObjc:(id)object {
    self.object = object;
    return self;
}
- (void)forwardInvocation:(NSInvocation *)invocation {
    if ([self.object respondsToSelector:invocation.selector]) {
        [invocation invokeWithTarget:self.object];
    }
}
- (NSMethodSignature *)methodSignatureForSelector:(SEL)sel {
    return [self.object methodSignatureForSelector:sel];
}
@end
