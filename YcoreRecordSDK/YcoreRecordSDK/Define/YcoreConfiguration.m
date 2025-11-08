//
//  YcoreConfiguration.m
//  YcoreRecordSDK
//
//  Created by glw on 2020/12/22.
//

#import "YcoreConfiguration.h"

@implementation YcoreConfiguration

/// 单例对象
+ (instancetype)sharedInstance {
    static YcoreConfiguration *_sharedSingleton = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        //不能再使用alloc方法
        //因为已经重写了allocWithZone方法，所以这里要调用父类的分配空间的方法
        _sharedSingleton = [[super allocWithZone:NULL] init];
        _sharedSingleton.versionType = YcoreRecordSDKVersionType_Lite;
        _sharedSingleton.enType = YcoreRecordEvironmentType_Ycore;
        _sharedSingleton.externalType = YcoreUseSDKExternalType_App;
        _sharedSingleton.previewFlag = YES;
    });
    return _sharedSingleton;
}

// 防止外部调用alloc 或者 new
+ (instancetype)allocWithZone:(struct _NSZone *)zone {
    return [YcoreConfiguration sharedInstance];
}

// 防止外部调用copy
- (id)copyWithZone:(nullable NSZone *)zone {
    return [YcoreConfiguration sharedInstance];
}

// 防止外部调用mutableCopy
- (id)mutableCopyWithZone:(nullable NSZone *)zone {
    return [YcoreConfiguration sharedInstance];
}

-(NSString *)baseDBName {
    switch (self.enType) {
        case YcoreRecordEvironmentType_Ycore:
            return @"ycore.db";
            break;
            
        default:
            return @"ycore.db";
            break;
    }
}

- (NSString *)signApiChannel {
    switch (self.enType) {
        case YcoreRecordEvironmentType_Prd:
            return @"40021236";
            break;
            
        default:
            return @"999999";
            break;
    }
}

- (NSString *)previewFlagStringValue {
    return self.previewFlag ? @"Y" : @"N";
}

@end
