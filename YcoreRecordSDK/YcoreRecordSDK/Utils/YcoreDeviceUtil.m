//
//  YcoreDeviceUtil.m
//  TestModule
//
//  Created by glw on 2020/12/18.
//

#import "YcoreDeviceUtil.h"
#import <sys/utsname.h>
#import <ifaddrs.h>
#import <arpa/inet.h>
#import <UIKit/UIKit.h>
#import <WebKit/WebKit.h>
#import <AVFoundation/AVFoundation.h>
#import <MediaPlayer/MediaPlayer.h>

#import "YcoreApplicationUtil.h"

@interface YcoreDeviceUtil ()

@property (nonatomic,assign) float batteryLevel;

@property (nonatomic,strong) UISlider *volumeSlider;

@end

@implementation YcoreDeviceUtil

+ (BOOL)isPhone {
    return [[self getDeviceModel] containsString:@"iPhone"];
}

+ (BOOL)isPad {
    return [[self getDeviceModel] containsString:@"iPad"];
}

+ (BOOL)isHeadPhone {
    AVAudioSessionRouteDescription *route = [[AVAudioSession sharedInstance] currentRoute];
    for (AVAudioSessionPortDescription *desc in [route outputs]) {
        if ([[desc portType] isEqualToString:AVAudioSessionPortHeadphones]) {
            return YES;
        }
    }
    return NO;
}

+ (CGFloat)fitWidth:(CGFloat)width {
    if ([self isPad]) {
        if (width >= 0) {
            width += 40;
        }
        else {
            width -= 40;
        }
    }
    return width;
}

+ (CGFloat)fitHeight:(CGFloat)height {
    if ([self isPad]) {
        if (height >= 0) {
            height += 15;
        }
        else {
            height -= 15;
        }
    }
    return height;
}

+ (NSString *)getDeviceId {
    return [UIDevice currentDevice].identifierForVendor.UUIDString;
}

///获取手机型号
+(NSString *)getDeviceModel {
    NSString *deviceStr = [self getDeviceType];
    return  [deviceStr stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet URLPathAllowedCharacterSet]];
}

+ (NSString *)getMachineCode {
    struct utsname systemInfo;
    uname(&systemInfo);
    return [NSString stringWithCString:systemInfo.machine encoding:NSUTF8StringEncoding];
}

///获取系统版本号
+(NSString *)getSystemVersion {
    NSString *systemVersion = [UIDevice currentDevice].systemVersion;
    return  [systemVersion stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet URLPathAllowedCharacterSet]];
}
///获取app版本
+(NSString *)getAppVersion {
    NSDictionary *infoDictionary = [[NSBundle mainBundle] infoDictionary];
    NSString *appVersion = infoDictionary[@"CFBundleShortVersionString"];
    return  [appVersion stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet URLPathAllowedCharacterSet]];
}

/** 获取App名字 */
+(NSString *)getAppName {
    NSDictionary *infoDictionary = [[NSBundle mainBundle] infoDictionary];
    NSString *appName = [infoDictionary objectForKey:@"CFBundleDisplayName"];
    if (!appName) {
        appName = [infoDictionary objectForKey:@"CFBundleName"];
    }
    return appName;
}

+ (NSString *)getAppIpAddress {
    NSString *address = @"error";
    struct ifaddrs *interfaces = NULL;
    struct ifaddrs *temp_addr = NULL;
    int success = 0;
    // retrieve the current interfaces - returns 0 on success
    success = getifaddrs(&interfaces);
    if (success == 0) {
        // Loop through linked list of interfaces
        temp_addr = interfaces;
        while(temp_addr != NULL) {
            if(temp_addr->ifa_addr->sa_family == AF_INET) {
                // Check if interface is en0 which is the wifi connection on the iPhone
                if([[NSString stringWithUTF8String:temp_addr->ifa_name] isEqualToString:@"en0"]) {
                    // Get NSString from C String
                    address = [NSString stringWithUTF8String:inet_ntoa(((struct sockaddr_in *)temp_addr->ifa_addr)->sin_addr)];
                }
            }
            temp_addr = temp_addr->ifa_next;
        }
    }
    // Free memory
    freeifaddrs(interfaces);
    return address;
}


