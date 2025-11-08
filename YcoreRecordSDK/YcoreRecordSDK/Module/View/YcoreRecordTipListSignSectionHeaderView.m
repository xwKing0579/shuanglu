//
//  YcoreRecordTipLIistSignSectionHeaderView.m
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/12.
//

#import "YcoreRecordTipListSignSectionHeaderView.h"

@implementation YcoreRecordTipListSignSectionHeaderView

/** imageView的宽度 */
+ (CGFloat)imageViewWidth {
    ///字体高度
    CGFloat pointSize = [self titleLabFont].pointSize;
    return pointSize;
}

/** imageView的高度 */
+ (CGFloat)imageViewHeight {
    return [self imageViewWidth];
}

/** imageView的左边距 */
+ (CGFloat)imageViewLeft {
    return 10;
}

/** imageView的titleLab的上间距 */
+ (CGFloat)imageViewAndTitleLabTopOffset {
    ///文字行高
    CGFloat lineHeight = [self titleLabFont].lineHeight;
    ///字体高度
    CGFloat pointSize = [self titleLabFont].pointSize;
    CGFloat top = (lineHeight - pointSize)/2.0;
    return top;
}

/** titleLab的右边距 */
+ (CGFloat)titleLabRight {
    return 10;
}

/** titleLab的上边距 */
+ (CGFloat)titleLabTop {
    return 10;
}

/** titleLab和imageView的间距 */
+ (CGFloat)titleLabAndImageViewMargin {
    return 10;
}

+ (YcoreFont *)titleLabFont {
    return [YcoreFont boldSystemFontOfSize:14];
}

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self setupView];
    }
    return self;
}

- (void)setModel:(YcoreRecordTipListSignSectionHeaderViewModel *)model {
    if (![model isMemberOfClass:[YcoreRecordTipListSignSectionHeaderViewModel class]]) {
        return;
    }
    
    self.titleLab.attributedText = [model title];
}

#pragma mark — 初始化页面
- (void)setupView
{
    CGFloat imageViewWdith = [[self class] imageViewWidth];
    CGFloat imageViewHeight = [[self class] imageViewHeight];
    CGFloat imageViewLeft = [[self class] imageViewLeft];
    CGFloat imageViewAndTitleLabTopOffset = [[self class] imageViewAndTitleLabTopOffset];
    
    CGFloat titleLabAndImageViewMargin = [[self class] titleLabAndImageViewMargin];
    CGFloat titleLabRight = [[self class] titleLabRight];
    
    [self.imageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.titleLab.mas_top).offset(imageViewAndTitleLabTopOffset);
        make.left.mas_equalTo(imageViewLeft);
        make.width.mas_equalTo(imageViewWdith);
        make.height.mas_equalTo(imageViewHeight);
    }];
    
    [self.titleLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self);
        make.right.mas_equalTo(-titleLabRight);
        make.left.equalTo(self.imageView.mas_right).offset(titleLabAndImageViewMargin);
    }];
}

#pragma mark - 懒加载
- (UIImageView *)imageView {
    if (!_imageView) {
        _imageView = [[UIImageView alloc] init];
        _imageView.contentMode = UIViewContentModeScaleAspectFit;
        UIImage *image = [[YcoreResourcesBundleUtil sharedInstance] imageNamed:@"ycore_record_sign"];
        image = [image imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
        _imageView.image = image;
        _imageView.tintColor = Ycore_MainColor;
        [self addSubview:_imageView];
    }
    return _imageView;
}

@end

@implementation YcoreRecordTipListSignSectionHeaderViewModel

- (instancetype)init {
    self = [super init];
    if (self) {
        self.height = 40;
        self.textFont = [[YcoreRecordTipListSignSectionHeaderView class] titleLabFont];
        self.tagTextFont = [[YcoreRecordTipListSignSectionHeaderView class] titleLabFont];
        self.reuseIdentifier = @"YcoreRecordTipListSignSectionHeaderView";
    }
    return self;
}

- (CGFloat)textWidth {
    CGFloat imageViewWdith = [[YcoreRecordTipListSignSectionHeaderView class] imageViewWidth];
    CGFloat imageViewLeft = [[YcoreRecordTipListSignSectionHeaderView class] imageViewLeft];
    
    CGFloat titleLabAndImageViewMargin = [[YcoreRecordTipListSignSectionHeaderView class] titleLabAndImageViewMargin];
    CGFloat titleLabRight = [[YcoreRecordTipListSignSectionHeaderView class] titleLabRight];
    
    CGFloat textWidth = self.width - imageViewWdith - imageViewLeft - titleLabAndImageViewMargin - titleLabRight;
    return textWidth;
}

@end

@implementation YcoreRecordTipListPopSignSectionHeaderView

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.imageView.tintColor = ycore_ColorHex(@"#0B82C0");
        self.titleLab.font = [YcoreFont boldSystemFontOfSize:14];
        self.backgroundColor = Ycore_BGColor;
    }
    return self;
}

- (void)setModel:(YcoreRecordTipListPopSignSectionHeaderViewModel *)model {
    [super setModel:model];
    if (![model isMemberOfClass:[YcoreRecordTipListPopSignSectionHeaderViewModel class]]) {
        return;
    }
    self.titleLab.attributedText = [model title];
}

@end

@implementation YcoreRecordTipListPopSignSectionHeaderViewModel

- (instancetype)init {
    self = [super init];
    if (self) {
        self.height = 30;
        self.reuseIdentifier = @"YcoreRecordTipListPopSignSectionHeaderView";
    }
    return self;
}

@end
