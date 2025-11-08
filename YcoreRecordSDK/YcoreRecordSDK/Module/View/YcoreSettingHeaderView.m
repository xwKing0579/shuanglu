//
//  YcoreSettingHeaderView.m
//  YcoreRecordSDK
//
//  Created by glw on 2020/12/29.
//

#import "YcoreSettingHeaderView.h"
#import "DennyEdgeLabel.h"
#import "YcoreUserManager.h"

@interface YcoreSettingHeaderView ()
/** 底部背景 */
@property (nonatomic,strong) UIImageView *bgImageView;
/** 头像 */
@property (nonatomic,strong) UIImageView *portraitImageView;
/** 姓名 */
@property (nonatomic,strong) UILabel *nameLab;
/** 渠道 */
@property (nonatomic,strong) DennyEdgeLabel *channelLab;
/** 工号 */
@property (nonatomic,strong) UILabel *instrumentLab;
/** 机构名称 */
@property (nonatomic,strong) UILabel *orgNameLab;

@end

@implementation YcoreSettingHeaderView

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
      
    }
    return self;
}

- (void)layoutSubviews {
    [super layoutSubviews];
    [self setupView];
}

#pragma mark — 初始化页面
- (void)setupView
{
    self.nameLab.text = [YcoreUserManager sharedInstance].agentName;
    self.channelLab.text = [YcoreUserManager sharedInstance].channelName;
    self.instrumentLab.text = [NSString stringWithFormat:@"工号：%@", [YcoreUserManager sharedInstance].agentCode];
    self.orgNameLab.text = [NSString stringWithFormat:@"所属机构：%@", [YcoreUserManager sharedInstance].orgName];
    

    [self.bgImageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self);
    }];
    
    [self.portraitImageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(20);
        make.centerY.equalTo(self.mas_centerY).offset(15);
        make.height.equalTo(self.portraitImageView.mas_width);
        make.width.equalTo(self.mas_width).multipliedBy(70/360.0);
    }];
    
    [self.nameLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.portraitImageView);
        make.left.equalTo(self.portraitImageView.mas_right).mas_offset(25);
    }];
    
    [self.channelLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.nameLab.mas_right).mas_offset(15);
        make.centerY.equalTo(self.nameLab);
        make.right.mas_lessThanOrEqualTo(-10);
    }];
    
    [self.instrumentLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.nameLab);
        make.top.equalTo(self.nameLab.mas_bottom).offset(17);
        make.right.mas_lessThanOrEqualTo(-10);
    }];
    
    [self.orgNameLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.nameLab);
        make.right.mas_lessThanOrEqualTo(-10);
        make.top.equalTo(self.instrumentLab.mas_bottom).offset(10);
    }];
    self.channelLab.layer.cornerRadius = self.channelLab.frame.size.height/2;
    self.channelLab.layer.masksToBounds = YES;
}

#pragma mark - 懒加载
- (UIImageView *)bgImageView {
    if (!_bgImageView) {
        _bgImageView = [[UIImageView alloc] initWithImage:[[YcoreResourcesBundleUtil sharedInstance] imageNamed:@"ycore_setting_header"]];
        _bgImageView.contentMode = UIViewContentModeScaleAspectFill;
        [self insertSubview:_bgImageView atIndex:0];
    }
    return _bgImageView;
}

- (UIImageView *)portraitImageView {
    if (!_portraitImageView) {
        _portraitImageView = [[UIImageView alloc] initWithImage:[[YcoreResourcesBundleUtil sharedInstance] imageNamed:@"ycore_default_portrait"]];
        _portraitImageView.contentMode = UIViewContentModeScaleAspectFill;
        [self addSubview:_portraitImageView];
    }
    return _portraitImageView;
}

- (UILabel *)nameLab {
    if (!_nameLab) {
        _nameLab = [[UILabel alloc] init];
        _nameLab.font = [YcoreFont systemFontOfSize:18];
        _nameLab.textColor = [UIColor whiteColor];
        [self addSubview:_nameLab];
    }
    return _nameLab;
}

- (DennyEdgeLabel *)channelLab {
    if (!_channelLab) {
        _channelLab = [[DennyEdgeLabel alloc] init];
        _channelLab.font = [YcoreFont systemFontOfSize:12];
        _channelLab.textColor = ycore_ColorHex(@"#BB7C04");
        _channelLab.numberOfLines = 0;
        _channelLab.backgroundColor = ycore_ColorHex(@"#FFF499");

        [self addSubview:_channelLab];
    }
    return _channelLab;
}

- (UILabel *)instrumentLab {
    if (!_instrumentLab) {
        _instrumentLab = [[UILabel alloc] init];
        _instrumentLab.font = [YcoreFont systemFontOfSize:14];
        _instrumentLab.textColor = [UIColor whiteColor];
        [self addSubview:_instrumentLab];
    }
    return _instrumentLab;
}

- (UILabel *)orgNameLab {
    if (!_orgNameLab) {
        _orgNameLab = [[UILabel alloc] init];
        _orgNameLab.font = [YcoreFont systemFontOfSize:14];
        _orgNameLab.textColor = [UIColor whiteColor];
        [self addSubview:_orgNameLab];
    }
    return _orgNameLab;
}

@end