+ (float)getDeviceAvalibleDiskSize {
    CGFloat size = 0;
    if (@available(iOS 11.0, *)) {
        NSURL *fileURL = [[NSURL alloc] initFileURLWithPath:NSTemporaryDirectory()];
        NSDictionary *results = [fileURL resourceValuesForKeys:@[NSURLVolumeAvailableCapacityForImportantUsageKey] error:nil];
        size = [results[NSURLVolumeAvailableCapacityForImportantUsageKey] floatValue] / 1000 / 1000;
    }
    else {
        NSString *documentPath = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES)[0];
        NSError *error;
        NSDictionary *dict = [[NSFileManager defaultManager] attributesOfFileSystemForPath:documentPath error:&error];
        NSNumber *freeSpace = [dict objectForKey:NSFileSystemFreeSize];
        size = [freeSpace unsignedLongLongValue] * 1.0 / 1024 / 1024;
    }
    
    return size;
}

+ (float)getDeviceTotalDiskSize {
    CGFloat size = 0;
    if (@available(iOS 11.0, *)) {
        NSURL *fileURL = [[NSURL alloc] initFileURLWithPath:NSTemporaryDirectory()];
        NSDictionary *results = [fileURL resourceValuesForKeys:@[NSURLVolumeTotalCapacityKey] error:nil];
        size = [results[NSURLVolumeTotalCapacityKey] floatValue] / 1000 / 1000;
    }
    else {
        NSString *documentPath = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES)[0];
        NSError *error;
        NSDictionary *dict = [[NSFileManager defaultManager] attributesOfFileSystemForPath:documentPath error:&error];
        NSNumber *freeSpace = [dict objectForKey:NSFileSystemSize];
        size = [freeSpace unsignedLongLongValue] * 1.0 / 1024 / 1024;
    }
    
    return size;
}

+ (void)clearWebViewCache {
    if (@available(iOS 9.0, *)) {
        NSSet *websiteDataTypes = [WKWebsiteDataStore allWebsiteDataTypes];
        NSDate *dateFrom = [NSDate dateWithTimeIntervalSince1970:0];
        [[WKWebsiteDataStore defaultDataStore] removeDataOfTypes:websiteDataTypes modifiedSince:dateFrom completionHandler:^{

        }];
    }
    NSString *libraryDir = NSSearchPathForDirectoriesInDomains(NSLibraryDirectory,NSUserDomainMask, YES)[0];
    NSString *bundleId  =  [[[NSBundle mainBundle] infoDictionary] objectForKey:@"CFBundleIdentifier"];
    NSString *webkitFolderInLib = [NSString stringWithFormat:@"%@/WebKit",libraryDir];
    NSString *webKitFolderInCaches = [NSString stringWithFormat:@"%@/Caches/%@/WebKit",libraryDir,bundleId];
    NSString *webKitFolderInCachesfs = [NSString stringWithFormat:@"%@/Caches/%@/fsCachedData",libraryDir,bundleId];
    NSError *error;
    /* iOS8.0 WebView Cache的存放路径 */
    [[NSFileManager defaultManager] removeItemAtPath:webKitFolderInCaches error:&error];
    [[NSFileManager defaultManager] removeItemAtPath:webkitFolderInLib error:nil];
    /* iOS7.0 WebView Cache的存放路径 */
    [[NSFileManager defaultManager] removeItemAtPath:webKitFolderInCachesfs error:&error];
}

+ (float)getCurrentBatteryLevel {
    [UIDevice currentDevice].batteryMonitoringEnabled = YES;
    return [[UIDevice currentDevice] batteryLevel];
}

- (CGFloat)getSystemVolume {
    return self.volumeSlider.value;
}

- (void)setSystemVolume:(CGFloat)volume {
    UIView *view = [YcoreApplicationUtil getCurrentVC].view;
    [view insertSubview:_volumeSlider.superview atIndex:0];
    [self.volumeSlider setValue:volume animated:NO];
    [self.volumeSlider.superview removeFromSuperview];
}


