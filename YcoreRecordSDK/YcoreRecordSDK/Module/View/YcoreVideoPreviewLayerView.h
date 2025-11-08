//
//  YcoreVideoPreviewLayerView.h
//  YcoreRecordSDK
//
//  Created by glw on 2021/5/10.
//

#import "YcoreBaseView.h"

NS_ASSUME_NONNULL_BEGIN

/**
 缩放预览回调
 @param isBig  当前状态是否为大屏
 */
typedef void(^YcoreVideoPreviewLayerViewZoomBlock)(BOOL isBig);

@interface YcoreVideoPreviewLayerView : YcoreBaseView


@property (nonatomic,copy) YcoreVideoPreviewLayerViewZoomBlock zoomBlock;

/** 设置远端的预览 */
- (void)setRemoteRenderView:(UIView *)remoteRenderView;

@end
NS_ASSUME_NONNULL_END
