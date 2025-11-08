//
//  YcoreBGMManager.m
//  YcoreBGMManager
//
//  Created by glw on 2021/8/25.
//

#import "YcoreBGMManager.h"
#import "YcoreStringUtil.h"
#import "YcoreRecordSDKDef.h"

@interface YcoreBGMManager ()

///当前TTS的文本
@property (nonatomic,copy) NSString *text;

@property (nonatomic,assign) BOOL isPlayBGM;
///当前播报的音频文件索引
@property (nonatomic,assign) NSInteger index;
///所有音频文件缓存路径的集合
@property (nonatomic,strong) NSMutableArray *audioFilePathList;

@end

@implementation YcoreBGMManager

- (instancetype)init {
    self = [super init];
    if (self) {
        _isPlayBGM = NO;
        _index = 0;
        _audioFilePathList = [NSMutableArray array];
    }
    return self;
}

- (void)addAudioPath:(NSString *)audioPath {
    if (![[NSFileManager defaultManager] fileExistsAtPath:audioPath]) return;
    
    [self.audioFilePathList addObject:audioPath];
    if (!self.isPlayBGM) {
        self.index++;
        [self playBGM];
    }
}

- (void)startBGM {
    [self stopBGM];
    self.index = -1;
    for (NSString *path in self.audioFilePathList) {
        [[NSFileManager defaultManager] removeItemAtPath:path error:nil];
    };
    [self.audioFilePathList removeAllObjects];
}

- (void)stopBGM {
    self.isPlayBGM = NO;
    [self.rtcManager stopAudioEffectWithSoundId:self.index];
}

- (void)pauseBGM {
    [self.rtcManager pauseAudioEffectWithSoundId:self.index];
}

- (void)resumeBGM {
    [self.rtcManager resumeAudioEffectWithSoundId:self.index];
}

#pragma mark — Private
- (void)playBGM {
    NSString *path = [self getCurrentAudioFilePath];
    NSLog(@"++++++ playBGM path == %@", path);
    if (Ycore_ValidString(path)) {
        Ycore_WeakSelf(self)
        self.isPlayBGM = YES;
        [self.rtcManager playAudioEffectWithSoundId:self.index filePath:path progress:^(CGFloat value) {
            if (weakself.progress) weakself.progress(weakself.index, value);
        } completion:^(YCOBaseError * _Nullable error) {
            NSLog(@"++++++ playBGM error == %@, path == %@", error, path);
            if (weakself.index + 1 < self.audioFilePathList.count) {
                weakself.index++;
                [weakself playBGM];
            }
            else {
                weakself.isPlayBGM = NO;
                if (weakself.playfinishedBlock) weakself.playfinishedBlock(nil);
            }
        }];
    }
}

- (NSString *)getCurrentAudioFilePath {
    NSString *filePath = nil;
    if (Ycore_ValidArrayCountGreaterNum(self.audioFilePathList, self.index)) {
        filePath = self.audioFilePathList[self.index];
    }
    return filePath;
}

@end
