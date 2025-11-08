//
//  YcoreLocationManager.m
//  Pods
//
//  Created by glw on 2020/9/8.
//

#import "YCOLocationManager.h"

#import "YcoreConfiguration.h"

@interface YCOLocationManager ()<CLLocationManagerDelegate>

@property (nonatomic, strong, readonly)CLLocationManager *locationManager;
@property (nonatomic, strong, readonly)CLLocation *location;
@property (nonatomic,assign) BOOL isLocationing;
@property (nonatomic, copy)LocationCallBackWithCoordinateBlock locationCallbackBlock;
@property (nonatomic, copy)LocationCallBackWithLocationBlock locationWithLocationCallBackBlock;
@property (nonatomic,copy) ReverseGeocodeLocationWithAddressBlock addressBlock;

@end

@implementation YCOLocationManager
@synthesize locationManager = _locationManager;
@synthesize location = _location;

/// 单例对象
static YCOLocationManager *_instance;

+ (instancetype)allocWithZone:(struct _NSZone *)zone {
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        _instance = [super allocWithZone:zone];
    });
    return _instance;
}
+ (instancetype)sharedInstance {
    return [[self alloc] init];
}
- (id)copyWithZone:(NSZone *)zone {
    return _instance;
}
- (id)mutableCopyWithZone:(NSZone *)zone {
    return _instance;
}


#pragma mark - 懒加载
-(CLLocationManager *)locationManager
{
    if (!_locationManager) {
        _locationManager = [[CLLocationManager alloc] init];
        ///设置定位精度
        _locationManager.desiredAccuracy = kCLLocationAccuracyBest;
        ///设置距离筛选
        _locationManager.distanceFilter = 100;
        _locationManager.delegate = self;
    }
    return _locationManager;
}

#pragma mark — Setter
- (void)setLocationCallbackBlock:(LocationCallBackWithCoordinateBlock) locationCallBack {
    _locationCallbackBlock = locationCallBack;
}

- (void)setLocationWithLocationCallBackBlock:(LocationCallBackWithLocationBlock) locationCallBack {
    _locationWithLocationCallBackBlock = locationCallBack;
}

-(void)setLocationWithAddressBlock:(ReverseGeocodeLocationWithAddressBlock)addressBlock{
    _addressBlock = addressBlock;
}

#pragma mark- CLLocationManagerDelegate
/**
 授权状态变更代理回调

 @param manager 位置管理器
 @param status 状态值
 */
- (void)locationManager:(CLLocationManager *)manager didChangeAuthorizationStatus:(CLAuthorizationStatus)status {
    
    if (!self.isLocationing) {
        return;
    }
    
    
    NSString *message = nil;
    switch (status) {
        case kCLAuthorizationStatusAuthorizedAlways:
            [self startUpdateLocation];
            message = @"一直使用地理位置";
            break;
        case kCLAuthorizationStatusAuthorizedWhenInUse:
            [self startUpdateLocation];
            message = @"使用期间使用地理位置";
            break;
        case kCLAuthorizationStatusDenied:
            [self startUpdateLocation];
            message = @"用户禁用地理位置访问服务";
            break;
        case kCLAuthorizationStatusRestricted:
            [self startUpdateLocation];
            message = @"系统定位服务功能被限制";
            break;
        case kCLAuthorizationStatusNotDetermined:
            message = @"用户未决定地理位置的使用";
            break;
        default:
            break;
    }
    
//    NSLog(@"地理位置授权状态变化：%@", message);
}

/*
 获取到了定位数据
 */
- (void)locationManager:(CLLocationManager *)manager didUpdateLocations:(NSArray<CLLocation *> *)locations {
    if (!self.isLocationing) {
        return;
    }
    self.isLocationing = NO;
    _location = [locations lastObject];
//    NSLog(@"经纬度可能会获取多次");
//    NSLog(@"纬度 = %f", _location.coordinate.latitude);
//    NSLog(@"经度  = %f", _location.coordinate.longitude);
    [self.locationManager stopUpdatingLocation];
    if (self.locationCallbackBlock) {
        self.locationCallbackBlock(YES, _location.coordinate, nil);
    }
    
    if (self.locationWithLocationCallBackBlock) {
        self.locationWithLocationCallBackBlock(YES, _location, nil);
    }
    
    if (self.addressBlock) {
        [self reverseGeocodeLocation:_location completion:self.addressBlock];
    }
}

