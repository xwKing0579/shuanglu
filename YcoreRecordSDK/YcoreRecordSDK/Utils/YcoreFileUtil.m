//
//  YcoreFileUtil.m
//  YcoreRecordSDK
//
//  Created by glw on 2020/12/22.
//

#import "YcoreFileUtil.h"
#import <AVFoundation/AVFoundation.h>

@implementation YcoreFileUtil

+(NSString *)getDocumentDirPath {
    return NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES)[0];
}

///通过uuid生成视频路径,视频在document下的video目录下
+(NSString *)generateVideoRelativePathWithUUID:(NSString *)uuid {
    NSString *documentPath = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES)[0];
    NSString *videoDir = [documentPath stringByAppendingString:@"/ycVideo"];
    NSFileManager *fileManager = [NSFileManager defaultManager];
    if(![fileManager fileExistsAtPath:videoDir]){
        [fileManager createDirectoryAtPath:videoDir withIntermediateDirectories:YES attributes:nil error:nil];
    }
    return [NSString stringWithFormat:@"/ycVideo/%@.mp4", uuid];
}
///通过uuid生成图片路径
+(NSString *)generateImageRelativePathWithUUID:(NSString *)uuid {
    NSString *documentPath = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES)[0];
    NSString *imageDir = [documentPath stringByAppendingString:@"/ycImage"];
    NSFileManager *fileManager = [NSFileManager defaultManager];
    if(![fileManager fileExistsAtPath:imageDir]){
        [fileManager createDirectoryAtPath:imageDir withIntermediateDirectories:YES attributes:nil error:nil];
    }
    return [NSString stringWithFormat:@"/ycImage/%@.jpg" ,uuid];
}

///通过uuid生成缩略图图片路径
+(NSString *)generateThumbNailImageRelativePathWithUUID:(NSString *)uuid {
    NSString *documentPath = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES)[0];
    NSString *thumbImageDir = [documentPath stringByAppendingString:@"/ycThumbImage"];
    NSFileManager *fileManager = [NSFileManager defaultManager];
    if(![fileManager fileExistsAtPath:thumbImageDir]){
        [fileManager createDirectoryAtPath:thumbImageDir withIntermediateDirectories:YES attributes:nil error:nil];
    }
    return [NSString stringWithFormat:@"/ycThumbImage/%@.jpg" ,uuid];
}

///获取某个位置视频的第一帧图片
+(UIImage *)getVideoThumbNailImageWithVideoPath:(NSString *)videoPath {
    if(videoPath == nil){ return nil; }
    NSURL *videoURL = [NSURL fileURLWithPath:videoPath];
    AVURLAsset *asset = [[AVURLAsset alloc] initWithURL:videoURL options:nil];
    AVAssetImageGenerator *gen = [[AVAssetImageGenerator alloc] initWithAsset:asset];
    gen.appliesPreferredTrackTransform = YES;
    CMTime time = CMTimeMakeWithSeconds(0.0, 600);
    NSError *error = nil;
    CMTime actualTime;
    CGImageRef image = [gen copyCGImageAtTime:time actualTime:&actualTime error:&error];
    UIImage *thumb = [[UIImage alloc] initWithCGImage:image];
    CGImageRelease(image);
    return thumb;
}


+(int64_t)getFileSizeWithPath:(NSString *)filePath {
    NSFileManager *fileManager = [NSFileManager defaultManager];
    NSError *error;
    int64_t fileSize = [[[fileManager attributesOfItemAtPath:filePath error:&error] objectForKey:NSFileSize] longLongValue];
    return fileSize;
}

///获取视频时长
+(NSInteger)getVideoDurationWithPath:(NSString *)videoPath {
    NSInteger seconds = 0;
    NSURL *fileUrl = [NSURL fileURLWithPath:videoPath];
    if (fileUrl) {
        NSString *mediaType = fileUrl.pathExtension;
        AVURLAsset * asset = [AVURLAsset assetWithURL:fileUrl];
        CMTime duration = kCMTimeZero;
        if ([mediaType isEqualToString:@"mp4"]) {
            duration = asset.duration;
        }
        seconds = (NSInteger)CMTimeGetSeconds(duration);
    }
    
    return seconds;
    
}

///获取视频中音频时长
+(NSInteger)getAudioDurationWithPath:(NSString *)audioPath {
    NSInteger seconds = 0;
    NSURL *fileUrl = [NSURL fileURLWithPath:audioPath];
    if (fileUrl) {
        NSString *mediaType = fileUrl.pathExtension;
        AVURLAsset * asset = [AVURLAsset assetWithURL:fileUrl];
        CMTime duration = kCMTimeZero;
        if ([mediaType isEqualToString:@"mp3"]) {
            duration = asset.duration;
        }
        else if ([mediaType isEqualToString:@"mp4"]) {
            NSArray *tracks = [asset tracksWithMediaType:AVMediaTypeAudio];
            AVAssetTrack *track = tracks.firstObject;
            if (track) {
                duration = track.timeRange.duration;
            }
        }
        seconds = (NSInteger)CMTimeGetSeconds(duration);
    }
    
    return seconds;
    
}

@end
