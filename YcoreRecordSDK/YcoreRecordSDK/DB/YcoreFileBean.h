//
//  YcoreFileModel.h
//  YcoreVideoCapture
//
//  Created by 苟欣 on 2017/12/22.
//  Copyright © 2017年 苟欣. All rights reserved.
//

#import <Foundation/Foundation.h>

typedef enum : NSUInteger {
    YcoreFileTypeVideo = 0,
    YcoreFileTypeImage = 4
} YcoreFileType;

////上传状态
typedef enum : NSUInteger {
    YcoreFileUploadStateNotUpload = 0,
    YcoreFileUploadStateUploaded = 1
} YcoreFileUploadState;

//下载状态
typedef enum : NSUInteger {
    YcoreFileUploadStateNotDownload = 0,
    YcoreFileUploadStateDownloaded = 1
} YcoreFileDownloadState;

///视频类型
typedef enum : NSUInteger {
    /** 本地采集录制视频 */
    YcoreVideoTypeCapture = 0,
    
    /** 远程通话视频 */
    YcoreVideoTypeRemote = 1,
    
    /** 本地录屏视频 */
    YcoreVideoTypeRelayScreen = 2,
} YcoreVideoType;

///录制的文件(视频，图片)的modle
@interface YcoreFileBean : NSObject

///自身的唯一标识
@property (nonatomic,copy) NSString *fileId;
///关联的业务单id
@property (nonatomic,copy) NSString *transactionId;
///文件标题
@property (nonatomic,copy) NSString *title;
///文件路径
@property (nonatomic,copy) NSString *filePath;
///文件大小
@property (nonatomic,assign)NSInteger fileSize;
///文件md5
@property (nonatomic,copy)NSString *fileMd5;
///缩略图路径
@property (nonatomic,copy)NSString *posterPath;
///文件类型
@property (nonatomic,assign)YcoreFileType fileType;
///视频类型
@property (nonatomic,assign)YcoreVideoType videoType;
///视频的时间
@property (nonatomic,assign)NSInteger videoDuration;
///点击开始录制时的时间
@property (nonatomic,strong)NSDate *videoStartTime;
/** 已上传的size */
@property (nonatomic,assign)int64_t uploadedSize;
/** 是否上传成功 */
@property (nonatomic,assign)YcoreFileUploadState fileUploadState;

//是否播放了语音
@property (nonatomic,assign)BOOL isPlayedVoice;

/** 以下属性与视频通话有关，如果是本地录制可以不设置*/
////是否为视频通话
@property (nonatomic,assign) BOOL isTRTC;
////视频通话房间号
@property (nonatomic,copy) NSString *roomId;

- (NSString *)getFullFilePath;

- (NSString *)getFullPosterPath;

/** 清理资源（视频，图片等） */
- (void)clearFileResource;

/** 删除缓存的视频或图片文件数据 */
- (void)clearFileData;

/** 删除缩略图 */
- (void)clearPosterData;

/** 删除缓存的uploadId */
- (void)clearUploadId;

@end