/*
 *定位失败
 */
- (void)locationManager:(CLLocationManager *)manager didFailWithError:(NSError *)error {
//    NSLog(@"定位失败 error: %@", [error description]);
    if (!self.isLocationing) {
        return;
    }
    self.isLocationing = NO;
    if (self.locationCallbackBlock) {
        self.locationCallbackBlock(YES, kCLLocationCoordinate2DInvalid, error);
    }
    if (self.locationWithLocationCallBackBlock) {
        self.locationWithLocationCallBackBlock(YES, nil, error);
    }
    if (self.addressBlock){
        self.addressBlock(YES, nil, nil, error);
    }
}


#pragma mark — Public
- (void)startUpdateLocationWithCoordinateCompletion:(LocationCallBackWithCoordinateBlock) locationCallBack {
    
    self.isLocationing = YES;
    
    self.locationCallbackBlock = locationCallBack;
    
    [self requestLocationAuthorized];
  
}

- (void)startUpdateLocationWithLocationCompletion:(LocationCallBackWithLocationBlock) locationCallBack {
    
    self.isLocationing = YES;
    
    self.locationWithLocationCallBackBlock = locationCallBack;
    
    [self requestLocationAuthorized];
}

-(void)startUpdateLocationWithAddressCompletion:(ReverseGeocodeLocationWithAddressBlock)addressBlock
{
    if ([YcoreConfiguration sharedInstance].isDebug) {
        addressBlock(YES, [[CLLocation alloc] initWithLatitude:30.57899 longitude:104.07275],@"四川 成都", nil);
        return;
    }
    
    self.isLocationing = YES;
    
    self.addressBlock = addressBlock;
    
    [self requestLocationAuthorized];
}

- (void)startUpdateLocation {
    
    if ([self canUseLocation]) {
        [self.locationManager startUpdatingLocation];
    }else {
        self.isLocationing = NO;
        NSString *message = @"定位失败";
        switch ([CLLocationManager authorizationStatus]) {
            case kCLAuthorizationStatusAuthorizedAlways:
                message = @"一直使用地理位置";
                break;
            case kCLAuthorizationStatusAuthorizedWhenInUse:
                message = @"使用期间使用地理位置";
                break;
            case kCLAuthorizationStatusDenied:
                message = @"用户禁用地理位置访问服务";
                break;
            case kCLAuthorizationStatusRestricted:
                message = @"系统定位服务功能被限制";
                break;
            case kCLAuthorizationStatusNotDetermined:
                message = @"用户未决定地理位置的使用";
                break;
            default:
                break;
        }
        
        NSError *error = [NSError errorWithDomain:NSStringFromClass([self class]) code:0 userInfo:@{NSLocalizedDescriptionKey : message}];
        
        if (self.locationCallbackBlock) {
            self.locationCallbackBlock(NO, kCLLocationCoordinate2DInvalid, error);
        }
        
        if (self.locationWithLocationCallBackBlock) {
            self.locationWithLocationCallBackBlock(NO, nil, error);
        }
        if (self.addressBlock) {
            self.addressBlock(NO, nil, nil, error);
        }
    }
    
}

