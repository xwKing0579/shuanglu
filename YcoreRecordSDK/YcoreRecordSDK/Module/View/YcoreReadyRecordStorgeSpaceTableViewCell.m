//
//  YcoreReadyRecordStorgeSpaceTableViewCell.m
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/4.
//

#import "YcoreReadyRecordStorgeSpaceTableViewCell.h"

#import "YcoreDeviceUtil.h"

@interface YcoreReadyRecordStorgeSpaceTableViewCell ()

@property (nonatomic,strong) UILabel *titleLab;
@property (nonatomic,strong) UILabel *spaceLab;
@property (nonatomic,strong) UIProgressView *progressView;

@end

@implementation YcoreReadyRecordStorgeSpaceTableViewCell

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

-(instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        [self setupView];
    }
    return self;
}

#pragma mark — 初始化页面
- (void)setupView
{
    [self.titleLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(25);
        make.left.mas_equalTo(18);
        make.centerX.equalTo(self.contentView);
    }];
    
    [self.spaceLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.titleLab.mas_bottom).offset(15);
        make.left.and.right.equalTo(self.titleLab);
    }];
    
    [self.progressView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.height.mas_equalTo(12);
        make.bottom.mas_equalTo(-25);
        make.left.and.right.equalTo(self.titleLab);
        make.top.equalTo(self.spaceLab.mas_bottom).offset(25);
    }];
    
    float totalSpaceValue = [YcoreDeviceUtil getDeviceTotalDiskSize];
    float freeSpaceValue = [YcoreDeviceUtil getDeviceAvalibleDiskSize];
    NSString *des = [NSString stringWithFormat:@"可用空间为%.0lfM，预估可录制%.0lf分钟", freeSpaceValue,freeSpaceValue/([YcoreDeviceUtil isPad] ? 1 : 0.5)];
    NSMutableAttributedString *muStr = [[NSMutableAttributedString alloc] initWithString:des];
    self.spaceLab.attributedText = muStr;
    self.progressView.progress = 1 - freeSpaceValue/totalSpaceValue;
}

#pragma mark - 懒加载
- (UILabel *)titleLab {
    if (!_titleLab) {
        _titleLab = [[UILabel alloc] init];
        _titleLab.font = [YcoreFont systemFontOfSize:16];
        _titleLab.textColor = Ycore_MainColor;
        _titleLab.text = @"存储空间状态";
        [self.contentView addSubview:_titleLab];
    }
    return _titleLab;
}

- (UILabel *)spaceLab {
    if (!_spaceLab) {
        _spaceLab = [[UILabel alloc] init];
        _spaceLab.font = [YcoreFont systemFontOfSize:14];
        _spaceLab.textColor = Ycore_MainColor;
        [self.contentView addSubview:_spaceLab];
    }
    return _spaceLab;
}

- (UIProgressView *)progressView {
    if (!_progressView) {
        _progressView = [[UIProgressView alloc] init];
        _progressView.trackTintColor = Ycore_BGColor;
        _progressView.progressTintColor = Ycore_MainColor;
        _progressView.layer.cornerRadius = 6;
        _progressView.layer.masksToBounds = YES;
        [self.contentView addSubview:_progressView];
    }
    return _progressView;
}

@end
