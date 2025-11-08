//
//  YcoreStringUtil.h
//  YcoreRecordSDK
//
//  Created by glw on 2020/12/22.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface YcoreStringUtil : NSObject

+(NSString *)uuidStr;

/**
 html字符串转换为富文本
 @param htmlString  html字符串
 @return 转换结果
 */
+(NSAttributedString *)attributeStringFromHtmlString:(NSString *)htmlString;

/**
 html字符串转换为字符串
 @param htmlString  html字符串
 @return 转换结果
 */
+(NSString *)stringFromHtmlString:(NSString *)htmlString;

/**
 将时间间隔转换为xx小时xx分钟xx秒的字符串。暂时只支持秒、分、小时。
 @param timeInterval    时间间隔
 @return 转换结果
 */
+ (NSString *)stringFromTimeInterval:(NSTimeInterval)timeInterval;

/**
 解析超链中的地址
 @param url 超链内容
 @return 超链的地址
 */
+ (NSString *)stringWithLinkUrl:(NSURL *)url;

/**
 去除字符串中的特殊字符和标点符号
 @param targetString 待处理的字符串
 @return 去除特殊字符和标点符号的字符串
 */
+ (NSString *)deleteCharacters:(NSString *)targetString;

@end

NS_ASSUME_NONNULL_END
