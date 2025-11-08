//
//  YcoreResourcesBundleUtil.h
//  YcoreRecordSDK
//
//  Created by glw on 2020/12/22.
//

#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface YcoreResourcesBundleUtil : NSObject

+ (instancetype)sharedInstance;

/**
 根据图片名称获取图片资源
 @param imageName   图片名称
 @return 返回图片资源
 */
- (UIImage *)imageNamed:(NSString *)imageName;

/**
 获取资源文件的地址
 @param name    文件名
 @param ext 文件类型(png,gif)
 */
- (NSURL *)urlForResource:(NSString *)name withExtension:(NSString *)ext;

@end

NS_ASSUME_NONNULL_END
