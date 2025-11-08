//
//  YcoreAlert.m
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/8.
//

#import "YcoreAlert.h"

static UIWindow *ycore_window;

@implementation YcoreAlert

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        _duration = 2;
        _yc_superView = [UIApplication sharedApplication].keyWindow;
    }
    return self;
}

#pragma mark — Public
- (void)setupView
{
    [self sendSubviewToBack:self.backgroundView];
    if (self.yc_superView) {
        [self.yc_superView addSubview:self];
        [self.yc_superView bringSubviewToFront:self];
        [self mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self.yc_superView);
        }];
    }
    else {
        
        if (!ycore_window) [self createWindow];
        ycore_window.rootViewController = [UIViewController new];
        [ycore_window.rootViewController.view addSubview:self];
        [self mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(ycore_window.rootViewController.view);
        }];
        
        ycore_window.hidden = NO;
    }
}

- (void)show {
    [self showWithDuration:self.duration];
}

- (void)showWithDuration:(double)duration {
    [self showWithDuration:duration superView:self.yc_superView];
}

- (void)showWithSuperView:(UIView *)superView {
    [self showWithDuration:self.duration superView:superView];
}

- (void)showWithDuration:(double)duration superView:(UIView * _Nullable)superView {
    if ([superView isKindOfClass:[UIView class]]) {
        self.yc_superView = superView;
    }
    else {
        self.yc_superView = nil;
    }
    
    self.duration = duration;
    [self clearHUD];
    [self setupView];
    if (duration > 0) {
        Ycore_WeakSelf(self)
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(self.duration * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            [weakself dismiss];
        });
    }
}

- (void)dismiss {
    [self removeFromSuperview];
    if (!self.yc_superView) {
        ycore_window.hidden = YES;
        ycore_window.rootViewController = nil;
    }
}

#pragma mark — Private
- (void)createWindow {
    ycore_window = [[UIWindow alloc] initWithFrame:CGRectMake(0, 0, Ycore_ScreenWidth, Ycore_ScreenHeight)];
    ycore_window.backgroundColor = [UIColor clearColor];
    ycore_window.windowLevel = UIWindowLevelAlert;
    ycore_window.hidden = YES;
    ycore_window.rootViewController = [[UIViewController alloc] init];
    
//    if (@available(iOS 13.0, *)) {
//        [[NSNotificationCenter defaultCenter] addObserverForName:UISceneWillConnectNotification object:nil queue:nil usingBlock:^(NSNotification * _Nonnull note) {
//                ycore_window.windowScene = note.object;
//            }];
//        if ([UIApplication sharedApplication].windows.count > 0) {
//            for (UIWindow * defaultWindow in [UIApplication sharedApplication].windows) {
//                if (defaultWindow.windowLevel == UIWindowLevelNormal) {
//                    ycore_window.windowScene = defaultWindow.windowScene;
//                }
//            }
//        }
//    }
}

- (void)clearHUD {
    NSArray *subViews = nil;
    if (self.yc_superView) {
        subViews = self.yc_superView.subviews;
    }
    else {
        subViews = ycore_window.rootViewController.view.subviews;
    }
    for (UIView *subView in subViews) {
        if ([subView isMemberOfClass:[self class]] && ![subView isEqual:self]) {
            [subView removeFromSuperview];
        }
    }
}

#pragma mark - 懒加载
- (UIView *)backgroundView {
    if (!_backgroundView) {
        _backgroundView = [[UIView alloc] init];
        _backgroundView.backgroundColor = ycore_ColorHex(@"#393939");
        _backgroundView.alpha = 0.8;
        [self addSubview:_backgroundView];
        [_backgroundView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self);
        }];
    }
    return _backgroundView;
}

@end
