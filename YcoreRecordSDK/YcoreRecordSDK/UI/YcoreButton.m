//
//  YcoreButton.m
//  YcViewLib
//
//  Created by 顾龙威 on 2020/3/5.
//  Copyright © 2020 苟欣. All rights reserved.
//

#import "YcoreButton.h"
#import <Masonry/Masonry.h>

#define TitleKey    @"title"
#define ImageKey    @"image"
#define BackgroundColorKey   @"backgroundColor"
#define TitleColorKey   @"titleColor"

@interface YcoreButton ()

@property (nonatomic,strong) UIImageView *yc_imageView;

@property (nonatomic,strong) UILabel *yc_label;

@property (nonatomic,assign) CGFloat currentMargin;

@property (nonatomic,assign) CGSize currentImageSize;

@property (nonatomic,strong) NSMutableDictionary *attributes;

@end

@implementation YcoreButton

-(instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if  (self)
    {
        [self initiation];
    }
    return self;
}


#pragma mark ————— 初始化 —————
-(void)initiation
{
    _imageSize = CGSizeZero;
    _margin = 10;
    _glw_font = [UIFont systemFontOfSize:10];
    _layoutType = YcoreButtonContentLayoutTypeLeftImage;
    _aligmentType = YcoreButtonContentAligmentTypeLeft;
    _attributes = [NSMutableDictionary dictionary];
}

#pragma mark ————— setter —————
-(void)setLayoutType:(YcoreButtonContentLayoutType)layoutType
{
    _layoutType = layoutType;
    [self layoutUI];
}

-(void)setAligmentType:(YcoreButtonContentAligmentType)aligmentType
{
    _aligmentType = aligmentType;
    [self layoutUI];
}

-(void)setImageSize:(CGSize)imageSize
{
    _imageSize = imageSize;
    [self layoutUI];
}

-(void)setMargin:(CGFloat)margin
{
    _margin = margin;
    [self layoutUI];
}

-(void)setGlw_font:(UIFont *)glw_font
{
    _glw_font = glw_font;
    [self layoutUI];
}

- (void)setTitle:(nullable NSString *)title forState:(UIControlState)state
{
    [self setValue:title forKey:TitleKey withState:state];
    if (state == UIControlStateNormal  && ![self getValueForKey:TitleKey withState:UIControlStateSelected]) {
        [self setValue:title forKey:TitleKey withState:UIControlStateSelected];
    }
    [self layoutUI];
}
- (void)setTitleColor:(nullable UIColor *)color forState:(UIControlState)state
{
    [self setValue:color forKey:TitleColorKey withState:state];
    if (state == UIControlStateNormal && ![self getValueForKey:TitleColorKey withState:UIControlStateSelected]) {
        [self setValue:color forKey:TitleColorKey withState:UIControlStateSelected];
    }
    [self layoutUI];
}
- (void)setImage:(nullable UIImage *)image forState:(UIControlState)state
{
    [self setValue:image forKey:ImageKey withState:state];
    [self layoutUI];
}
- (void)setBackgroundColor:(UIColor *)backgroundColor forState:(UIControlState)state
{
    [self setValue:backgroundColor forKey:BackgroundColorKey withState:state];
    if (state == UIControlStateNormal) {
        [self setValue:backgroundColor forKey:BackgroundColorKey withState:UIControlStateSelected];
    }
    [self layoutUI];
}



#pragma mark ————— 懒加载 —————
-(UIImageView *)yc_imageView
{
    if  (!_yc_imageView)
    {
        _yc_imageView = [[UIImageView alloc] init];
        _yc_imageView.contentMode = UIViewContentModeScaleAspectFit;
        [self addSubview:_yc_imageView];
    }
    return _yc_imageView;
}

-(UILabel *)yc_label
{
    if (!_yc_label)
    {
        _yc_label = [[UILabel alloc] init];
        [self addSubview:_yc_label];
    }
    return _yc_label;
}

