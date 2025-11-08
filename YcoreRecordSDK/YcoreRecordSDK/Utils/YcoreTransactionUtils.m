//
//  YcoreTransactionUtils.m
//  YcoreVideoCapture
//
//  Created by 苟欣 on 2018/12/2.
//  Copyright © 2018 苟欣. All rights reserved.
//

#import "YcoreTransactionUtils.h"
#import "YcoreRecordSDKDef.h"
@implementation YcoreTransactionUtils

+(NSDictionary *)getTransactionNumberInfoFromParamStr:(NSString *)paramStr {
    NSError *jsonErr = nil;
    NSArray *paramJsonArray = [NSJSONSerialization JSONObjectWithData:[paramStr dataUsingEncoding:NSUTF8StringEncoding] options:NSJSONReadingAllowFragments error:&jsonErr];
    NSDictionary *infoDic = nil;
    if(jsonErr == nil && paramJsonArray != nil){
        infoDic = [self getTransactionNumberInfoFromParamJsonArray:paramJsonArray];
    }
    return infoDic;
}

+(NSDictionary *)getTransactionNumberInfoFromParamJsonArray:(NSArray *)paramJsonArray {
    NSMutableDictionary *result = [[NSMutableDictionary alloc] init];
    for (NSDictionary *dic in paramJsonArray) {
        NSString *businessNoKey = dic[@"key"] == nil ? @"":dic[@"key"];
        if([businessNoKey isEqualToString:YcoreInsuranceNoKey] || [businessNoKey isEqualToString:YcoreInsuranceWeChatNoKey]){
            id valueObj = dic[@"value"];
            if(valueObj == nil || [valueObj isKindOfClass:[NSNull class]]){
                continue;
            }else if([valueObj isKindOfClass:[NSString class]]){
                [result setObject:(NSString *)valueObj forKey:businessNoKey];
                continue;
            }
            if([valueObj isKindOfClass:[NSArray class]]){//如果是数组
                NSArray *array = (NSArray *)valueObj;
                BOOL allStr = YES;
                for (id value in array) {
                    if(![value isKindOfClass:[NSString class]]){
                        allStr = NO;
                        break;
                    }
                }
                if(allStr == YES){
                    [result setObject:[array componentsJoinedByString:@","] forKey:businessNoKey];
                }else{
                    continue;
                }
            }
        }
    }
    return result;
}




@end
