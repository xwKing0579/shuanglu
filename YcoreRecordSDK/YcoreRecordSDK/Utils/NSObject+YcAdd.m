//
//  NSObject+YcAdd.m
//  YcoreVideoCapture
//
//  Created by glw on 2020/11/4.
//  Copyright © 2020 兰维杰. All rights reserved.
//

#import "NSObject+YcAdd.h"

@implementation NSObject (YcAdd)

+(NSError *)errorWithCode:(NSInteger)code {
    return [self errorWithCode:code localizedDescription:nil];
}

+(NSError *)errorWithLocalizedDescription:(NSString *)localizedDescription {
    return [self errorWithCode:100 localizedDescription:localizedDescription];
}

+(NSError *)errorWithCode:(NSInteger)code localizedDescription:(NSString *)localizedDescription {
    NSDictionary *userInfo = nil;
    if (localizedDescription) {
        userInfo = @{NSLocalizedDescriptionKey : localizedDescription};
    }
    
    return [self errorWithCode:code userInfo:userInfo];
}

+(NSError *)errorWithCode:(NSInteger)code userInfo:(NSDictionary *)userInfo {
    return [NSError errorWithDomain:NSStringFromClass([self class]) code:code userInfo:userInfo];
}

@end
