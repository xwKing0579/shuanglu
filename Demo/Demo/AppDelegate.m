//
//  AppDelegate.m
//  Demo
//
//  Created by glw on 2021/3/25.
//

#import "AppDelegate.h"

#import <WXApi.h>
#import <BuglyPro/Bugly.h>

#import <YcoreRecordSDK/YcoreNotificationConfig.h>
#import <YcoreRecordSDK/YcoreConfiguration.h>
#import <YcoreRecordSDK/WXApiManager.h>
#import <YcoreRecordSDK/YcoreShareManager.h>

///view
#import <YcoreRecordSDK/YcoreMessageAlert.h>

///VC
#import <YcoreRecordSDK/YcoreTabBarController.h>
#import <YcoreRecordSDK/YcoreBaseViewController.h>
#import <YcoreRecordSDK/YcoreLoginViewController.h>
#import <YcoreRecordSDK/YcoreBaseTabBarController.h>
#import <YcoreRecordSDK/YcoreBaseNavigationController.h>

///Manager
#import <YcoreRecordSDK/YcoreUserManager.h>
#import <YcoreRecordSDK/YCOHttpManager.h>
#import <YcoreRecordSDK/YcoreOpenUrlManager.h>

@interface AppDelegate ()

@end

@implementation AppDelegate


- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
    // Override point for customization after application launch.
    
    [self addNotification];
    [self setupConfig];
    [self setupWindow];
    [self setupRootVC];
    [self registerBugly];
    [self checkAppVersion];
    
    return YES;
}

-(BOOL)application:(UIApplication *)app openURL:(NSURL *)url options:(NSDictionary<UIApplicationOpenURLOptionsKey,id> *)options
{
    return [[YcoreOpenUrlManager sharedInstance] handleOpenURL:url];
}

- (BOOL)application:(UIApplication *)application continueUserActivity:(NSUserActivity *)userActivity restorationHandler:(void (^)(NSArray<id<UIUserActivityRestoring>> * _Nullable))restorationHandler {
    return [[YcoreShareManager sharedInstance] handleOpenUniversalLink:userActivity];
}

- (void)setupWindow {
    self.window = [[UIWindow alloc] initWithFrame:[UIScreen mainScreen].bounds];
    [self.window setBackgroundColor:[UIColor whiteColor]];
    [self.window makeKeyAndVisible];
    if (@available(iOS 13.0, *)) {
        self.window.overrideUserInterfaceStyle = UIUserInterfaceStyleLight;
    }
    if (@available(iOS 11.0, *)){
        [[UIScrollView appearance] setContentInsetAdjustmentBehavior:UIScrollViewContentInsetAdjustmentNever];
    }
}

- (void)setupRootVC {
    
    BOOL isLogin = [YcoreUserManager sharedInstance].isLogin;
    if (!isLogin) {
        YcoreLoginViewController *loginVC = [[YcoreLoginViewController alloc] init];
        YcoreBaseNavigationController *naviVC = [[YcoreBaseNavigationController alloc] initWithRootViewController:loginVC];
        self.window.rootViewController = naviVC;
    }
    else {
        YcoreTabBarController *tabBarVC = [[YcoreTabBarController alloc] init];
        self.window.rootViewController = tabBarVC;
    }
}

- (void)needRelogin {
    dispatch_async(dispatch_get_main_queue(), ^{
        [[YcoreUserManager sharedInstance] deleteLoginInfo];
        [self setupRootVC];
    });
}

- (void)addNotification {
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(setupRootVC) name:YcoreLoginStateDidChangeNotification object:nil];
    ///需要重新登录
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(needRelogin) name:YcoreNeedReLoginNotification object:nil];
}

- (void)setupConfig {
//    [YcoreConfiguration sharedInstance].isDebug = DEBUG;
    [YcoreConfiguration sharedInstance].enType = YcoreRecordEvironmentType_Prd;
    [YcoreConfiguration sharedInstance].versionType = YcoreRecordSDKVersionType_Integrity;
    [YcoreConfiguration sharedInstance].externalType = YcoreUseSDKExternalType_App;
    [self configWithEnvironment];
}

- (void)configWithEnvironment {
    YcoreRecordEvironmentType type = [YcoreConfiguration sharedInstance].enType;
    switch (type ) {
        case YcoreRecordEvironmentType_Prd:
            {
                /**  生产环境：com.dybanck.collect**/
                [YcoreConfiguration sharedInstance].wxAppId = @"wx3b8c9e6b46d4c8e8";
                [YcoreConfiguration sharedInstance].wxAppSecret = @"f217675e9a6d16798831438e6f2abe4d";
                [YcoreConfiguration sharedInstance].wxMiniProgramId = @"gh_27fee669b1f7";
                [YcoreConfiguration sharedInstance].wxUniversalLink = @"https://data.yuancore.com/";
                [YcoreUserManager sharedInstance].baseUrl = @"http://192.66.193.65:6074/vcs";//生产

            }
            break;
            
        case YcoreRecordEvironmentType_Uat:
            {
                /**  uat环境：com.dybanck.collect.uat**/
                [YcoreConfiguration sharedInstance].wxAppId = @"wx3b8c9e6b46d4c8e8";
                [YcoreConfiguration sharedInstance].wxAppSecret = @"f217675e9a6d16798831438e6f2abe4d";
                [YcoreConfiguration sharedInstance].wxMiniProgramId = @"gh_27fee669b1f7";
                [YcoreConfiguration sharedInstance].wxUniversalLink = @"https://data.yuancore.com/";
                [YcoreUserManager sharedInstance].baseUrl = @"http://198.77.205.234:16074/vcs";//内网测试

            }
            break;
            
            
        case YcoreRecordEvironmentType_Ycore:
            {
                /**  debug：com.goeasy.kit**/
                [YcoreConfiguration sharedInstance].wxAppId = @"wx3b8c9e6b46d4c8e8";
                [YcoreConfiguration sharedInstance].wxAppSecret = @"f217675e9a6d16798831438e6f2abe4d";
                [YcoreConfiguration sharedInstance].wxMiniProgramId = @"gh_27fee669b1f7";
                [YcoreConfiguration sharedInstance].wxUniversalLink = @"https://data.yuancore.com/";
                [YcoreUserManager sharedInstance].baseUrl = @"https://dongying.f.go-easy.net:20443/vcs";//测试

            }
            break;
            
        default:
            break;
    }
}

- (void)registerBugly {
    BuglyConfig* config = [[BuglyConfig alloc] initWithAppId:@"7e937f1bc4" appKey:@"800a10a9-4806-4388-9537-684a842cb8d4"];
    // 启用模块，根据需要自定义设置
    config.userIdentifier = @"东营双录";
    [Bugly start:RM_MODULE_ALL config:config];
}

- (void)checkAppVersion {
    [[NSUserDefaults standardUserDefaults] removeObjectForKey:YcoreInsuranceNoKey];
    [[YCOHttpManager sharedInstance] checkAppVersionWithSuccess:^(BOOL isNeedUpdate, NSString * _Nonnull updateContentText, NSString * _Nonnull updateUrl) {
        if (isNeedUpdate) [[YCOHttpManager sharedInstance] updateAppVersion];
    } failure:^(YCOBaseError * _Nonnull error) {
        
    }];
}

@end
