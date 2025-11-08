//
//  YcoreRecordTipListPureTextCollectionViewCell.m
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/12.
//

#import "YcoreRecordTipListPureTextCollectionViewCell.h"

static CGFloat YcoreRecordTipListPureTextCollectionViewCell_textLab_Top = 5;
static CGFloat YcoreRecordTipListPureTextCollectionViewCell_textLab_Left = 10;
static CGFloat YcoreRecordTipListPureTextCollectionViewCell_textLab_Right = 10;
static CGFloat YcoreRecordTipListPureTextCollectionViewCell_textLab_Bottom = 5;

@interface YcoreRecordTipListPureTextCollectionViewCell ()

@property (nonatomic,strong) UILabel *textLab;

@end

@implementation YcoreRecordTipListPureTextCollectionViewCell

+ (UIFont *)textFont {
    return [YcoreFont systemFontOfSize:12];
}

- (void)setModel:(YcoreRecordTipListPureTextCollectionViewCellModel *)model {
    if (![model isMemberOfClass:[YcoreRecordTipListPureTextCollectionViewCellModel class]]) {
        return;
    }
    self.textLab.text = model.text;
    self.textLab.textColor = model.isLeftEqualToCenterView ? [UIColor blackColor] : Ycore_TextColor_Content;
    CGFloat left = YcoreRecordTipListPureTextCollectionViewCell_textLab_Left;
    CGFloat right = YcoreRecordTipListPureTextCollectionViewCell_textLab_Right;
    if (model.isLeftEqualToCenterView) {
        left = YcoreRecordTipListBaseCollectionViewCell_CenterView_Left;
        right = YcoreRecordTipListBaseCollectionViewCell_CenterView_Right;
    }
    [self.textLab mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(left);
        make.right.mas_equalTo(-right);
        make.top.mas_equalTo(YcoreRecordTipListPureTextCollectionViewCell_textLab_Top);
        make.bottom.mas_equalTo(-YcoreRecordTipListPureTextCollectionViewCell_textLab_Bottom);
    }];
}

#pragma mark - 懒加载
- (UILabel *)textLab {
    if (!_textLab) {
        _textLab = [[UILabel alloc] init];
        _textLab.numberOfLines = 0;
        _textLab.textColor = Ycore_TextColor_Content;
        _textLab.font = [[self class] textFont];
        [self.contentView addSubview:_textLab];
    }
    return _textLab;
}
@end

@implementation YcoreRecordTipListPureTextCollectionViewCellModel

- (instancetype)init {
    self = [super init];
    if (self) {
        self.cellReuseIdentifier = @"YcoreRecordTipListPureTextCollectionViewCell";
    }
    return self;
}

- (void)updateCellHeight {
    CGFloat width = self.cellWidth - YcoreRecordTipListPureTextCollectionViewCell_textLab_Left - YcoreRecordTipListPureTextCollectionViewCell_textLab_Right;
    CGFloat height = [self.text boundingRectWithSize:CGSizeMake(width, MAXFLOAT) options:NSStringDrawingUsesFontLeading | NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName : [YcoreRecordTipListPureTextCollectionViewCell textFont]} context:nil].size.height + YcoreRecordTipListPureTextCollectionViewCell_textLab_Bottom + YcoreRecordTipListPureTextCollectionViewCell_textLab_Top;
    self.cellHeight = ceil(height);
}

@end
