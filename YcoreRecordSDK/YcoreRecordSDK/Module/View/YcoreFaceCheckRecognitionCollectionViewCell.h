//
//  YcoreFaceCheckRecognitionCollectionViewCell.h
//  YcoreHzKit
//
//  Created by glw on 2021/5/6.
//  Copyright © 2021 Denny. All rights reserved.
//

#import "YcoreRecognitionCollectionViewCell.h"

NS_ASSUME_NONNULL_BEGIN

@interface YcoreFaceCheckRecognitionCollectionViewCell : YcoreRecognitionCollectionViewCell

@end

@interface YcoreFaceCheckRecognitionCollectionViewCellModel : YcoreRecognitionCollectionViewCellModel

/** 采集到的人脸图片base64字符串 */
@property (nonatomic,copy) NSString *faceImageBase64Str;

@end

NS_ASSUME_NONNULL_END
