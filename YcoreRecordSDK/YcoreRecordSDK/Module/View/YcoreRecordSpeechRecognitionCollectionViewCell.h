//
//  YcoreRecordSpeechRecognitionCollectionViewCell.h
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/6.
//

#import "YcoreRecognitionCollectionViewCell.h"
#import "YCOCommonEnum.h"

NS_ASSUME_NONNULL_BEGIN

@class YcoreRecordSpeechRecognitionCollectionViewCellModel;

/** 语音识别cell */
@interface YcoreRecordSpeechRecognitionCollectionViewCell : YcoreRecognitionCollectionViewCell

@end

@interface YcoreRecordSpeechRecognitionCollectionViewCellModel : YcoreRecognitionCollectionViewCellModel

@property (nonatomic,copy) NSString *keyword;

- (NSString *)text;

@end

NS_ASSUME_NONNULL_END
