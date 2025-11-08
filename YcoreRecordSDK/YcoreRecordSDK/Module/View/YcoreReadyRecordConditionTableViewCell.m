//
//  YcoreReadyRecordConditionTableViewCell.m
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/4.
//

#import "YcoreReadyRecordConditionTableViewCell.h"

@interface YcoreReadyRecordConditionTableViewCell ()

@property (nonatomic,strong) UILabel *conditionLab;

@end

@implementation YcoreReadyRecordConditionTableViewCell

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        [self setupView];
    }
    return self;
}

#pragma mark — 初始化页面
- (void)setupView
{
    [self.conditionLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(25);
        make.left.mas_equalTo(18);
        make.centerX.and.centerY.equalTo(self.contentView);
    }];
    
    NSString *title = @"请确认手机满足以下条件：\n";
    NSString *condition = @"1、充足电量，电量低于5%将自动停止录制；\n2、录制过程中不能有电话接入，接入将自动停止录制 ；\n3、存储空间至少大于2048M";
    NSMutableAttributedString * muStr = [[NSMutableAttributedString alloc] initWithString:[NSString stringWithFormat:@"%@%@", title, condition]];
    NSRange titleRange = NSMakeRange(0, title.length);
    [muStr addAttributes:@{NSForegroundColorAttributeName : Ycore_MainColor} range:titleRange];
    ///设置行间距
    NSMutableParagraphStyle *style = [[NSMutableParagraphStyle alloc] init];
    style.lineSpacing = 20;
    
    [muStr addAttributes:@{NSParagraphStyleAttributeName : style} range:NSMakeRange(0, muStr.string.length)];
    
    self.conditionLab.attributedText = [muStr copy];
}

#pragma mark - 懒加载
- (UILabel *)conditionLab {
    if (!_conditionLab) {
        _conditionLab = [[UILabel alloc] init];
        _conditionLab.numberOfLines = 0;
        _conditionLab.font = [YcoreFont systemFontOfSize:14];
        _conditionLab.textColor = ycore_ColorHex(@"#2A2A2A");
        [self.contentView addSubview:_conditionLab];
    }
    return _conditionLab;
}

@end
