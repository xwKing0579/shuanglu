//
//  NSArray+YcoreAdd.m
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/7.
//

#import "NSArray+YcoreAdd.h"

@implementation NSArray (YcoreAdd)

- (void)yc_distributeViewsAlongAxis:(MASAxisType)axisType withFixedSpacing:(CGFloat)fixedSpacing leadSpacing:(CGFloat)leadSpacing tailSpacing:(CGFloat)tailSpacing {
    if (self.count) {
        if (self.count > 1) {
            UIView *prev = nil;
            for (NSInteger i = 0; i < self.count; i++) {
                UIView *view = self[i];
                [view mas_makeConstraints:^(MASConstraintMaker *make) {
                    /** 水平方向 */
                    if (axisType == MASAxisTypeHorizontal) {
                        if (prev) {
                            make.left.equalTo(prev.mas_right).offset(fixedSpacing);
                            ///最后一个
                            if (i == self.count - 1) {
                                make.right.mas_equalTo(-tailSpacing);
                            }
                        }
                        ///第一个
                        else {
                            make.left.mas_equalTo(leadSpacing);
                        }
                    }
                    /** 垂直方向 */
                    else {
                        if (prev) {
                            make.top.equalTo(prev.mas_bottom).offset(fixedSpacing);
                            ///最后一个
                            if (i == self.count - 1) {
                                make.bottom.mas_equalTo(-tailSpacing);
                            }
                        }
                        ///第一个
                        else {
                            make.top.mas_equalTo(leadSpacing);
                        }
                    }
                    
                }];
                
                prev = view;
            }
        }
        else {
            [self mas_makeConstraints:^(MASConstraintMaker *make) {
                if (axisType == MASAxisTypeHorizontal) {
                    make.left.mas_equalTo(leadSpacing);
                    make.right.mas_equalTo(-tailSpacing);
                }
                else {
                    make.top.mas_equalTo(leadSpacing);
                    make.bottom.mas_equalTo(-tailSpacing);
                }
            }];
        }
    }
}

+(NSArray *)yc_arrayWithJsonString:(NSString *)jsonString
{
    if ([jsonString isKindOfClass:[NSString class]]) {
        NSData *data = [jsonString dataUsingEncoding:NSUTF8StringEncoding];
        NSError *error;
        NSArray *arr = [NSJSONSerialization JSONObjectWithData:data options:NSJSONReadingAllowFragments error:&error];
        if (error) {
            NSLog(@"json解析失败：%@", error);
        }
        else
        {
            return arr;
        }
    }
    return nil;
}
- (NSString *)yc_jsonString
{
    NSError *error;
    NSData *data = [NSJSONSerialization dataWithJSONObject:self options:NSJSONWritingPrettyPrinted error:&error];
    NSString *jsonString = nil;
    if (error) {
        NSLog(@"数组转换为jsonString失败：%@", error);
    }
    else
    {
        jsonString = [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding];
    }
    return jsonString;
}

@end
