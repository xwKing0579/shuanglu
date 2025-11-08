//
//  YcoreTransactionParamModel.m
//  YcoreRecordSDK
//
//  Created by glw on 2022/11/15.
//

#import "YcoreTransactionParamModel.h"

#import "YcoreDateUtil.h"

@implementation YcoreTransactionParamModel

- (NSString *)stringValue {
    NSString *val = nil;
    if ([self isText] && [self.value isKindOfClass:[NSString class]]) {
        val = (NSString *)self.value;
    }
    else if ([self isEnum] && [self.value isKindOfClass:[NSArray class]]) {
        NSArray *arr = (NSArray *)self.value;
        val = arr.firstObject;
    }
    else if ([self isDate]) {
        val = [[YcoreDateUtil sharedInstance] stringFromTimeStamp:[self.value doubleValue] formatter:YcoreDateFormatterTypeValue3];
    }
    return val;
}

- (BOOL)isText {
    return [self.type isEqualToString:@"text"];
}

- (BOOL)isEnum {
    return [self.type isEqualToString:@"enums"];
}

- (BOOL)isDate {
    return [self.type isEqualToString:@"date"];
}

@end