#pragma mark — Private
+(NSString *)getDeviceType {
    NSString *deviceString = [self getMachineCode];
    
    if ([deviceString isEqualToString:@"iPhone3,1"])    return @"iPhone4";
    if ([deviceString isEqualToString:@"iPhone3,2"])    return @"iPhone4";
    if ([deviceString isEqualToString:@"iPhone3,3"])    return @"iPhone4";
    if ([deviceString isEqualToString:@"iPhone4,1"])    return @"iPhone4S";
    if ([deviceString isEqualToString:@"iPhone5,1"])    return @"iPhone5";
    if ([deviceString isEqualToString:@"iPhone5,2"])    return @"iPhone5(GSM+CDMA)";
    if ([deviceString isEqualToString:@"iPhone5,3"])    return @"iPhone5c(GSM)";
    if ([deviceString isEqualToString:@"iPhone5,4"])    return @"iPhone5c(GSM+CDMA)";
    if ([deviceString isEqualToString:@"iPhone6,1"])    return @"iPhone5s(GSM)";
    if ([deviceString isEqualToString:@"iPhone6,2"])    return @"iPhone5s(GSM+CDMA)";
    if ([deviceString isEqualToString:@"iPhone7,1"])    return @"iPhone6Plus";
    if ([deviceString isEqualToString:@"iPhone7,2"])    return @"iPhone6";
    if ([deviceString isEqualToString:@"iPhone8,1"])    return @"iPhone6s";
    if ([deviceString isEqualToString:@"iPhone8,2"])    return @"iPhone6sPlus";
    if ([deviceString isEqualToString:@"iPhone8,4"])    return @"iPhoneSE";
    if ([deviceString isEqualToString:@"iPhone9,1"])    return @"iPhone7";
    if ([deviceString isEqualToString:@"iPhone9,2"])    return @"iPhone7Plus";
    if ([deviceString isEqualToString:@"iPhone9,3"])    return @"iPhone7";
    if ([deviceString isEqualToString:@"iPhone9,4"])    return @"iPhone7Plus";
    if ([deviceString isEqualToString:@"iPhone10,1"])   return @"iPhone_8";
    if ([deviceString isEqualToString:@"iPhone10,4"])   return @"iPhone_8";
    if ([deviceString isEqualToString:@"iPhone10,2"])   return @"iPhone_8_Plus";
    if ([deviceString isEqualToString:@"iPhone10,5"])   return @"iPhone_8_Plus";
    if ([deviceString isEqualToString:@"iPhone10,3"])   return @"iPhone_X";
    if ([deviceString isEqualToString:@"iPhone10,6"])   return @"iPhone_X";
    if ([deviceString isEqualToString:@"iPhone11,8"])   return @"iPhone_XR";
    if ([deviceString isEqualToString:@"iPhone11,2"])   return @"iPhone_XS";
    if ([deviceString isEqualToString:@"iPhone11,4"])   return @"iPhone_XS_Max";
    if ([deviceString isEqualToString:@"iPhone11,6"])   return @"iPhone XS Max";
    if ([deviceString isEqualToString:@"iPhone12,1"])   return @"iPhone_11";
    if ([deviceString isEqualToString:@"iPhone12,3"])   return @"iPhone_11_Pro";
    if ([deviceString isEqualToString:@"iPhone12,5"])   return @"iPhone_11_Pro_Max";
    if ([deviceString isEqualToString:@"iPhone13,1"])   return @"iPhone_12_mini";
    if ([deviceString isEqualToString:@"iPhone13,2"])   return @"iPhone_12";
    if ([deviceString isEqualToString:@"iPhone13,2"])   return @"iPhone_12_Pro";
    if ([deviceString isEqualToString:@"iPhone13,4"])   return @"iPhone_12_Pro_Max";
    if ([deviceString isEqualToString:@"iPhone14,2"])   return @"iPhone_13_Pro";
    if ([deviceString isEqualToString:@"iPhone14,3"])   return @"iPhone_13_Pro_Max";
    if ([deviceString isEqualToString:@"iPhone14,4"])   return @"iPhone_13_mini";
    if ([deviceString isEqualToString:@"iPhone14,5"])   return @"iPhone_13";
    if ([deviceString isEqualToString:@"iPhone14,6"])   return @"iPhone_SE(3rd)";
    if ([deviceString isEqualToString:@"iPhone14,7"])   return @"iPhone_14";
    if ([deviceString isEqualToString:@"iPhone14,8"])   return @"iPhone_14_Plus";
    if ([deviceString isEqualToString:@"iPhone15,2"])   return @"iPhone_14_Pro";
    if ([deviceString isEqualToString:@"iPhone15,3"])   return @"iPhone_14_Pro_Max";
    
    if ([deviceString isEqualToString:@"iPod1,1"])      return @"iPodTouch1G";
    if ([deviceString isEqualToString:@"iPod2,1"])      return @"iPodTouch2G";
    if ([deviceString isEqualToString:@"iPod3,1"])      return @"iPodTouch3G";
    if ([deviceString isEqualToString:@"iPod4,1"])      return @"iPodTouch4G";
    if ([deviceString isEqualToString:@"iPod5,1"])      return @"iPodTouch(5Gen)";
    
    if ([deviceString isEqualToString:@"iPad1,1"])      return @"iPad";
    if ([deviceString isEqualToString:@"iPad1,2"])      return @"iPad3G";
    if ([deviceString isEqualToString:@"iPad2,1"])      return @"iPad2(WiFi)";
    if ([deviceString isEqualToString:@"iPad2,2"])      return @"iPad2";
    if ([deviceString isEqualToString:@"iPad2,3"])      return @"iPad2(CDMA)";
    if ([deviceString isEqualToString:@"iPad2,4"])      return @"iPad2";
    if ([deviceString isEqualToString:@"iPad2,5"])      return @"iPadMini(WiFi)";
    if ([deviceString isEqualToString:@"iPad2,6"])      return @"iPadMini";
    if ([deviceString isEqualToString:@"iPad2,7"])      return @"iPadMini(GSM+CDMA)";
    if ([deviceString isEqualToString:@"iPad3,1"])      return @"iPad3(WiFi)";
    if ([deviceString isEqualToString:@"iPad3,2"])      return @"iPad3(GSM+CDMA)";
    if ([deviceString isEqualToString:@"iPad3,3"])      return @"iPad3";
    if ([deviceString isEqualToString:@"iPad3,4"])      return @"iPad4(WiFi)";
    if ([deviceString isEqualToString:@"iPad3,5"])      return @"iPad(4th)";
    if ([deviceString isEqualToString:@"iPad3,6"])      return @"iPad(4th)";
    if ([deviceString isEqualToString:@"iPad3,6"])      return @"iPad4(GSM+CDMA)";
    if ([deviceString isEqualToString:@"iPad4,1"])      return @"iPadAir(WiFi)";
    if ([deviceString isEqualToString:@"iPad4,2"])      return @"iPadAir(Cellular)";
    if ([deviceString isEqualToString:@"iPad4,4"])      return @"iPadMini2(WiFi)";
    if ([deviceString isEqualToString:@"iPad4,5"])      return @"iPadMini2(Cellular)";
    if ([deviceString isEqualToString:@"iPad4,6"])      return @"iPadMini2";
    if ([deviceString isEqualToString:@"iPad4,7"])      return @"iPadMini3";
    if ([deviceString isEqualToString:@"iPad4,8"])      return @"iPadMini3";
    if ([deviceString isEqualToString:@"iPad4,9"])      return @"iPadMini3";
    if ([deviceString isEqualToString:@"iPad5,1"])      return @"iPadMini4(WiFi)";
    if ([deviceString isEqualToString:@"iPad5,2"])      return @"iPadMini4(LTE)";
    if ([deviceString isEqualToString:@"iPad5,3"])      return @"iPadAir2";
    if ([deviceString isEqualToString:@"iPad5,4"])      return @"iPadAir2";
    if ([deviceString isEqualToString:@"iPad6,3"])      return @"iPadPro9.7";
    if ([deviceString isEqualToString:@"iPad6,4"])      return @"iPadPro9.7";
    if ([deviceString isEqualToString:@"iPad6,7"])      return @"iPadPro12.9";
    if ([deviceString isEqualToString:@"iPad6,8"])      return @"iPadPro12.9";
    if ([deviceString isEqualToString:@"iPad6,11"])      return @"iPad(5th)";
    if ([deviceString isEqualToString:@"iPad6,12"])      return @"iPad(5th)";
    if ([deviceString isEqualToString:@"iPad7,1"])      return @"iPadPro12.9(2nd)";
    if ([deviceString isEqualToString:@"iPad7,2"])      return @"iPadPro12.9(2nd)";
    if ([deviceString isEqualToString:@"iPad7,3"])      return @"iPadPro10.5";
    if ([deviceString isEqualToString:@"iPad7,4"])      return @"iPadPro10.5";
    if ([deviceString isEqualToString:@"iPad7,5"])      return @"iPad(6th)";
    if ([deviceString isEqualToString:@"iPad7,6"])      return @"iPad(6th)";
    if ([deviceString isEqualToString:@"iPad8,1"])      return @"iPadPro11";
    if ([deviceString isEqualToString:@"iPad8,2"])      return @"iPadPro11";
    if ([deviceString isEqualToString:@"iPad8,3"])      return @"iPadPro11";
    if ([deviceString isEqualToString:@"iPad8,4"])      return @"iPadPro11";
    if ([deviceString isEqualToString:@"iPad8,5"])      return @"iPadPro12.9(3rd)";
    if ([deviceString isEqualToString:@"iPad8,6"])      return @"iPadPro12.9(3rd)";
    if ([deviceString isEqualToString:@"iPad8,7"])      return @"iPadPro12.9(3rd)";
    if ([deviceString isEqualToString:@"iPad8,8"])      return @"iPadPro12.9(3rd)";
    if ([deviceString isEqualToString:@"iPad8,9"])      return @"iPadPro11(2nd)";
    if ([deviceString isEqualToString:@"iPad8,10"])      return @"iPadPro11(2nd)";
    if ([deviceString isEqualToString:@"iPad8,11"])      return @"iPadPro12.9(4th)";
    if ([deviceString isEqualToString:@"iPad8,12"])      return @"iPadPro12.9(4th)";
    if ([deviceString isEqualToString:@"iPad11,1"])      return @"iPadMini(5th)";
    if ([deviceString isEqualToString:@"iPad11,2"])      return @"iPadMini(5th)";
    if ([deviceString isEqualToString:@"iPad11,3"])      return @"iPadAir(3rd)";
    if ([deviceString isEqualToString:@"iPad11,4"])      return @"iPadAir(3rd)";
    if ([deviceString isEqualToString:@"iPad11,6"])      return @"iPad(8th)";
    if ([deviceString isEqualToString:@"iPad11,7"])      return @"iPad(8th)";
    if ([deviceString isEqualToString:@"iPad12,1"])      return @"iPad(9th)";
    if ([deviceString isEqualToString:@"iPad12,2"])      return @"iPad(9th)";
    if ([deviceString isEqualToString:@"iPad13,1"])      return @"iPadAir(4th)";
    if ([deviceString isEqualToString:@"iPad13,2"])      return @"iPadAir(4th)";
    if ([deviceString isEqualToString:@"iPad13,4"])      return @"iPadPro11(3rd)";
    if ([deviceString isEqualToString:@"iPad13,5"])      return @"iPadPro11(3rd)";
    if ([deviceString isEqualToString:@"iPad13,6"])      return @"iPadPro11(3rd)";
    if ([deviceString isEqualToString:@"iPad13,7"])      return @"iPadPro11(3rd)";
    if ([deviceString isEqualToString:@"iPad13,8"])      return @"iPadPro12.9(5th)";
    if ([deviceString isEqualToString:@"iPad13,9"])      return @"iPadPro12.9(5th)";
    if ([deviceString isEqualToString:@"iPad13,10"])      return @"iPadPro12.9(5th)";
    if ([deviceString isEqualToString:@"iPad13,11"])      return @"iPadPro12.9(5th)";
    if ([deviceString isEqualToString:@"iPad13,16"])      return @"iPadAir(5th)";
    if ([deviceString isEqualToString:@"iPad13,17"])      return @"iPadAir(5th)";
    if ([deviceString isEqualToString:@"iPad14,1"])      return @"iPadMini(6th)";
    if ([deviceString isEqualToString:@"iPad14,2"])      return @"iPadMini(6th)";
    
    if ([deviceString isEqualToString:@"AppleTV2,1"])      return @"AppleTV2";
    if ([deviceString isEqualToString:@"AppleTV3,1"])      return @"AppleTV3";
    if ([deviceString isEqualToString:@"AppleTV3,2"])      return @"AppleTV3";
    if ([deviceString isEqualToString:@"AppleTV5,3"])      return @"AppleTV4";
    
    if ([deviceString isEqualToString:@"i386"])         return @"Simulator";
    if ([deviceString isEqualToString:@"x86_64"])       return @"Simulator";
    
    return deviceString;
}

