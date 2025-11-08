//
//  YcoreRecordTipsViewController.m
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/5.
//

#import "YcoreRecordTipsViewController.h"

///view
#import "YcoreRecordTipListView.h"
#import "YcoreRecordTipPreCheckView.h"
#import "YcoreRecordSignQrCodeAlert.h"

@interface YcoreRecordTipsViewController ()

@property (nonatomic,strong) YcoreRecordTipsMenuView *menuView;
@property (nonatomic,strong) UIView *contentView;
@property (nonatomic,strong) YcoreRecordTipListView *tipView;
@property (nonatomic,strong) YcoreRecordTipPreCheckView *preCheckView;
@property (nonatomic,strong) YcoreRecordTipPopView *popView;
@property (nonatomic,strong) YcoreRecordSignQrCodeAlert *qrcodeView;///签字二维码

@end

@implementation YcoreRecordTipsViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    
    self.menuView.hidden = NO;
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
}

- (void)setCurrentIndex:(NSInteger)currentIndex {
    if (_currentIndex == currentIndex) {
        return;
    }
    _currentIndex = currentIndex;
    self.menuView.currentIndex = currentIndex;
    [self.menuView reload];
}

- (void)reloadMenuWithTitles:(NSArray *)titles {
    self.menuView.titles = titles;
    [self.menuView reload];
}

- (void)reloadTipListViewWithDataSource:(NSArray *)dataSource
                 userInteractionEnabled:(BOOL)userInteractionEnabled voiceContentPlayed:(BOOL)voiceContentPlayed {
    self.tipView.userInteractionEnabled = userInteractionEnabled;
    self.tipView.dataSource = dataSource;
    [self.tipView reload];
}


- (void)reloadTipPopViewWithDataSource:(NSArray *)dataSource
                                 title:(NSString *)title
                          alertMessage:(nonnull NSString *)alertMessage
                             countDown:(NSInteger)countDown
                           contentType:(YcoreRecordPopContentType)contentType {
    self.popView.hidden = NO;
    self.popView.title = title;
    self.popView.alertMessage = alertMessage;
    self.popView.countdown = countDown;
    self.popView.dataSource = dataSource;
    self.popView.type = contentType;
    [self.popView reload];
}

- (void)closeTipPopView {
    if (self.popView.hidden) {
        return;
    }
    self.popView.hidden = YES;
    if (self.popCloseBlock) self.popCloseBlock();
}

- (void)showQrcodeWithImage:(UIImage *)qrcodeImage remark:(NSAttributedString *)remark expiredInterval:(double)expiredInterval {
    self.qrcodeView.remark = remark;
    self.qrcodeView.expiredInterval = expiredInterval;
    self.qrcodeView.qrcodeImage = qrcodeImage;
    [self.qrcodeView show];
}

- (void)showPreCheckViewWithDataSource:(NSArray *)dataSource {
    self.preCheckView.hidden = NO;
    self.preCheckView.dataSource = dataSource;
    [self.preCheckView reload];
}

- (void)hiddenPreCheckView {
    self.preCheckView.hidden = YES;
}

#pragma mark - 懒加载
- (YcoreRecordTipsMenuView *)menuView {
    if (!_menuView) {
        _menuView = [[YcoreRecordTipsMenuView alloc] init];
        _menuView.userInteractionEnabled = NO;
        _menuView.currentIndex = self.currentIndex;
        _menuView.selectBlock = self.selectBlock;
        
        [self.view addSubview:_menuView];
        [_menuView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.mas_equalTo(0);
            make.left.and.right.equalTo(self.view);
        }];
    }
    return _menuView;
}

- (UIView *)contentView {
    if (!_contentView) {
        _contentView = [[UIView alloc] init];
        _contentView.backgroundColor = [UIColor whiteColor];
        [self.view addSubview:_contentView];
        
        [_contentView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.menuView.mas_bottom).offset(5);
            make.left.mas_equalTo(5);
            make.bottom.mas_equalTo(-5);
            make.centerX.equalTo(self.view);
        }];
    }
    return _contentView;
}

- (YcoreRecordTipListView *)tipView {
    if (!_tipView) {
        _tipView = [[YcoreRecordTipListView alloc] init];
        _tipView.layer.borderWidth = 1;
        _tipView.layer.borderColor = ycore_ColorHex(@"#CCCCCC").CGColor;
        _tipView.layer.cornerRadius = 5;
        _tipView.layer.masksToBounds = YES;
        [self.contentView addSubview:_tipView];
        [_tipView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self.contentView);
        }];
    }
    [self.view layoutIfNeeded];
    return _tipView;
}

- (YcoreRecordTipPreCheckView *)preCheckView {
    if (!_preCheckView) {
        _preCheckView = [[YcoreRecordTipPreCheckView alloc] init];
        _preCheckView.backgroundColor = [UIColor whiteColor];
        _preCheckView.rerecordBlock = self.rerecordBlock;
        [self.contentView insertSubview:_preCheckView aboveSubview:self.tipView];
        
        [_preCheckView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self.contentView);
        }];
    }
    return _preCheckView;
}

- (YcoreRecordTipPopView *)popView {
    if (!_popView) {
        _popView = [[YcoreRecordTipPopView alloc] init];
        Ycore_WeakSelf(self)
        _popView.closeBlock = ^{
            weakself.popView.hidden = YES;
            if (weakself.popCloseBlock) weakself.popCloseBlock();
        };
        
        [self.view addSubview:_popView];
        [_popView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self.view);
        }];
    }
    return _popView;
}

- (YcoreRecordSignQrCodeAlert *)qrcodeView {
    if (!_qrcodeView) {
        _qrcodeView = [[YcoreRecordSignQrCodeAlert alloc] init];
        _qrcodeView.yc_superView = self.view;
        _qrcodeView.duration = 0;
    }
    return _qrcodeView;
}
@end
