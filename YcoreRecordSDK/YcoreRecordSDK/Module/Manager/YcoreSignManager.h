//
//  YcoreSignManager.h
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/15.
//

#import <Foundation/Foundation.h>
#import "YCOBaseError.h"
#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

typedef void(^YcoreSignAction)(void);

@interface YcoreSignManager : NSObject

/** 确认回调 */
@property (nonatomic,copy, readonly) YcoreSignAction confirmAction;
/** 清屏回调 */
@property (nonatomic,copy, readonly) YcoreSignAction clearAction;
/** 取消回调 */
@property (nonatomic,copy, readonly) YcoreSignAction cancelAction;

@property (nonatomic,copy) void(^getSignImageBlock)(UIImage *signImage, NSString *encryptString);

/**
 获取签名画板方法
 @param name    签名人姓名
 @param number  证件号码
 @param transactionId  保单号
 @param keyword 关键字。
 @return 如果创建成功，返回nil；如果失败返回错误error。
 */
- (YCOBaseError *)createSignViewName:(NSString *)name
                              IDnumber:(NSString *)number
                         transactionId:(NSString *)transactionId
                               keyword:(NSString *)keyword;

/** 获取签名画板 */
- (UIViewController *)getSignViewController;

@end

NS_ASSUME_NONNULL_END
