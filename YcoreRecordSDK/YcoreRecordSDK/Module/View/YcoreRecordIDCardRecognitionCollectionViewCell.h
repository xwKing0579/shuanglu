//
//  YcoreRecordIDCardRecognitionCollectionViewCell.h
//  YcoreRecordSDK
//
//  Created by glw on 2021/3/17.
//

#import "YcoreRecognitionCollectionViewCell.h"
#import "YCOCommonEnum.h"

NS_ASSUME_NONNULL_BEGIN

/** 身份证识别cell */
@interface YcoreRecordIDCardRecognitionCollectionViewCell : YcoreRecognitionCollectionViewCell

@end

@interface YcoreRecordIDCardRecognitionCollectionViewCellModel : YcoreRecognitionCollectionViewCellModel

/** 识别结果 */
@property (nonatomic,copy) NSString *result;

@property (nonatomic,assign) BOOL isFront;

/** 点击采集按钮回调 */
@property (nonatomic,copy) void(^captureBlock)(void);

- (NSString *)text;

@end

NS_ASSUME_NONNULL_END
