//
//  YcoreHomeHeaderView.m
//  YcoreRecordSDK
//
//  Created by glw on 2020/12/30.
//

#import "YcoreHomeHeaderView.h"

#import "YcoreRecordSDKDef.h"

///view
#import "YcoreButton.h"
#import "YcoreBannerView.h"

@interface YcoreHomeHeaderView ()

@property (nonatomic,strong) YcoreBannerView *bannerView;
@property (nonatomic,strong) YcoreButton *draftsView;

@end

@implementation YcoreHomeHeaderView

-(instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self setupView];
    }
    return self;
}

- (void)setBannerList:(NSArray *)bannerList {
    _bannerList = bannerList;
    self.bannerView.bannerList = bannerList;
    [self.bannerView mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.top.and.left.and.right.equalTo(self);
        make.bottom.equalTo(self.draftsView.mas_top);
        if (Ycore_ValidArray(bannerList)) {
            make.height.equalTo(self.bannerView.mas_width).multipliedBy(165/360.0);
        }
        else {
            make.height.mas_equalTo(Ycore_StatusBarHeight);
        }
    }];
}

#pragma mark — 初始化页面
- (void)setupView
{
    [self.draftsView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.height.mas_equalTo(38);
        make.left.mas_equalTo(16);
        make.centerX.and.bottom.equalTo(self);
    }];
    
    [self.bannerView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.and.left.and.right.equalTo(self);
        make.bottom.equalTo(self.draftsView.mas_top);
        make.height.mas_equalTo(Ycore_StatusBarHeight);
    }];
}

#pragma mark - 懒加载
- (YcoreBannerView *)bannerView {
    if (!_bannerView) {
        _bannerView = [[YcoreBannerView alloc] init];
        [self addSubview:_bannerView];
    }
    return _bannerView;
}

- (YcoreButton *)draftsView {
    if (!_draftsView) {
        _draftsView = [[YcoreButton alloc] init];
        _draftsView.margin = 5;
        _draftsView.imageSize = CGSizeMake(2, 12);
        _draftsView.glw_font = [YcoreFont systemFontOfSize:16];
        _draftsView.layoutType = YcoreButtonContentLayoutTypeLeftImage;
        _draftsView.aligmentType = YcoreButtonContentAligmentTypeLeft;
        [_draftsView setTitleColor:Ycore_TextColor_Title forState:UIControlStateNormal];
        [_draftsView setTitle:@"草稿箱" forState:UIControlStateNormal];
        [_draftsView setImage:[[YcoreResourcesBundleUtil sharedInstance] imageNamed:@"ycore_list_header_adorn"] forState:UIControlStateNormal];
        [self addSubview:_draftsView];
    }
    return _draftsView;
}
@end
