//
//  YcoreLocationModel.m
//  DualRecord
//
//  Created by glw on 2020/9/8.
//

#import "YCOLocationModel.h"

@implementation YCOLocationModel

-(NSDictionary *)modelToDictionary
{
    NSMutableDictionary *dic = [NSMutableDictionary dictionary];
    
    NSString *typeValue = nil;
    switch (self.type) {
        case YcoreRTCIdentityType_Policyholder:
            typeValue = @"policyHolder";
            break;
        case YcoreRTCIdentityType_Insured:
            typeValue = @"insuredPerson";
            break;
            
        default:
            typeValue = @"salesman";
            break;
    }
    
    if (typeValue) {
        [dic setObject:typeValue forKey:@"type"];
    }
    if (self.longitude) {
        [dic setObject:self.longitude forKey:@"longitude"];
    }
    if (self.latitude) {
        [dic setObject:self.latitude forKey:@"latitude"];
    }
    if (self.address) {
        [dic setObject:self.address forKey:@"location"];
    }
    
    return [dic copy];
}

@end
