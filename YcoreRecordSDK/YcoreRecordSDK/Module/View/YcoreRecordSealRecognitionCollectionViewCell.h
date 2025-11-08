//
//  YcoreRecordSealRecognitionCollectionViewCell.h
//  YcoreRecordSDK
//
//  Created by glw on 2022/11/18.
//

#import "YcoreRecognitionCollectionViewCell.h"

NS_ASSUME_NONNULL_BEGIN

/** 印章识别cell */
@interface YcoreRecordSealRecognitionCollectionViewCell : YcoreRecognitionCollectionViewCell

/** 姓名 */
@property (nonatomic,copy) NSString *sealContent;

@end


@interface YcoreRecordSealRecognitionCollectionViewCellModel : YcoreRecognitionCollectionViewCellModel

/** 印章内容 */
@property (nonatomic,copy) NSString *sealContent;

@property (nonatomic,copy) NSString *title;

/** 点击采集按钮回调 */
@property (nonatomic,copy) void(^captureBlock)(void);

- (NSString *)text;

@end

NS_ASSUME_NONNULL_END
