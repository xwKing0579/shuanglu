//
//  YcoreOpenUrlManager.m
//  YcoreRecordSDK
//
//  Created by glw on 2022/12/5.
//

#import "YcoreOpenUrlManager.h"

#import "WXApiManager.h"
#import "YcoreUserManager.h"
#import "YcoreConfiguration+URL.h"
#import "YcoreNotificationConfig.h"
#import "YcoreApplicationUtil.h"

// DB
#import "YcoreTransactionDAO.h"

// vc
#import "YcoreBaseNavigationController.h"
#import "YcoreTransactionInfoViewController.h"
#import "YCOHttpManager.h"
#import "YcoreTabBarController.h"
@implementation YcoreOpenUrlManager

#pragma mark — Public
/// 单例对象
+ (instancetype)sharedInstance {
    static YcoreOpenUrlManager *_sharedSingleton = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        //不能再使用alloc方法
        //因为已经重写了allocWithZone方法，所以这里要调用父类的分配空间的方法
        _sharedSingleton = [[super allocWithZone:NULL] init];
    });
    return _sharedSingleton;
}

-(BOOL)handleOpenURL:(NSURL *)url {
    NSString *urlString = url.absoluteString;
    NSString *scheme = [NSString stringWithFormat:@"%@://", [YcoreConfiguration sharedInstance].urlScheme];
    if ([urlString containsString:scheme]) {
        NSString *paramStr = [urlString componentsSeparatedByString:scheme].lastObject;
        NSString *insuranceNo = @"";
        NSString *token = @"";
        NSString *tokenKey = @"token=";
        if (paramStr && [paramStr containsString:tokenKey]) {
            token = [paramStr componentsSeparatedByString:tokenKey].lastObject;
        }
        
        NSString *key = @"insuranceNo=";
        if (paramStr && [paramStr containsString:key]) {
            insuranceNo = [paramStr componentsSeparatedByString:key].lastObject;
        }
        
        if (token.length > 0) {
            if (insuranceNo.length > 0) {
                Ycore_WeakSelf(self)
                [self loginAgain:token completion:^{
                    [weakself openTransactionInfoWithBusinessKey:insuranceNo];
                }];
            }else {
                [self loginAgain:token completion:nil];
            }
        }else {
            if (insuranceNo.length > 0) {
                [self openTransactionInfoWithBusinessKey:insuranceNo];
            }
        }
        NSString *mainKey = @"dualrecord/main";
        if (paramStr && [paramStr containsString:mainKey]) {
            [self toMainPage];
        }
        return YES;
    }
    
    return [WXApi handleOpenURL:url delegate:[WXApiManager sharedManager]];
}

- (void)loginAgain:(NSString *)token completion:(void (^)(void))completion{
    //先退出登录
    [[YcoreUserManager sharedInstance] deleteLoginInfo];
    [[NSNotificationCenter defaultCenter] postNotificationName:YcoreLoginStateDidChangeNotification object:nil];
    //重新登录
    [[YCOHttpManager sharedInstance] checkToken:token success:^(NSDictionary * _Nonnull responseObject) {
        [[YcoreUserManager sharedInstance] saveOrUpdateLoginInfo:responseObject];
        UIApplication.sharedApplication.delegate.window.rootViewController =  [[YcoreTabBarController alloc] init];
        completion();
    } failure:^(YCOBaseError * _Nonnull error) {
        NSLog(@"error:%@",error.description);
    }];
}

- (void)toMainPage {
    if (![YcoreUserManager sharedInstance].isLogin) return;
    [[NSNotificationCenter defaultCenter] postNotificationName:YcoreTabbarToMainPageNotification object:nil];
}

-(void)openTransactionInfoWithBusinessKey:(NSString *)buinessKey {
    if (![YcoreUserManager sharedInstance].isLogin) return;
    
    YcoreTransactionBean *transaction = [YcoreTransactionDAO getTransactionByBusinessKey:buinessKey userName:[YcoreUserManager sharedInstance].agentCode];
    if (!transaction) return;
    
    YcoreTransactionInfoViewController *vc = [[YcoreTransactionInfoViewController alloc] init];
    vc.transactionId = transaction.transactionId;
    UIViewController *currentVC = [YcoreApplicationUtil getCurrentVC];
    if (currentVC.navigationController)
        [currentVC.navigationController pushViewController:vc animated:YES];
    else {
        YcoreBaseNavigationController *naVC = [[YcoreBaseNavigationController alloc] initWithRootViewController:vc];
        naVC.modalPresentationStyle = UIModalPresentationFullScreen;
        [currentVC presentViewController:naVC animated:YES completion:nil];
    }
}


@end
