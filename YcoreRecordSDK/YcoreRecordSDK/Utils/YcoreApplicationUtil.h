//
//  YcoreApplicationUtil.h
//  YcoreRecordSDK
//
//  Created by glw on 2022/4/24.
//

#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface YcoreApplicationUtil : NSObject

/** 获取当前应用正在使用的window */
+ (UIWindow *)getCurrentWindow;

+ (UIViewController *)getRootVC;

+ (UIViewController *)getCurrentVC;

@end

NS_ASSUME_NONNULL_END
