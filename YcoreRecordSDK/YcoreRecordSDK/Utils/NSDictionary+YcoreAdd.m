//
//  NSDictionary+YcoreAdd.m
//  YcViewLib
//
//  Created by glw on 2020/12/7.
//  Copyright © 2020 苟欣. All rights reserved.
//

#import "NSDictionary+YcoreAdd.h"

@implementation NSDictionary (YcoreAdd)

+(NSDictionary *)yc_dictionaryWithJsonString:(NSString *)jsonString
{
    if ([jsonString isKindOfClass:[NSString class]]) {
        NSData *data = [jsonString dataUsingEncoding:NSUTF8StringEncoding];
        NSError *error;
        NSDictionary *dic = [NSJSONSerialization JSONObjectWithData:data options:NSJSONReadingAllowFragments error:&error];
        if (error) {
            NSLog(@"json解析失败：%@", error);
        }
        else
        {
            return dic;
        }
    }
    return nil;
}
- (NSString *)yc_jsonString
{
    NSError *error;
    NSData *data = [NSJSONSerialization dataWithJSONObject:self options:NSJSONWritingSortedKeys error:&error];
    NSString *jsonString = nil;
    if (error) {
        NSLog(@"字典转换为jsonString失败：%@", error);
    }
    else
    {
        jsonString = [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding];
    }
    return jsonString;
}

@end
