//
//  YcoreRecordTipListRejectCollectionViewCell.m
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/13.
//

#import "YcoreRecordTipListRejectCollectionViewCell.h"
#import "YcoreButton.h"
#import "YcoreTagLabel.h"

@interface YcoreRecordTipListRejectCollectionViewCell ()

@property (nonatomic,strong) YcoreButton *titleBtn;
@property (nonatomic,strong) YcoreTagLabel *textLab;

@end

@implementation YcoreRecordTipListRejectCollectionViewCell

+ (CGFloat)titleBtnHeight {
    return Ycore_Width(35);
}

+ (CGFloat)textLabLeft {
    return Ycore_Width(10);
}

+ (CGFloat)textLabRight {
    return Ycore_Width(10);
}

+ (UIFont *)textFont {
    return [YcoreFont systemFontOfSize:14];
}

+ (UIEdgeInsets)textInsets {
    return UIEdgeInsetsMake(13, 15, 10, 15);
}

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self setupView];
    }
    return self;
}

- (void)setModel:(YcoreRecordTipListRejectCollectionViewCellModel *)model {
    if (![model isMemberOfClass:[YcoreRecordTipListRejectCollectionViewCellModel class]]) {
        return;
    }
    NSString *title = @"驳回原因";
    NSString *imageName = @"ycore_record_reject_season";
    UIColor *titleColor = ycore_ColorHex(@"#FFAA00");
    UIColor *color = ycore_ColorHex(@"#FFF0D1");
    switch (model.type) {
        case YcoreRecordTipListRejectCollectionViewCellTypeSuggestion:
            title = @"整改意见";
            imageName = @"ycore_record_reject_suggestion";
            titleColor = ycore_ColorHex(@"#1296DB");
            color = ycore_ColorHex(@"#E2F6FF");
            break;
            
        default:
            
            break;
    }
    [self.titleBtn setTitle:title forState:UIControlStateNormal];
    [self.titleBtn setTitleColor:titleColor forState:UIControlStateNormal];
    [self.titleBtn setImage:[[YcoreResourcesBundleUtil sharedInstance] imageNamed:imageName] forState:UIControlStateNormal];
    self.textLab.text = model.text;
    self.textLab.backgroundColor = color;
    
}

#pragma mark — 初始化页面
- (void)setupView
{
    [self.titleBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.and.centerX.equalTo(self.contentView);
        make.left.equalTo(self.textLab);
        make.height.mas_equalTo([[self class] titleBtnHeight]);
    }];
    
    [self.textLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.mas_equalTo(0);
        make.top.equalTo(self.titleBtn.mas_bottom);
        make.left.mas_equalTo([[self class] textLabLeft]);
        make.right.mas_equalTo(-[[self class] textLabRight]);
    }];
}

#pragma mark - 懒加载
- (YcoreButton *)titleBtn {
    if (!_titleBtn) {
        _titleBtn = [[YcoreButton alloc] init];
        _titleBtn.margin = Ycore_Width(7);
        _titleBtn.glw_font = [YcoreFont boldSystemFontOfSize:13];
        _titleBtn.imageSize = CGSizeMake(_titleBtn.font.lineHeight, _titleBtn.font.lineHeight);
        _titleBtn.aligmentType = YcoreButtonContentAligmentTypeLeft;
        _titleBtn.layoutType = YcoreButtonContentLayoutTypeLeftImage;
        _titleBtn.userInteractionEnabled = NO;
        [self.contentView addSubview:_titleBtn];
    }
    return _titleBtn;
}

- (YcoreTagLabel *)textLab {
    if (!_textLab) {
        _textLab = [[YcoreTagLabel alloc] init];
        _textLab.font = [[self class] textFont];
        _textLab.insets = [[self class] textInsets];
        _textLab.textColor = Ycore_TextColor_Title;
        _textLab.numberOfLines = 0;
        [self.contentView addSubview:_textLab];
    }
    return _textLab;
}
@end

@implementation YcoreRecordTipListRejectCollectionViewCellModel

- (instancetype)init {
    self = [super init];
    if (self) {
        self.cellReuseIdentifier = @"YcoreRecordTipListRejectCollectionViewCell";
    }
    return self;
}

- (void)updateCellHeight {
    CGFloat titleBtnHeightt = [YcoreRecordTipListRejectCollectionViewCell titleBtnHeight];
    CGFloat textLabLeft = [YcoreRecordTipListRejectCollectionViewCell textLabLeft];
    CGFloat textLabRight = [YcoreRecordTipListRejectCollectionViewCell textLabRight];
    UIFont *textFont = [YcoreRecordTipListRejectCollectionViewCell textFont];
    UIEdgeInsets textInsets = [YcoreRecordTipListRejectCollectionViewCell textInsets];
    
    CGFloat width = self.cellWidth - textLabLeft - textLabRight;
    width -= - textInsets.left - textInsets.right;
    CGFloat height = [self.text boundingRectWithSize:CGSizeMake(width, MAXFLOAT) options:NSStringDrawingUsesFontLeading | NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName : textFont} context:nil].size.height;
    if (height > 0) {
        height += textInsets.top + textInsets.bottom;
    }
    self.cellHeight = ceil(height + titleBtnHeightt);
}

@end
