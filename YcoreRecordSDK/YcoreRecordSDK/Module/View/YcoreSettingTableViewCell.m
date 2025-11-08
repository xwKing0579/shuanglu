//
//  YcoreSettingTableViewCell.m
//  YcoreRecordSDK
//
//  Created by glw on 2020/12/29.
//

#import "YcoreSettingTableViewCell.h"

#import <SDWebImage.h>
#import "YcoreResourcesBundleUtil.h"

@interface YcoreSettingTableViewCell ()

@property (nonatomic,strong) UIImageView *leftImageView;
@property (nonatomic,strong) UILabel *titleLab;
@property (nonatomic,strong) UILabel *detailLab;

@property (nonatomic,strong) UIImageView *nextImageView;
@property (nonatomic,strong) UISwitch *stch;

@end

@implementation YcoreSettingTableViewCell

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
}

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        [self setupView];
    }
    return self;
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

- (void)setModel:(YcoreSettingTableViewCellModel *)model {
    _model = model;
    [self setupView];
}

#pragma mark — 事件
- (void)switchValueDidChange:(UISwitch *)sender {
    if (self.model.switchBlock) {
        self.model.switchBlock(sender.isOn);
    }
}

#pragma mark — 初始化页面
- (void)setupView
{
    
    [self.leftImageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(15);
        make.width.and.height.mas_equalTo(17);
        make.centerY.equalTo(self.contentView);
    }];
    
    [self.titleLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.contentView);
        make.left.equalTo(self.leftImageView.mas_right).offset(10);
    }];
    
    switch (self.model.cellStyle) {
        case YcoreSettingTableViewCellStyleNext:
        {
            _stch.hidden = YES;
            self.detailLab.hidden = NO;
            self.nextImageView.hidden = NO;
            [self.nextImageView mas_makeConstraints:^(MASConstraintMaker *make) {
                make.right.mas_equalTo(-15);
                make.width.mas_equalTo(6);
                make.height.mas_equalTo(11);
                make.centerY.equalTo(self.contentView);
            }];
            
            [self.detailLab mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.centerY.equalTo(self.contentView);
                make.right.equalTo(self.nextImageView.mas_left).offset(-5);
            }];
        }
            break;
            
        case YcoreSettingTableViewCellStyleSwitch:
        {
            self.detailLab.hidden = YES;
            _nextImageView.hidden = YES;
            self.stch.hidden = NO;
            self.stch.on = self.model.isOn;
            [self.stch mas_makeConstraints:^(MASConstraintMaker *make) {
                make.right.mas_equalTo(-15);
                make.centerY.equalTo(self.contentView);
            }];
        }
            break;
        case YcoreSettingTableViewCellStyleDetail:
        {
            self.detailLab.hidden = NO;
            _nextImageView.hidden = YES;
            [self.detailLab mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.right.mas_equalTo(-15);
                make.centerY.equalTo(self.contentView);
            }];
        }
            break;
            
        default:
            break;
    }
    
    self.titleLab.text = self.model.title;
    self.detailLab.text = self.model.detail;
    if (self.model.imageUrl) {
        [self.leftImageView sd_setImageWithURL:[NSURL URLWithString:self.model.imageUrl]];
    }
    else if (self.model.imageName) {
        self.leftImageView.image = [[YcoreResourcesBundleUtil sharedInstance] imageNamed:self.model.imageName];
    }
}

#pragma mark - 懒加载
- (UIImageView *)leftImageView {
    if (!_leftImageView) {
        _leftImageView = [[UIImageView alloc] init];
        _leftImageView.contentMode = UIViewContentModeScaleAspectFit;
        [self.contentView addSubview:_leftImageView];
    }
    return _leftImageView;
}

- (UILabel *)titleLab {
    if (!_titleLab) {
        _titleLab = [[UILabel alloc] init];
        _titleLab.textColor = Ycore_TextColor_SubTitle;
        _titleLab.font = [YcoreFont systemFontOfSize:16];
        [self.contentView addSubview:_titleLab];
    }
    return _titleLab;
}

- (UILabel *)detailLab {
    if (!_detailLab) {
        _detailLab = [[UILabel alloc] init];
        _detailLab.textColor = Ycore_TextColor_SubTitle;
        _detailLab.font = [YcoreFont systemFontOfSize:16];
        [self.contentView addSubview:_detailLab];
    }
    return _detailLab;
}

- (UIImageView *)nextImageView {
    if (!_nextImageView) {
        _nextImageView = [[UIImageView alloc] initWithImage:[[YcoreResourcesBundleUtil sharedInstance] imageNamed:@"ycore_setting_next"]];
        [self.contentView addSubview:_nextImageView];
    }
    return _nextImageView;
}

- (UISwitch *)stch {
    if (!_stch) {
        _stch = [[UISwitch alloc] init];
        _stch.onTintColor = Ycore_MainColor;
        [_stch addTarget:self action:@selector(switchValueDidChange:) forControlEvents:UIControlEventValueChanged];
        [self.contentView addSubview:_stch];
    }
    return _stch;
}

@end

@implementation YcoreSettingTableViewCellModel
@end
