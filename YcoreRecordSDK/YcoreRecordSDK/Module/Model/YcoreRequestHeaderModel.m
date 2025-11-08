//
//  YcoreRequestHeaderModel.m
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/20.
//

#import "YcoreRequestHeaderModel.h"
#import "YcoreConfiguration+URL.h"
#import "YcoreDeviceUtil.h"
#import "YcoreUserManager.h"
#import "YcoreDateUtil.h"

@implementation YcoreRequestHeaderModel

- (instancetype)init {
    self = [super init];
    if (self) {
        _appIp = [YcoreDeviceUtil getAppIpAddress];
        _loginToken = [YcoreUserManager sharedInstance].token;
        _co = [YcoreUserManager sharedInstance].co;

        if ([YcoreConfiguration sharedInstance].externalType == YcoreUseSDKExternalType_App) {
            _appVersion = [YcoreDeviceUtil getAppVersion];
            _deviceId = [YcoreDeviceUtil getDeviceId];
        }
        else {
            _appVersion = [YcoreConfiguration sharedInstance].appVerion;
            _deviceId = [YcoreConfiguration sharedInstance].deviceId;
        }

        NSString *machineCode = [YcoreDeviceUtil getMachineCode];
        NSString *machineVersion = [YcoreDeviceUtil getSystemVersion];
        machineVersion = [machineVersion stringByReplacingOccurrencesOfString:@"iOS" withString:@""];
        _deviceInfo = [NSString stringWithFormat:@"%@ %@", machineCode, machineVersion];
        _requestTime = [[YcoreDateUtil sharedInstance] stringFromDate:[NSDate date] formatter:YcoreDateFormatterTypeValue7];
    }
    return self;
}

- (void)setServiceUrl:(NSString *)serviceUrl {
    _serviceUrl = serviceUrl;
    _url = nil;
    _serviceId = nil;
    if (Ycore_ValidString(serviceUrl)) {
        _url = [serviceUrl stringByReplacingOccurrencesOfString:[[YcoreConfiguration sharedInstance] baseUrl] withString:@""];
        _serviceId = [serviceUrl componentsSeparatedByString:@"/"].lastObject;
    }
}



@end
