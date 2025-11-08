//
//  YcoreTransactionModel.m
//  YcoreVideoCapture
//
//  Created by 顾龙威 on 2020/4/8.
//  Copyright © 2020 兰维杰. All rights reserved.
//

#import "YcoreTransactionModel.h"

@implementation YcoreTransactionModel

+(NSDictionary<NSString *,id> *)modelCustomPropertyMapper
{
    return @{@"state":@[@"state", @"auditState"]};
}

@end
