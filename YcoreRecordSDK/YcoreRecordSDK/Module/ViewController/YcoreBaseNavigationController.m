//
//  YcoreBaseNavigationController.m
//  YcoreRecordSDK
//
//  Created by glw on 2020/12/28.
//

#import "YcoreBaseNavigationController.h"

#import "YcoreRecordSDKDef.h"
#import "YcoreResourcesBundleUtil.h"
#import "UIImage+YcoreAdd.h"

///vc
#import "YcoreBaseViewController.h"

@interface YcoreBaseNavigationController ()<UINavigationControllerDelegate>

@end

@implementation YcoreBaseNavigationController

+ (void)initialize {
    UINavigationBar *naviBar = [UINavigationBar appearance];
    
    ///导航栏背景图
    [naviBar setShadowImage:[UIImage new]];///除去阴影线
    [naviBar setBackgroundImage:[UIImage yc_imageWithColor:[UIColor whiteColor]] forBarMetrics:UIBarMetricsDefault];
    
    ///字体
    NSDictionary *textAttributes = @{NSForegroundColorAttributeName : Ycore_TextColor_SubTitle, NSFontAttributeName : [YcoreFont boldSystemFontOfSize:17]};
    [naviBar setTitleTextAttributes:textAttributes];
    
    if (@available(iOS 15.0, *)) {
        UINavigationBarAppearance *appearance = [[UINavigationBarAppearance alloc] init];
        [appearance setShadowImage:[UIImage yc_imageWithColor:[UIColor whiteColor]]];
        [appearance setBackgroundColor:[UIColor whiteColor]];
        [appearance setBackgroundImage:[UIImage yc_imageWithColor:[UIColor whiteColor]]];
        appearance.titleTextAttributes = textAttributes;
        [naviBar setScrollEdgeAppearance:appearance];
    }
}

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    self.delegate = self;
}

- (BOOL)shouldAutorotate {
    return [self.topViewController shouldAutorotate];
}

- (UIInterfaceOrientationMask)supportedInterfaceOrientations {
    return [self.topViewController supportedInterfaceOrientations];
}

- (UIInterfaceOrientation)preferredInterfaceOrientationForPresentation {
    return [self.topViewController preferredInterfaceOrientationForPresentation];
}

#pragma mark - 自定义返回按钮
-(void)pushViewController:(UIViewController *)viewController animated:(BOOL)animated
{
    viewController.hidesBottomBarWhenPushed = self.viewControllers.count;
    
    [super pushViewController:viewController animated:animated];
    
    CGRect frame = self.tabBarController.tabBar.frame;
    frame.origin.y = Ycore_ScreenHeight - frame.size.height;
    self.tabBarController.tabBar.frame = frame;
}

-(void)navigationController:(UINavigationController *)navigationController willShowViewController:(UIViewController *)viewController animated:(BOOL)animated
{
    if ([viewController isKindOfClass:[YcoreBaseViewController class]]) {
        YcoreBaseViewController *vc = (YcoreBaseViewController *)viewController;
        CGRect frame = vc.view.frame;
        if (vc.isHiddenNaviBar) {
            frame.origin.y = 0;
            [vc.navigationController setNavigationBarHidden:YES animated:animated];
        }
        else
        {
            frame.origin.y = Ycore_TopHeight;
            [vc.navigationController setNavigationBarHidden:NO animated:animated];
        }
    }
}

@end
