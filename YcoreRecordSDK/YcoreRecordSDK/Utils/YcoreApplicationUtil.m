//
//  YcoreApplicationUtil.m
//  YcoreRecordSDK
//
//  Created by glw on 2022/4/24.
//

#import "YcoreApplicationUtil.h"

@implementation YcoreApplicationUtil

+ (id)getCurrentWindow {
    UIWindow *window = nil;
    if (@available(iOS 15, *)) {
        __block UIScene * _Nonnull tmpSc;
         [[[UIApplication sharedApplication] connectedScenes] enumerateObjectsUsingBlock:^(UIScene * _Nonnull obj, BOOL * _Nonnull stop) {
             if (obj.activationState == UISceneActivationStateForegroundActive) {
                 tmpSc = obj;
                 *stop = YES;
             }
         }];
         UIWindowScene *curWinSc = (UIWindowScene *)tmpSc;
        window = curWinSc.keyWindow;
     }
    if (window == nil) {
        NSArray *arr = [[UIApplication sharedApplication] windows];
        window = [[UIApplication sharedApplication] windows].firstObject;
    }
    
    return window;
}

+ (UIViewController *)getRootVC {
    UIViewController *result = nil;
    UIWindow * window = [self getCurrentWindow];
    if (window.windowLevel != UIWindowLevelNormal)
    {
        NSArray *windows = [[UIApplication sharedApplication] windows];
        for(UIWindow * tmpWin in windows)
        {
            if (tmpWin.windowLevel == UIWindowLevelNormal)
            {
                window = tmpWin;
                break;
            }
        }
    }
    UIView *frontView = nil;
    id nextResponder = nil;
    if ([window subviews].count) {
        frontView = [[window subviews] objectAtIndex:0];
        nextResponder = [frontView nextResponder];
    }
    if ([nextResponder isKindOfClass:[UIViewController class]])
        result = nextResponder;
    else
        result = window.rootViewController;
    return result;
}
+ (UIViewController *)getCurrentVC {
    UIViewController  *currentViewController = [self getRootVC];
    BOOL runLoopFind = YES;
    while (runLoopFind) {
        if (currentViewController.presentedViewController) {
            currentViewController = currentViewController.presentedViewController;
        } else if ([currentViewController isKindOfClass:[UINavigationController class]]) {
            UINavigationController* navigationController = (UINavigationController* )currentViewController;
            currentViewController = [navigationController.childViewControllers lastObject];
        } else if ([currentViewController isKindOfClass:[UITabBarController class]]) {
            UITabBarController* tabBarController = (UITabBarController* )currentViewController;
            currentViewController = tabBarController.selectedViewController;
        } else {
            NSUInteger childViewControllerCount = currentViewController.childViewControllers.count;
            if (childViewControllerCount > 0) {
                currentViewController = currentViewController.childViewControllers.lastObject;
                return currentViewController;
            } else {
                return currentViewController;
            }
        }
    }
    return currentViewController;
}

@end
