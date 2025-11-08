//
//  YcoreDeviceUtil.h
//  TestModule
//
//  Created by glw on 2020/12/18.
//

#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>

NS_ASSUME_NONNULL_BEGIN

@interface YcoreDeviceUtil : NSObject

+ (BOOL)isPhone;
+ (BOOL)isPad;

/** 是否插入耳机 */
+ (BOOL)isHeadPhone;

/**
 适配宽度大小
 @param width   待适配的宽度
 @return 返回适配后的宽度
 */
+ (CGFloat)fitWidth:(CGFloat)width;
/**
 适配高度大小
 @param height   待适配的宽度
 @return 返回适配后的宽度
 */
+ (CGFloat)fitHeight:(CGFloat)height;

/** 获取设备id */
+ (NSString *)getDeviceId;
/** 获取手机型号：比如iphone7plus */
+ (NSString *)getDeviceModel;
/** 获取设备的机型代码。例如：iPhone9,1 */
+ (NSString *)getMachineCode;
/** 获取系统版本号：比如iOS11.2 */
+ (NSString *)getSystemVersion;
/** 获取app的版本号 */
+ (NSString *)getAppVersion;
/** 获取App名字 */
+ (NSString *)getAppName;
/** 获取app ip */
+ (NSString *)getAppIpAddress;
/** 获取设备当前可用存储空间(单位是M) */
+ (float)getDeviceAvalibleDiskSize;
/** 获取设备当前存储空间(单位是M) */
+ (float)getDeviceTotalDiskSize;
/** 清除web页缓存 */
+ (void)clearWebViewCache;

/**
 获取当前设备的电量
 @return 返回一个0-1的数值表示当前电量。
 */
+ (float)getCurrentBatteryLevel;

+ (instancetype)sharedInstance;

/**
 读取系统音量
 @return 返回系统音量。取值范围：0~1
 */
- (CGFloat)getSystemVolume;

/**
 调整系统音量
 @param volume 取值范围：0~1
 */
- (void)setSystemVolume:(CGFloat)volume;

@end

NS_ASSUME_NONNULL_END
