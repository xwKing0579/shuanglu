//
//  YcoreBaseTabBarController.m
//  YcoreRecordSDK
//
//  Created by glw on 2020/12/28.
//

#import "YcoreBaseTabBarController.h"

@interface YcoreBaseTabBarController ()

@end

@implementation YcoreBaseTabBarController

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
}

- (BOOL)shouldAutorotate {
    return [self.selectedViewController shouldAutorotate];
}

- (UIInterfaceOrientationMask)supportedInterfaceOrientations {
    return [self.selectedViewController supportedInterfaceOrientations];
}

- (UIInterfaceOrientation)preferredInterfaceOrientationForPresentation {
    return [self.selectedViewController preferredInterfaceOrientationForPresentation];
}

@end
