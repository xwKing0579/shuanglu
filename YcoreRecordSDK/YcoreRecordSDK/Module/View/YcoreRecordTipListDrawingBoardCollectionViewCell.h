//
//  YcoreRecordTipListDrawingBoardCollectionViewCell.h
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/12.
//

#import "YcoreRecordTipListBaseCollectionViewCell.h"
#import "YcoreSignManager.h"

NS_ASSUME_NONNULL_BEGIN

@class YcoreSignDrawingBoardView;

/** 签字画板 */
@interface YcoreRecordTipListDrawingBoardCollectionViewCell : YcoreRecordTipListBaseCollectionViewCell

@end

@interface YcoreRecordTipListDrawingBoardCollectionViewCellModel : YcoreRecordTipListBaseCollectionViewCellModel

@property (nonatomic,strong) UIView *signView;
@property (nonatomic,copy) YcoreSignAction confirmAction;
@property (nonatomic,copy) YcoreSignAction clearAction;
@property (nonatomic,copy) YcoreSignAction cancelAction;
@property (nonatomic,copy) NSString *signWebUrl;

@end

@interface YcoreSignDrawingBoardView : YcoreBaseView

@property (nonatomic,copy) YcoreSignAction confirmAction;
@property (nonatomic,copy) YcoreSignAction clearAction;
@property (nonatomic,copy) YcoreSignAction cancelAction;

- (void)addSignView:(UIView *)signView;

@end

NS_ASSUME_NONNULL_END
