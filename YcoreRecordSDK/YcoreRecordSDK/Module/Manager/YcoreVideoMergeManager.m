//
//  YcoreVideoMergeManager.m
//  YcoreRecordSDK
//
//  Created by glw on 2022/8/6.
//

#import "YcoreVideoMergeManager.h"

#import "ffmpeg.h"

#import "YcoreFileUtil.h"
#import "YcoreStringUtil.h"

@interface YcoreVideoMergeManager ()
@property (nonatomic, assign) BOOL isRuning;
@property (nonatomic, assign) BOOL isBegin;
@property (nonatomic, assign) long long fileDuration;
@property (nonatomic, copy) NSString *outPutString;
@property (nonatomic, copy) NSString *video1Path;
@property (nonatomic, copy) NSString *video2Path;
@property (nonatomic, copy) NSString *ts2Path;
@property (nonatomic, copy) NSString *ts1Path;
@property (nonatomic, assign) NSInteger mergeIndex;
@property (nonatomic, copy) void (^processBlock)(float process);
@property (nonatomic, copy) void (^completionBlock)(NSError *error,NSString *outPutPath);
@end

@implementation YcoreVideoMergeManager

/// 单例对象
+ (instancetype)sharedInstance {
    static YcoreVideoMergeManager *_sharedSingleton = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        //不能再使用alloc方法
        //因为已经重写了allocWithZone方法，所以这里要调用父类的分配空间的方法
        _sharedSingleton = [[super allocWithZone:NULL] init];
    });
    return _sharedSingleton;
}

- (void)mergeVideo:(NSString *)filePath1
         filePath2:(NSString *)filePath2
      processBlock:(void (^)(float process))processBlock
      completionBlock:(void (^)(NSError *error,NSString *outPutPath))completionBlock {
    filePath1 = [[YcoreFileUtil getDocumentDirPath] stringByAppendingString:filePath1];
    filePath2 = [[YcoreFileUtil getDocumentDirPath] stringByAppendingString:filePath2];
    self.video1Path = filePath1;
    self.video2Path = filePath2;
    self.processBlock = processBlock;
    self.completionBlock = completionBlock;
    self.isBegin = NO;
    [[[NSThread alloc] initWithTarget:self selector:@selector(runCmd) object:nil] start];
}

- (void)runCmd{
    char *movie1 = (char *)[self.video1Path UTF8String];
    char *movie2 = (char *)[self.video2Path UTF8String];
    NSString *ts1Path = [[NSString stringWithFormat:@"%@/ycVideo/",[YcoreFileUtil getDocumentDirPath]] stringByAppendingPathComponent:@"1.ts"];
    NSString *ts2Path = [[NSString stringWithFormat:@"%@/ycVideo/",[YcoreFileUtil getDocumentDirPath]] stringByAppendingPathComponent:@"2.ts"];
    if([[NSFileManager defaultManager] fileExistsAtPath:ts1Path]){
        [[NSFileManager defaultManager] removeItemAtPath:ts1Path error:nil];
    }
    if([[NSFileManager defaultManager] fileExistsAtPath:ts2Path]) {
        [[NSFileManager defaultManager] removeItemAtPath:ts2Path error:nil];
    }
    self.ts1Path = ts1Path;
    self.ts2Path = ts2Path;
    char *ts1  = (char *)[ts1Path UTF8String];
    char *ts2  = (char *)[ts2Path UTF8String];
    char *inVideo = (char *)[[NSString stringWithFormat:@"concat:%s|%s",ts1,ts2] UTF8String];
    NSString *uuid = [YcoreStringUtil uuidStr];
    NSString *outpp = [YcoreFileUtil generateVideoRelativePathWithUUID:uuid];
    NSString *outPutPath = [[YcoreFileUtil getDocumentDirPath] stringByAppendingString:outpp] ;
    self.outPutString = outpp;
    char *outPut = (char *)[outPutPath UTF8String];
//    NSLog(@"视频1路径= %@",self.video1Path);
//    NSLog(@"视频2路径= %@",self.video2Path);
//    NSLog(@"最后保存路径= %@",outPutPath);
    self.isRuning = YES;
    //    dispatch_async(dispatch_get_global_queue(0, 0), ^{
    char* a1[] = {
        "ffmpeg",
        "-i",
        movie1,
        "-vcodec",
        "copy",
        "-acodec",
        "copy",
        "-vbsf",
        "h264_mp4toannexb",
        ts1
    };
    ffmpeg_main(sizeof(a1)/sizeof(*a1), a1);
    
    char* a2[] = {
        "ffmpeg",
        "-i",
        movie2,
        "-vcodec",
        "copy",
        "-acodec",
        "copy",
        "-vbsf",
        "h264_mp4toannexb",
        ts2
    };
    ffmpeg_main(sizeof(a2)/sizeof(*a2), a2);
    
    char* a3[] = {
        "ffmpeg",
        "-i",
        inVideo,
        "-acodec",
        "copy",
        "-vcodec",
        "copy",
        "-absf",
        "aac_adtstoasc",
        outPut
    };
    ffmpeg_main(sizeof(a3)/sizeof(*a3), a3);
    //       });
    
//    NSLog(@"+++++ merge end");
    
    dispatch_async(dispatch_get_main_queue(), ^{
        YcoreVideoMergeManager *mgr = [YcoreVideoMergeManager sharedInstance];
        if(mgr.outPutString != nil && mgr.outPutString.length > 0 && mgr.completionBlock != nil) {
            mgr.completionBlock(nil,mgr.outPutString);
        }
        mgr.completionBlock = nil;
    });
}

// 设置总时长
+ (void)setDuration:(long long)time {
    [YcoreVideoMergeManager sharedInstance].fileDuration = time;
//    NSLog(@"merge video duration == %ld", time);
}

// 设置当前时间
+ (void)setCurrentTime:(long long)time {
    YcoreVideoMergeManager *mgr = [YcoreVideoMergeManager sharedInstance];
    mgr.isBegin = YES;
    if (mgr.processBlock && mgr.fileDuration) {
        float process = time/(mgr.fileDuration * 1.00);
        dispatch_async(dispatch_get_main_queue(), ^{
            mgr.mergeIndex ++;
               mgr.processBlock(process);
            if( mgr.mergeIndex == 3) {
                mgr.mergeIndex = 0;
//                if(mgr.outPutString != nil && mgr.outPutString.length > 0 && mgr.completionBlock != nil) {
//                    mgr.completionBlock(nil,mgr.outPutString);
//                }
//                mgr.completionBlock = nil;
            }
   
        });
    }
}

// 转换停止
+ (void)stopRuning {
    YcoreVideoMergeManager *mgr = [YcoreVideoMergeManager sharedInstance];
    NSError *error = nil;
    // 判断是否开始过
    if (!mgr.isBegin) {
        // 没开始过就设置失败
        error = [NSError errorWithDomain:@"合并失败"
                                    code:0
                                userInfo:nil];
    }
    if (mgr.completionBlock) {
        dispatch_async(dispatch_get_main_queue(), ^{
//            mgr.completionBlock(error,mgr.outPutString);
        });
    }
    
    mgr.isRuning = NO;
}

@end