///反地理编码
-(void)reverseGeocodeLocation:(CLLocation *)location completion:(nonnull ReverseGeocodeLocationWithAddressBlock)completion
{
    ///保存device的当前语言
    NSMutableArray *userDefaultLanguages = [[NSUserDefaults standardUserDefaults] objectForKey:@"AppleLanguages"];
    ///强制转换成简体中文
    [[NSUserDefaults
          standardUserDefaults] setObject:[NSArray arrayWithObjects:@"zh-hans",
                                           nil] forKey:@"AppleLanguages"];
    
    CLGeocoder *geoCoder = [[CLGeocoder alloc] init];
    [geoCoder reverseGeocodeLocation:location completionHandler:^(NSArray<CLPlacemark *> * _Nullable placemarks, NSError * _Nullable error) {
        
        NSString *add = nil;
        if (error == nil) {
            if (placemarks.count > 0) {
                        CLPlacemark *placemark = placemarks.firstObject;
                        NSString *name = placemark.name;
                        NSString *thoroughfare = placemark.thoroughfare;
                        NSString *subThoroughfare = placemark.subThoroughfare;
                        NSString *locality = placemark.locality;///当前城市
                        NSString *subLocality = placemark.subLocality;
                        NSString *administrativeArea = placemark.administrativeArea;///省、自治区、直辖市
            //            NSString *country = placemark.country;///国家
                        NSLog(@"%@", placemark);
                        
                        NSMutableArray *address = [NSMutableArray array];
//                        ///具体的街道信息
//                        if (name) {
//                            [address insertObject:name atIndex:0];
//                        }
//                        else if (subThoroughfare)
//                        {
//                            [address insertObject:subThoroughfare atIndex:0];
//                        }
//                        else if (thoroughfare)
//                        {
//                            [address insertObject:thoroughfare atIndex:0];
//                        }
//
//                        ///区
//                        if (subLocality)
//                        {
//                            [address insertObject:subLocality atIndex:0];
//                        }
                        ///市
                        if (locality)
                        {
                            [address insertObject:locality atIndex:0];
                            
                            if (administrativeArea && ![administrativeArea containsString:locality])
                            {
                                [address insertObject:administrativeArea atIndex:0];
                            }
                        }
                        ///省
                        else if (administrativeArea)
                        {
                            [address insertObject:administrativeArea atIndex:0];
                        }
                        ///国家
            //            if (country)
            //            {
            //                [address insertObject:country atIndex:0];
            //            }
                        if (address.count == 0) {
                            error = [NSError errorWithDomain:@"YcoreLocationManager" code:100 userInfo:@{NSLocalizedDescriptionKey : @"定位反编码信息为空"}];
                        }else {
                            NSMutableString *addressStr = [NSMutableString stringWithString:[address componentsJoinedByString:@" "]];
                            NSArray *deleteStringList = @[@"省", @"市", @"自治区"];
                            for (NSString *str in deleteStringList) {
                                [addressStr replaceOccurrencesOfString:str withString:@"" options:NSCaseInsensitiveSearch range:NSMakeRange(0, addressStr.length)];
                            };
                            add = [addressStr copy];
                        }
                    }
            else
            {
                error = [NSError errorWithDomain:@"YcoreLocationManager" code:100 userInfo:@{NSLocalizedDescriptionKey : @"定位反编码信息为空"}];
            }
        }
        
        // 还原Device 的语言
            [[NSUserDefaults
              standardUserDefaults] setObject:userDefaultLanguages
             forKey:@"AppleLanguages"];
        
        if (completion) completion(YES, location, add, error);
    }];
}

#pragma mark — Private
- (void)requestLocationAuthorized {
    
    CLAuthorizationStatus status = [CLLocationManager authorizationStatus];
    if (status == kCLAuthorizationStatusDenied || status == kCLAuthorizationStatusRestricted || ![CLLocationManager locationServicesEnabled]) {
        NSLog(@"定位功能不可用");
        self.isLocationing = NO;
        if (self.locationCallbackBlock) {
            self.locationCallbackBlock(NO, kCLLocationCoordinate2DInvalid, nil);
        }
        if (self.locationWithLocationCallBackBlock) {
            self.locationWithLocationCallBackBlock(NO, nil, nil);
        }
        if (self.addressBlock){
            self.addressBlock(NO, nil, nil, nil);
        }
    }
    else if ([CLLocationManager locationServicesEnabled])
    {
        if (status == kCLAuthorizationStatusNotDetermined) {
            [self.locationManager requestWhenInUseAuthorization];
        }
        else {
            [self startUpdateLocation];
        }
    }
    
}

/**
 是否可以使用定位
 
 即授权未拿到或者未定义plist文件里的授权描述
 info.plist里需要定义的两个key-value信息如下：
 <key>NSLocationAlwaysUsageDescription</key>
 <string>我们将使用你的位置为你提供就近咨询和信息服务</string>
 <key>NSLocationWhenInUseUsageDescription</key>
 <string>我们将使用你的位置为你提供就近咨询和信息服务</string>
 @return YES表示可以使用，NO表示不可以使用，
 */
- (BOOL)canUseLocation {
    if (![CLLocationManager locationServicesEnabled]) {
        return NO;
    }
    if ([CLLocationManager authorizationStatus] != kCLAuthorizationStatusAuthorizedAlways &&
        [CLLocationManager authorizationStatus] != kCLAuthorizationStatusAuthorizedWhenInUse) {
        return NO;
    }
    return YES;
}

@end
