//
//  YcoreVideoPlayerViewController.h
//  YcoreRecordSDK
//
//  Created by glw on 2020/12/31.
//

#import "YcoreBaseViewController.h"

NS_ASSUME_NONNULL_BEGIN

/** 视频播放器 */
@interface YcoreVideoPlayerViewController : YcoreBaseViewController

@property(nonatomic,copy)NSString *filePath;
@property(nonatomic,copy)NSString *videoTitle;

@end

NS_ASSUME_NONNULL_END
