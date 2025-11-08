//
//  YcoreRecordPreviewViewController.h
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/5.
//

#import "YcoreBaseViewController.h"

///view
#import "YcoreVideoPreviewView.h"

///manager
#import "YcoreRTCUserManager.h"

///model
#import "YcoreNetworkQualityModel.h"

NS_ASSUME_NONNULL_BEGIN

/** 负责录制时负责采集、预览、识别、通话功能 */
@interface YcoreRecordPreviewViewController : YcoreBaseViewController

@property (nonatomic,copy) NSAttributedString *notice;
@property (nonatomic,copy) NSString *durationString;
/** 是否远程录制。默认值为NO:不是。 */
@property (nonatomic,assign) BOOL isRTC;

/** 是否显示人脸数量的标签 */
- (void)setFaceNumberLabHidden:(BOOL)isHidden;

/** 显示识别辅助框 */
- (void)showRecognizeAssistViewWithRoleType:(YcoreRTCIdentityType)roleType type:(YcorePreviewAssistViewType)type;
/** 隐藏识别辅助框 */
- (void)hiddenRecognizeAssistView;

- (void)setRemoteNetworkQuality:(NSArray<YcoreNetworkQualityModel *> * _Nullable)remoteNetworkQuality;

@end

NS_ASSUME_NONNULL_END
