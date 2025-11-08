//
//  YcoreCollectionViewAligmentLayout.h
//  YcoreRecordSDK
//
//  Created by glw on 2020/12/30.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSInteger, YcoreCollectionViewItemsHorizontalAlignment) {
    YcoreCollectionViewItemsHorizontalAlignmentFlow,   /**< 水平流式(水平方向效果与 UICollectionViewDelegateFlowLayout 一致) */
    YcoreCollectionViewItemsHorizontalAlignmentLeft,   /**< 水平居左 */
    YcoreCollectionViewItemsHorizontalAlignmentCenter, /**< 水平居中 */
    YcoreCollectionViewItemsHorizontalAlignmentRight   /**< 水平居右 */
};

typedef NS_ENUM(NSInteger, YcoreCollectionViewItemsVerticalAlignment) {
    YcoreCollectionViewItemsVerticalAlignmentCenter,   /**< 竖直方向居中 */
    YcoreCollectionViewItemsVerticalAlignmentTop,      /**< 竖直方向顶部对齐 */
    YcoreCollectionViewItemsVerticalAlignmentBottom    /**< 竖直方向底部对齐 */
};

typedef NS_ENUM(NSInteger, YcoreCollectionViewItemsDirection) {
    YcoreCollectionViewItemsDirectionLTR,              /**< 排布方向从左到右 */
    YcoreCollectionViewItemsDirectionRTL               /**< 排布方向从右到左 */
};

@class YcoreCollectionViewAligmentLayout;

/// 扩展 UICollectionViewDelegateFlowLayout 协议，添加设置水平竖直对齐方式及 items 排布方向协议方法
@protocol YcoreCollectionViewAligmentLayoutDelegate <UICollectionViewDelegateFlowLayout>

@optional

/// 设置不同 section items 水平方向的对齐方式
/// @param collectionView UICollectionView 对象
/// @param layout 布局对象
/// @param section section
- (YcoreCollectionViewItemsHorizontalAlignment)collectionView:(UICollectionView *)collectionView layout:(YcoreCollectionViewAligmentLayout *)layout itemsHorizontalAlignmentInSection:(NSInteger)section;

/// 设置不同 section items 竖直方向的对齐方式
/// @param collectionView UICollectionView 对象
/// @param layout 布局对象
/// @param section section
- (YcoreCollectionViewItemsVerticalAlignment)collectionView:(UICollectionView *)collectionView layout:(YcoreCollectionViewAligmentLayout *)layout itemsVerticalAlignmentInSection:(NSInteger)section;

/// 设置不同 section items 的排布方向
/// @param collectionView UICollectionView 对象
/// @param layout 布局对象
/// @param section section
- (YcoreCollectionViewItemsDirection)collectionView:(UICollectionView *)collectionView layout:(YcoreCollectionViewAligmentLayout *)layout itemsDirectionInSection:(NSInteger)section;

@end

/// 在 UICollectionViewFlowLayout 基础上，自定义 UICollectionView 对齐布局
///
/// 实现以下功能：
/// 1. 设置水平方向对齐方式：流式（默认）、居左、居中、居右、平铺；
/// 2. 设置竖直方向对齐方式：居中（默认）、置顶、置底；
/// 3. 设置显示条目排布方向：从左到右（默认）、从右到左。


@interface YcoreCollectionViewAligmentLayout : UICollectionViewFlowLayout

/// 水平方向对齐方式，默认为流式 YcoreCollectionViewItemsHorizontalAlignmentFlow
@property (nonatomic) YcoreCollectionViewItemsHorizontalAlignment itemsHorizontalAlignment;
/// 竖直方向对齐方式，默认为居中 YcoreCollectionViewItemsVerticalAlignmentCenter
@property (nonatomic) YcoreCollectionViewItemsVerticalAlignment itemsVerticalAlignment;
/// items 排布方向，默认为从左到右 YcoreCollectionViewItemsDirectionLTR
@property (nonatomic) YcoreCollectionViewItemsDirection itemsDirection;

@end

@interface YcoreCollectionViewAligmentLayout (unavailable)

// 禁用 setScrollDirection: 方法，不可设置滚动方向，默认为竖直滚动 UICollectionViewScrollDirectionVertical
- (void)setScrollDirection:(UICollectionViewScrollDirection)scrollDirection NS_UNAVAILABLE;

@end

NS_ASSUME_NONNULL_END