-(CGFloat)contentWidth
{
    NSString *title = @"";
    if ([self getValueForKey:TitleKey withState:self.state]) {
        title = [self getValueForKey:TitleKey withState:self.state];
    }
    CGFloat width = [title boundingRectWithSize:CGSizeMake(MAXFLOAT, MAXFLOAT) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName : self.glw_font} context:nil].size.width;
    switch (self.layoutType) {
        case YcoreButtonContentLayoutTypeTopImage:
        case YcoreButtonContentLayoutTypeBottomImage:
            width = self.imageSize.width > width ? self.imageSize.width : width;
            break;
            
        default:
            width = width + self.imageSize.width + width > 0 ? self.margin : 0;
            break;
    }
    return ceil(width);
}

#pragma mark ————— UI布局 —————
- (void)layoutUI
{
    [self updateContentState];
    if (self.layoutType == YcoreButtonContentLayoutTypeTopImage)
    {
        if (self.aligmentType == YcoreButtonContentAligmentTypeRight)
        {
            [self.yc_imageView mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.top.equalTo(self.mas_top);
                make.right.equalTo(self.mas_right);
                make.size.mas_equalTo(self.currentImageSize);//.priorityMedium();
                make.left.greaterThanOrEqualTo(self.mas_left);
            }];
            [self.yc_label mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.top.equalTo(self.yc_imageView.mas_bottom).offset(self.currentMargin);
                make.right.equalTo(self.mas_right);
                make.left.greaterThanOrEqualTo(self.mas_left);
            }];
        }
        else if (self.aligmentType == YcoreButtonContentAligmentTypeLeft)
        {
            [self.yc_imageView mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.top.equalTo(self.mas_top);
                make.left.equalTo(self.mas_left);
                make.size.mas_equalTo(self.currentImageSize);//.priorityMedium();
                make.right.lessThanOrEqualTo(self.mas_right);
            }];
            [self.yc_label mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.top.equalTo(self.yc_imageView.mas_bottom).offset(self.currentMargin);
                make.left.equalTo(self.mas_left);
                make.right.lessThanOrEqualTo(self.mas_right);
            }];
        }
        else
        {
            [self.yc_imageView mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.bottom.equalTo(self.yc_label.mas_top).offset(-self.currentMargin);
                make.centerX.equalTo(self.mas_centerX);
                make.size.mas_equalTo(self.currentImageSize);//.priorityMedium();
                make.left.greaterThanOrEqualTo(self.mas_left);
            }];
            [self.yc_label mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.centerY.equalTo(self.mas_centerY).offset((self.currentMargin + self.currentImageSize.height)/2.0);
                make.centerX.equalTo(self.mas_centerX);
                make.left.greaterThanOrEqualTo(self.mas_left);
            }];
        }
    }
    else if (self.layoutType == YcoreButtonContentLayoutTypeLeftImage)
    {
        if (self.aligmentType == YcoreButtonContentAligmentTypeRight)
        {
            [self.yc_label mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.right.equalTo(self.mas_right);
                make.centerY.equalTo(self.mas_centerY);
                make.height.lessThanOrEqualTo(self).priorityMedium();
            }];
            
            [self.yc_imageView mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.right.equalTo(self.yc_label.mas_left).offset(-self.currentMargin).priorityMedium();
                make.centerY.equalTo(self.mas_centerY);
                make.size.mas_equalTo(self.currentImageSize);
                make.left.equalTo(self.mas_left);
                make.height.lessThanOrEqualTo(self).priorityMedium();
            }];
        }
        else if (self.aligmentType == YcoreButtonContentAligmentTypeLeft)
        {
            [self.yc_label mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.left.equalTo(self.yc_imageView.mas_right).offset(self.currentMargin);
                make.centerY.equalTo(self.mas_centerY);
                make.right.equalTo(self.mas_right);
                make.height.lessThanOrEqualTo(self).priorityMedium();
            }];
            
            [self.yc_imageView mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.left.equalTo(self.mas_left);
                make.centerY.equalTo(self.mas_centerY);
                make.size.mas_equalTo(self.currentImageSize);
                make.height.lessThanOrEqualTo(self).priorityMedium();
            }];
        }
        else
        {
            [self.yc_imageView mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.size.mas_equalTo(self.currentImageSize);//.priorityMedium();
                make.centerY.equalTo(self.mas_centerY);
                make.right.equalTo(self.yc_label.mas_left).offset(-self.currentMargin);
                make.left.greaterThanOrEqualTo(self.mas_left);
                make.height.lessThanOrEqualTo(self).priorityMedium();
            }];
            [self.yc_label mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.centerY.equalTo(self.mas_centerY);
                make.centerX.equalTo(self.mas_centerX).offset((self.currentMargin + self.currentImageSize.width)/2.0);
                make.right.lessThanOrEqualTo(self.mas_right);
                make.height.lessThanOrEqualTo(self).priorityMedium();
            }];
        }
    }
    else if (self.layoutType == YcoreButtonContentLayoutTypeBottomImage)
    {
        if (self.aligmentType == YcoreButtonContentAligmentTypeRight)
        {
            [self.yc_imageView mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.bottom.equalTo(self.mas_bottom);
                make.right.equalTo(self.mas_right);
                make.size.mas_equalTo(self.currentImageSize);//.priorityMedium();
                make.left.greaterThanOrEqualTo(self.mas_left);
            }];
            [self.yc_label mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.bottom.equalTo(self.yc_imageView.mas_top).offset(-self.currentMargin);
                make.right.equalTo(self.mas_right);
            }];
        }
        else if (self.aligmentType == YcoreButtonContentAligmentTypeLeft)
        {
            [self.yc_imageView mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.bottom.equalTo(self.mas_bottom);
                make.left.equalTo(self.mas_left);
                make.size.mas_equalTo(self.currentImageSize);//.priorityMedium();
                make.right.lessThanOrEqualTo(self.mas_right);
            }];
            [self.yc_label mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.bottom.equalTo(self.yc_imageView.mas_top).offset(-self.currentMargin);
                make.left.equalTo(self.mas_left);
                make.right.lessThanOrEqualTo(self.mas_right);
            }];
        }
        else
        {
            [self.yc_imageView mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.bottom.equalTo(self.mas_bottom);
                make.centerX.equalTo(self.mas_centerX);
                make.size.mas_equalTo(self.currentImageSize);//.priorityMedium();
                make.left.greaterThanOrEqualTo(self.mas_left);
            }];
            [self.yc_label mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.bottom.equalTo(self.yc_imageView.mas_top).offset(-self.currentMargin);
                make.centerX.equalTo(self.mas_centerX);
                make.left.greaterThanOrEqualTo(self.mas_left);
            }];
        }
    }
    //图在右
    else
    {
        if (self.aligmentType == YcoreButtonContentAligmentTypeRight)
        {
            [self.yc_label mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.right.equalTo(self.yc_imageView.mas_left).offset(-self.currentMargin);
                make.centerY.equalTo(self.mas_centerY);
                make.top.equalTo(self.mas_top);
                make.left.equalTo(self.mas_left);
            }];
            
            [self.yc_imageView mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.right.equalTo(self.mas_right);
                make.centerY.equalTo(self.mas_centerY);
                make.size.mas_equalTo(self.currentImageSize);//.priorityMedium();
//                make.left.greaterThanOrEqualTo(self.mas_left);
            }];
        }
        else if (self.aligmentType == YcoreButtonContentAligmentTypeLeft)
        {
            [self.yc_label mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.left.equalTo(self.mas_left);
                make.centerY.equalTo(self.mas_centerY);
            }];
            
            [self.yc_imageView mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.left.equalTo(self.yc_label.mas_right).offset(self.currentMargin);
                make.centerY.equalTo(self.mas_centerY);
                make.size.mas_equalTo(self.currentImageSize);//.priorityMedium();
                make.right.lessThanOrEqualTo(self.mas_right);
                
            }];
        }
        else
        {
            [self.yc_imageView mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.size.mas_equalTo(self.currentImageSize);//.priorityMedium();
                make.centerY.equalTo(self.mas_centerY);
                make.left.equalTo(self.yc_label.mas_right).offset(self.currentMargin);
                make.right.lessThanOrEqualTo(self.mas_right);
            }];
            [self.yc_label mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.centerY.equalTo(self.mas_centerY);
                make.centerX.equalTo(self.mas_centerX).offset(-(self.currentMargin + self.currentImageSize.width)/2.0);
            }];
        }
    }
    
    switch (self.aligmentType) {
        case YcoreButtonContentAligmentTypeLeft:
            self.yc_label.textAlignment = NSTextAlignmentLeft;
            break;
        case YcoreButtonContentAligmentTypeRight:
            self.yc_label.textAlignment = NSTextAlignmentRight;
            break;
        case YcoreButtonContentAligmentTypeCenter:
            self.yc_label.textAlignment = NSTextAlignmentCenter;
            break;
            
        default:
            break;
    }
    
    [self.yc_label updateConstraints];
    [self.yc_imageView updateConstraints];
}

