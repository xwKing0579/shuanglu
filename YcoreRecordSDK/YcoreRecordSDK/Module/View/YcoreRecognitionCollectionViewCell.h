//
//  YcoreRecognitionCollectionViewCell.h
//  YcoreRecordSDK
//
//  Created by glw on 2021/3/17.
//

#import "YcoreRecordTipListBaseCollectionViewCell.h"
#import "YCOCommonEnum.h"

///view
#import "YcoreGifImageView.h"

NS_ASSUME_NONNULL_BEGIN

@interface YcoreRecognitionCollectionViewCell : YcoreRecordTipListBaseCollectionViewCell

@property (nonatomic,strong) UIImageView *stateImageView;
@property (nonatomic,strong) YcoreGifImageView *loadingImageView;
@property (nonatomic,strong) UILabel *stateTextLab;
@property (nonatomic,strong) UIButton *reRecognitionBtn;
/** 重新识别按钮点击回调 */
@property (nonatomic,copy) void(^reRecognitionBlock)(void);

@end

@interface YcoreRecognitionCollectionViewCellModel : YcoreRecordTipListBaseCollectionViewCellModel

/** 识别状态 */
@property (nonatomic,assign) YcoreRecognitionState state;
/** 识别失败的原因 */
@property (nonatomic,copy) NSString *errorMsg;
/** 重新识别回调 */
@property (nonatomic,copy) void(^rerecognitionBlock)(void);

- (NSString *)text;

@end

NS_ASSUME_NONNULL_END
