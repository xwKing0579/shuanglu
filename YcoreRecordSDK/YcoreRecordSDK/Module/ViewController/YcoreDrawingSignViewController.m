//
//  YcoreDrawingSignViewController.m
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/20.
//

#import "YcoreDrawingSignViewController.h"

///view
#import "YcoreRecordTipListDrawingBoardCollectionViewCell.h"

@interface YcoreDrawingSignViewController ()

@property (nonatomic,strong) YcoreSignDrawingBoardView *signView;


@end

@implementation YcoreDrawingSignViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    [self setupView];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self interfaceOrientation:UIInterfaceOrientationLandscapeRight];
}

-(BOOL)shouldAutorotate {
    return YES;
}

- (UIInterfaceOrientationMask)supportedInterfaceOrientations {
    return UIInterfaceOrientationMaskLandscapeRight;
}

- (UIInterfaceOrientation)preferredInterfaceOrientationForPresentation {
    return UIInterfaceOrientationLandscapeRight;
}

//强制转屏
- (void)interfaceOrientation:(UIInterfaceOrientation)orientation {
    if ([[UIDevice currentDevice] respondsToSelector:@selector(setOrientation:)]) {
        SEL selector  = NSSelectorFromString(@"setOrientation:");
        NSInvocation *invocation = [NSInvocation invocationWithMethodSignature:[UIDevice instanceMethodSignatureForSelector:selector]];
        [invocation setSelector:selector];
        [invocation setTarget:[UIDevice currentDevice]];
        int val = orientation;
        // 从2开始是因为0 1 两个参数已经被selector和target占用
        [invocation setArgument:&val atIndex:2];
        [invocation invoke];
    }
}


#pragma mark — 初始化页面
- (void)setupView
{
    UIViewController *signVC = [self.signManager getSignViewController];
    [self addChildViewController:signVC];
    [self.signView addSignView:signVC.view];
    [self.signView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.view);
    }];
}

#pragma mark - 懒加载
- (YcoreSignDrawingBoardView *)signView {
    if (!_signView) {
        _signView = [[YcoreSignDrawingBoardView alloc] init];
        _signView.confirmAction = self.signManager.confirmAction;
        _signView.clearAction = self.signManager.clearAction;
        Ycore_WeakSelf(self)
        _signView.cancelAction = ^{
            [weakself dismissViewControllerAnimated:YES completion:nil];
        };
        [self.view addSubview:_signView];
    }
    return _signView;
}

@end