#pragma mark ————— 重写父类方法 —————
-(void)setSelected:(BOOL)selected
{
    [super setSelected:selected];
    [self layoutUI];
}

- (void)setHighlighted:(BOOL)highlighted {
    [super setHighlighted:highlighted];
    [self layoutUI];
}

-(void)updateContentState
{
    //字体大小
    self.yc_label.font = self.glw_font;
    //字体颜色
    if ([self getValueForKey:TitleColorKey withState:self.state]) {
        self.yc_label.textColor = [self getValueForKey:TitleColorKey withState:self.state];
    }
    //文字
    if ([self getValueForKey:TitleKey withState:self.state]) {
        self.yc_label.text = [self getValueForKey:TitleKey withState:self.state];
    }
    //背景色
    if ([self getValueForKey:BackgroundColorKey withState:self.state]) {
        self.backgroundColor = [self getValueForKey:BackgroundColorKey withState:self.state];
    }
    
    //只有图片与文字同时存在，间距才生效
    if ([self getValueForKey:ImageKey withState:self.state] && [self getValueForKey:TitleKey withState:self.state]) {
        self.currentMargin = self.margin;
    }
    else
    {
        self.currentMargin = 0;
    }
    //图片
    if ([self getValueForKey:ImageKey withState:self.state]) {
        self.yc_imageView.image = [self getValueForKey:ImageKey withState:self.state];
        self.yc_imageView.hidden = NO;
        self.currentImageSize = self.imageSize;
    }
    else
    {
        self.yc_imageView.hidden = YES;
        self.currentMargin = 0;
        self.currentImageSize = CGSizeZero;
    }
}

-(void)setValue:(id)value forKey:(NSString *)key withState:(UIControlState)state
{
    key = [NSString stringWithFormat:@"%@%lu", key, (unsigned long)state];
    if (value == nil || key == nil) {
        [self.attributes removeObjectForKey:key];
        return;
    }
    [self.attributes setObject:value forKey:key];
}

-(id)getValueForKey:(NSString *)key withState:(UIControlState)state
{
    //判断state是否包含selectedstate，如果包含执行选中状态
    if ((UIControlStateSelected & state)) {
        state = UIControlStateSelected;
    }
    else {
        state = UIControlStateNormal;
    }
    key = [NSString stringWithFormat:@"%@%lu", key, (unsigned long)state];
    return [self.attributes objectForKey:key];
}

@end
