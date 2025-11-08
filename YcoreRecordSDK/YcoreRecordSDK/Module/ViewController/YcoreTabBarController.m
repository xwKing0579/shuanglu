//
//  YcoreTabBarController.m
//  YcoreRecordSDK
//
//  Created by glw on 2020/12/28.
//

#import "YcoreTabBarController.h"

#import "YcoreRecordSDKDef.h"
#import "YcoreResourcesBundleUtil.h"

///view
#import "UIImage+YcoreAdd.h"

///vc
#import "YcoreHomeViewController.h"
#import "YcoreSettiingViewController.h"
#import "YcoreBaseNavigationController.h"
#import "YcoreRejectedListViewController.h"
#import "YcoreUploadedListViewController.h"
#import "YcoreNotificationConfig.h"
@interface YcoreTabBarController ()

@property (nonatomic,strong) NSMutableArray *VCs;

@end

@implementation YcoreTabBarController

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(toMainPage) name:YcoreTabbarToMainPageNotification object:nil];
    [self setupTabBar];
    [self setupAllChildViewController];
}

- (void)toMainPage {
    self.selectedIndex = 0;
}
- (void)setupTabBar {
    self.tabBar.translucent = NO;
//    if (@available(iOS 13, *)) {
//        UITabBarAppearance *appearance = [self.tabBar.standardAppearance copy];
//        UIView *lView = [[UIView alloc] init];
//        lView.backgroundColor = Ycore_RGB(254, 255, 255);
//        appearance.backgroundImage = [UIImage yc_imageWithView:lView];
//        appearance.shadowImage = [UIImage yc_imageWithColor:Ycore_RGBA(0, 0, 0, 0.05)];
////         官方文档写的是 重置背景和阴影为透明
//        [appearance configureWithTransparentBackground];
//        self.tabBar.standardAppearance = appearance;
//    } else {
//        self.tabBar.backgroundImage = [UIImage new];
//        self.tabBar.shadowImage = [UIImage new];
//    }
    self.tabBar.backgroundImage = [UIImage new];
    self.tabBar.shadowImage = [UIImage new];
    self.selectedIndex = 0;
    
    ///设置阴影
    self.tabBar.layer.shadowColor = Ycore_RGBA(0, 0, 0, 0.05).CGColor;

    self.tabBar.layer.shadowOffset = CGSizeMake(0, -2);

    self.tabBar.layer.shadowOpacity = 0.25;
    
}

- (void)setupAllChildViewController {
    _VCs = @[].mutableCopy;
    
    ///首页
    YcoreHomeViewController *homeVC = [[YcoreHomeViewController alloc] init];
    [self setupChildViewController:homeVC title:@"首页" imageName:@"ycore_tabBar_home" selectedImageName:@"ycore_tabBar_home_selected"];
    
    ///驳回单
    YcoreRejectedListViewController *rejectedListVC = [[YcoreRejectedListViewController alloc] init];
    [self setupChildViewController:rejectedListVC title:@"驳回单" imageName:@"ycore_tabBar_rejected" selectedImageName:@"ycore_tabBar_rejected_selected"];
    
    ///已上传
    YcoreUploadedListViewController *uploadedListVC = [[YcoreUploadedListViewController alloc] init];
    [self setupChildViewController:uploadedListVC title:@"已上传" imageName:@"ycore_tabBar_uploaded" selectedImageName:@"ycore_tabBar_uploaded_selected"];
    
    ///我的
    YcoreSettiingViewController *settingVC = [[YcoreSettiingViewController alloc] init];
    [self setupChildViewController:settingVC title:@"设置" imageName:@"ycore_tabBar_setting" selectedImageName:@"ycore_tabBar_setting_selected"];
    
    self.viewControllers = _VCs;
}

-(void)setupChildViewController:(UIViewController *)controller title:(NSString *)title imageName:(NSString *)imageName selectedImageName:(NSString *)selectedImageName
{
    
    controller.title = title;
    controller.tabBarItem.title = title;//跟上面一样效果
    controller.tabBarItem.image = [[[YcoreResourcesBundleUtil sharedInstance] imageNamed:imageName] imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal];
    controller.tabBarItem.selectedImage = [[[YcoreResourcesBundleUtil sharedInstance] imageNamed:selectedImageName] imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal];
    
    if (@available(iOS 13.0, *)) {
        self.tabBar.unselectedItemTintColor = Ycore_TextColor_Content;//未选中时文字颜色
        self.tabBar.tintColor = Ycore_MainColor;//选中时文字颜色
    }
    else {
        [[UITabBarItem appearance] setTitleTextAttributes:@{NSForegroundColorAttributeName : Ycore_TextColor_Content} forState:UIControlStateNormal];
        [[UITabBarItem appearance] setTitleTextAttributes:@{NSForegroundColorAttributeName : Ycore_MainColor} forState:UIControlStateSelected];
    }
    
    YcoreBaseNavigationController *naviVC = [[YcoreBaseNavigationController alloc] initWithRootViewController:controller];
    
    [_VCs addObject:naviVC];
}

@end
