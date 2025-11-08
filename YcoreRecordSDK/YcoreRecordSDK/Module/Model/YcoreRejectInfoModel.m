//
//  YcoreRejectInfoModel.m
//  YcoreRecordSDK
//
//  Created by glw on 2021/4/10.
//

#import "YcoreRejectInfoModel.h"

@implementation YcoreRejectInfoModel

+ (NSDictionary *)modelContainerPropertyGenericClass {
    
    return @{@"supp":[YcoreRejectInfoSuppModel class],
             @"auditDetails":[YcoreRejectInfoAuditDetailsModel class]
    };
}

@end

@implementation YcoreRejectInfoSuppModel
@end

@implementation YcoreRejectInfoAuditDetailsModel
+ (NSDictionary *)modelContainerPropertyGenericClass {
    
    return @{@"tipsBeans":[YcoreRejectAuditDetailTipBeanModel class]
    };
}
@end

@implementation YcoreRejectAuditDetailTipBeanModel

- (NSString *)totalAuditCause {
    NSMutableArray *result = [NSMutableArray array];
    if (self.select) {
        [result addObjectsFromArray:self.select];
    }
    if (self.text) {
        [result addObject:self.text];
    }
    if (result.count > 0) {
        for (NSString *str in result) {
            if (!Ycore_ValidString(str)) {
                [result removeObject:str];
            }
        }
        
        if (result.count == 1) {
            return result.firstObject;
        }
        return [result componentsJoinedByString:@"\n"];
    }
    return nil;
}

- (NSString *)totalAmendmentCause {
    NSMutableArray *result = [NSMutableArray array];
    if (self.suggestSelect) {
        [result addObject:self.suggestSelect];
    }
    if (self.suggestText) {
        [result addObject:self.suggestText];
    }
    if (result.count > 0) {
        for (NSString *str in result) {
            if (!Ycore_ValidString(str)) {
                [result removeObject:str];
            }
        }
        
        if (result.count == 1) {
            return result.firstObject;
        }
        return [result componentsJoinedByString:@"\n"];
    }
    return nil;
}

@end
