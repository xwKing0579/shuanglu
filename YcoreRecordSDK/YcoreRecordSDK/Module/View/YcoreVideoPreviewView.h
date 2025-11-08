//
//  YcoreVideoPreviewView.h
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/5.
//

#import "YcoreBaseView.h"

#import "YcoreNetworkStateView.h"
#import "YcoreVideoPreviewLayerView.h"

NS_ASSUME_NONNULL_BEGIN

/** 预览辅助视图的类型 */
typedef NS_ENUM(NSUInteger, YcorePreviewAssistViewType) {
    /** 长方形 */
    YcorePreviewAssistViewType_Rectangle = 0,
    /** 圆形 */
    YcorePreviewAssistViewType_Circle,
};

@class YcoreLayerAssistView;
@class YcoreHollowAssistView;
@class YcorePreviewAssistView;

@interface YcoreVideoPreviewView : YcoreBaseView

/** 预览图层 */
@property (nonatomic,strong, nullable) YcoreVideoPreviewLayerView *previewView;
/** 人脸的rect字符串集合 */
@property (nonatomic,strong) NSArray<NSString *> *faceRects;
/** 身份 */
@property (nonatomic,copy) NSString *role;
/** 录制时间 */
@property (nonatomic,copy) NSString *duration;
/** 定位地址 */
@property (nonatomic,copy) NSString *locationAddress;
/** 是否隐藏人脸数量标签。默认值为NO:不隐藏。 */
@property (nonatomic,assign) BOOL hiddenFaceNumberLab;
/** 是否隐藏识别辅助view。默认值为NO:不隐藏。 */
@property (nonatomic,assign) BOOL hiddenRecognizeAssistView;
/** 是否远程录制。默认值为NO:不是。 */
@property (nonatomic,assign) BOOL isRTC;
/** 是否远程预览。默认值为NO:不是，即本地预览。 */
@property (nonatomic,assign) BOOL isRemote;
/** 要求人脸数量。 */
@property (nonatomic,assign) NSInteger requireFaceNum;

/** 辅助view的类型 */
@property (nonatomic,assign) YcorePreviewAssistViewType recognizeAssistViewType;

@property (nonatomic,assign) YcoreNetPingState networkState;

@end

/** 证件识别辅助view */
@interface YcorePreviewAssistView : YcoreBaseView

@property (nonatomic,assign) YcorePreviewAssistViewType type;

- (void)reload;

@end

/** 镂空view */
@interface YcoreHollowAssistView : YcoreBaseView

/** 镂空部分的内边距 */
@property (nonatomic,assign) UIEdgeInsets hollowInsets;
@property (nonatomic,assign) YcorePreviewAssistViewType type;

@end

/** 边框view */
@interface YcoreLayerAssistView : YcoreBaseView

@property (nonatomic,strong) UIColor *layerColor;
@property (nonatomic,assign) YcorePreviewAssistViewType type;

@end

NS_ASSUME_NONNULL_END
