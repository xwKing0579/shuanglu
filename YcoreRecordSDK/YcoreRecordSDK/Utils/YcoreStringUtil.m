//
//  YcoreStringUtil.m
//  YcoreRecordSDK
//
//  Created by glw on 2020/12/22.
//

#import "YcoreStringUtil.h"
#import <UIKit/UIKit.h>

@implementation YcoreStringUtil

+(NSString *)uuidStr {
    NSString *uuidFullStr = [NSUUID UUID].UUIDString;
    return [[uuidFullStr stringByReplacingOccurrencesOfString:@"-" withString:@""] lowercaseString];
}

+ (NSAttributedString *)attributeStringFromHtmlString:(NSString *)htmlString {
    if (htmlString) {
        NSMutableAttributedString *attStr = [[NSMutableAttributedString alloc] initWithData:[htmlString dataUsingEncoding:NSUnicodeStringEncoding] options:@{
            NSDocumentTypeDocumentAttribute : NSHTMLTextDocumentType
        } documentAttributes:nil error:nil];
        return attStr;
    }
    return nil;
}

+ (NSString *)stringFromHtmlString:(NSString *)htmlString {
    NSAttributedString * attributeString = [self attributeStringFromHtmlString:htmlString];
    if (attributeString) {
        return attributeString.string;
    }
    return nil;
}

+ (NSString *)stringFromTimeInterval:(NSTimeInterval)timeInterval {
    NSArray *units = @[@"秒", @"分钟", @"小时"];
    NSInteger count = 0;
    NSMutableString *string = [NSMutableString string];
    
    void(^updateBlock)(NSInteger value, NSInteger index) = ^(NSInteger value, NSInteger index){
        NSString *str = [NSString stringWithFormat:@"%ld%@", value, units[index]];
        [string insertString:str atIndex:0];
    };
    
    for (NSInteger i = 0; i < units.count; i++) {
        NSInteger value = 0;
        if (timeInterval >= 60) {
            value = (NSInteger)timeInterval % 60;
            timeInterval = timeInterval/60;
            if (value > 0) updateBlock(value, count);
            count++;
        }
        else {
            value = timeInterval;
            if (value > 0) updateBlock(value, count);
            break;
        }
    }
    return [string copy];
}

+ (NSString *)stringWithLinkUrl:(NSURL *)url {
    NSString *urlStr = nil;
    if ([url isKindOfClass:[NSURL class]]) {
        urlStr = url.absoluteString;
        if ([urlStr containsString:@"applewebdata://"]) {
            urlStr = [urlStr stringByReplacingOccurrencesOfString:@"applewebdata://" withString:@""];
            NSRange sepRange = [urlStr rangeOfString:@"/"];
            if (sepRange.location + sepRange.length <= urlStr.length) {
                urlStr = [urlStr substringFromIndex:sepRange.location + sepRange.length];
                urlStr = [urlStr stringByRemovingPercentEncoding];
            }
        }
    }
    
    return urlStr;
}

+ (NSString *)deleteCharacters:(NSString *)targetString {
    
    if (![targetString isKindOfClass:[NSString class]] || targetString.length == 0) {
        return @"";
    }
    
    NSError *error = nil;
    NSString *pattern = @"[^a-zA-Z0-9\u4e00-\u9fa5]";//正则取反
    NSRegularExpression *regularExpress = [NSRegularExpression regularExpressionWithPattern:pattern options:NSRegularExpressionCaseInsensitive error:&error];//这个正则可以去掉所有特殊字符和标点
    NSString *string = [regularExpress stringByReplacingMatchesInString:targetString options:0 range:NSMakeRange(0, [targetString length]) withTemplate:@""];
    
    return string;
}

@end
