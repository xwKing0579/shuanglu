//
//  UIImage+YcoreAdd.h
//  YcoreRecordSDK
//
//  Created by glw on 2020/12/28.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface UIImage (YcoreAdd)

/**
 * 由view创建图片
 * @param view 目标视图
 * @return 图片
 */
+ (UIImage *)yc_imageWithView:(UIView *)view;

/**
 * 由color创建图片
 * @param color 想要生产图片的颜色
 */
+ (UIImage *)yc_imageWithColor:(UIColor *)color;

/**
 * 将CVPixelBufferRef转换为UIImage
 * @param pixelBuffer 数据
 * @return 返回UIImage
 */
+ (UIImage*)imageFromPixelBuffer:(CVPixelBufferRef)pixelBuffer;

/**
 * 由base64类型的字符串创建图片
 * @param base64String base64格式字符串
 */
+ (UIImage *)yc_imageWithBase64String:(NSString *)base64String;

/**
 image转换为base64字符串
 */
- (NSString *)yc_base64String;

/**
 压缩图片
 @param maxLength 压缩后的图片最大大小
 @return 返回压缩结果
 */
- (NSData *)yc_compressToByte:(NSUInteger)maxLength;

@end

NS_ASSUME_NONNULL_END
