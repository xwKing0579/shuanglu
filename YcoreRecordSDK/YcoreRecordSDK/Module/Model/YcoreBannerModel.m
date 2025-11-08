//
//  YcoreBannerModel.m
//  YcoreRecordSDK
//
//  Created by glw on 2021/6/18.
//

#import "YcoreBannerModel.h"

@implementation YcoreBannerModel

+(NSDictionary<NSString *,id> *)modelCustomPropertyMapper
{
    return @{@"Id":@[@"id"],
             @"desc":@[@"description"]
    };
}


@end