/// 单例对象
+ (instancetype)sharedInstance {
    static YcoreDeviceUtil *_sharedSingleton = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        //不能再使用alloc方法
        //因为已经重写了allocWithZone方法，所以这里要调用父类的分配空间的方法
        _sharedSingleton = [[super allocWithZone:NULL] init];
    });
    return _sharedSingleton;
}

// 防止外部调用alloc 或者 new
+ (instancetype)allocWithZone:(struct _NSZone *)zone {
    return [YcoreDeviceUtil sharedInstance];
}

// 防止外部调用copy
- (id)copyWithZone:(nullable NSZone *)zone {
    return [YcoreDeviceUtil sharedInstance];
}

// 防止外部调用mutableCopy
- (id)mutableCopyWithZone:(nullable NSZone *)zone {
    return [YcoreDeviceUtil sharedInstance];
}

- (UISlider *)volumeSlider {
    if (!_volumeSlider) {
        MPVolumeView *volumeView = [[MPVolumeView alloc] init];
        volumeView.frame = CGRectMake(-1500,-1500,100,20);
        for (UIView *subview in volumeView.subviews) {
            Class class = NSClassFromString(@"MPVolumeSlider");
            if([subview isKindOfClass:class]){
                _volumeSlider = (UISlider *)subview;
                break;
            }
        }
    }
    return _volumeSlider;
}

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

@end
