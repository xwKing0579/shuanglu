//
//  YcoreFileUtil.h
//  YcoreRecordSDK
//
//  Created by glw on 2020/12/22.
//

#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface YcoreFileUtil : NSObject

///获取document目录
+(NSString *)getDocumentDirPath;
///通过uuid生成视频路径
+(NSString *)generateVideoRelativePathWithUUID:(NSString *)uuid;
///通过uuid生成图片路径
+(NSString *)generateImageRelativePathWithUUID:(NSString *)uuid;
///通过uuid生成缩略图图片路径
+(NSString *)generateThumbNailImageRelativePathWithUUID:(NSString *)uuid;


///获取某个位置视频的第一帧图片
+(UIImage *)getVideoThumbNailImageWithVideoPath:(NSString *)videoPath;
///获取某个文件的大小
+(int64_t)getFileSizeWithPath:(NSString *)filePath;
///获取视频的时长
+(NSInteger)getVideoDurationWithPath:(NSString *)videoPath;
///获取视频中音频时长
+(NSInteger)getAudioDurationWithPath:(NSString *)audioPath;

@end

NS_ASSUME_NONNULL_END
