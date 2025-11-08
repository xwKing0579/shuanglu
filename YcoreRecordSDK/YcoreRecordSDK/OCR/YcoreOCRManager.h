//
//  YcoreOCRManager.h
//  YcoreHzKit
//
//  Created by glw on 2021/3/30.
//  Copyright © 2021 Denny. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSUInteger, YcoreOCRType) {
    YcoreOCRType_Null,
    YcoreOCRType_Text,///文字识别
    YcoreOCRType_IdCard,///身份证识别
    YcoreOCRType_QRCode///二维码识别
};

/**
 文字识别结果回调
 @param result  是否识别成功。如果识别中有keywords中的关键字，表示成功。
 @param keywords 识别到的关键字。
 @param error   识别错误。
 */
typedef void(^YcoreOCRBlock)(BOOL result, NSArray<NSString *> * _Nullable keywords, NSError * _Nullable error);

/**
 身份证识别结果回调
 @param result  是否识别成功。如果识别中有keywords中的关键字，表示成功。
 @param cardName 身份证姓名。
 @param cardNum 身份证号码
 @param error   识别错误。
 @return    是否继续识别
 */
typedef BOOL(^YcoreIdCardRecognizeBlock)(BOOL result, NSString * _Nullable cardName, NSString * _Nullable cardNum, NSError * _Nullable error);

@interface YcoreOCRManager : NSObject

@property (nonatomic,assign) YcoreOCRType type;
@property (nonatomic,copy) YcoreOCRBlock qrcodeBlock;
@property (nonatomic,copy) YcoreOCRBlock textRecognizeBlock;
@property (nonatomic,copy) YcoreIdCardRecognizeBlock idCardRecognizeBlock;

- (void)recognizeWithImage:(UIImage *)image;

- (void)cancel;

- (BOOL)isRecognize;

@end

NS_ASSUME_NONNULL_END
