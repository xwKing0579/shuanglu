//
//  YcoreVideoPreviewLayerView.m
//  YcoreRecordSDK
//
//  Created by glw on 2021/5/10.
//

#import "YcoreVideoPreviewLayerView.h"

@interface YcoreVideoPreviewLayerView ()

@property (nonatomic,strong) UIView *remoteRenderView;
@property (nonatomic,strong) UIButton *zoomBtn;
@property (nonatomic,assign) BOOL isBig;

@end

@implementation YcoreVideoPreviewLayerView

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self setupView];
    }
    return self;
}

- (void)setRemoteRenderView:(UIView *)remoteRenderView {
    if (_remoteRenderView) {
        [_remoteRenderView removeFromSuperview];
        _remoteRenderView = nil;
    }
    if (remoteRenderView) {
        _remoteRenderView = remoteRenderView;
        [self insertSubview:remoteRenderView atIndex:0];
    }
}


- (void)zoomBtnClick:(UIButton *)sender {
    if (self.zoomBlock) self.zoomBlock(self.isBig);
    self.isBig = !self.isBig;
    sender.selected = !sender.selected;
}

- (void)layoutSubviews {
    Ycore_WeakSelf(self)
    [self.layer.sublayers enumerateObjectsUsingBlock:^(__kindof CALayer * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        obj.frame = weakself.bounds;
    }];
    
    self.remoteRenderView.frame = self.bounds;
    [self.remoteRenderView.subviews enumerateObjectsUsingBlock:^(__kindof UIView * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        obj.frame = weakself.bounds;
    }];
}

#pragma mark — 初始化页面
- (void)setupView
{
    [self.zoomBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.and.bottom.equalTo(self);
        make.width.and.height.mas_equalTo(Ycore_Height(30));
    }];
}

#pragma mark - 懒加载
-(UIButton *)zoomBtn {
    if (!_zoomBtn) {
        _zoomBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        _zoomBtn.hidden = YES;
        [_zoomBtn addTarget:self action:@selector(zoomBtnClick:) forControlEvents:UIControlEventTouchUpInside];
        [_zoomBtn setImage:[[YcoreResourcesBundleUtil sharedInstance] imageNamed:@"ycore_in_fullscreen"] forState:UIControlStateNormal];
        [_zoomBtn setImage:[[YcoreResourcesBundleUtil sharedInstance] imageNamed:@"ycore_out_fullscreen"] forState:UIControlStateSelected];
        [self addSubview:_zoomBtn];
    }
    return _zoomBtn;
}

@end
