//
//  YcoreButton.h
//  YcViewLib
//
//  Created by 顾龙威 on 2020/3/5.
//  Copyright © 2020 苟欣. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

/*自定义button内容（图片与文字）布局的方式*/
typedef NS_ENUM(NSInteger, YcoreButtonContentLayoutType)
{
    YcoreButtonContentLayoutTypeLeftImage,//左图标，右文字
    YcoreButtonContentLayoutTypeTopImage,//上图标，下文字
    YcoreButtonContentLayoutTypeRightImage,//右图标，左文字
    YcoreButtonContentLayoutTypeBottomImage//下图标,上文字
};

typedef NS_ENUM(NSInteger, YcoreButtonContentAligmentType)
{
    YcoreButtonContentAligmentTypeCenter,//子视图居中显示
    YcoreButtonContentAligmentTypeLeft,
    YcoreButtonContentAligmentTypeRight
};

@interface YcoreButton : UIButton

@property (nonatomic,assign) YcoreButtonContentLayoutType layoutType;

@property (nonatomic,assign) YcoreButtonContentAligmentType aligmentType;

@property (nonatomic,assign) CGSize imageSize;

@property (nonatomic,assign) CGFloat margin;

@property (nonatomic,strong) UIFont *glw_font;

@property (nonatomic,strong, readonly) UIImageView *yc_imageView;

@property (nonatomic,strong, readonly) UILabel *yc_label;

- (void)setTitle:(nullable NSString *)title forState:(UIControlState)state;
- (void)setTitleColor:(nullable UIColor *)color forState:(UIControlState)state;
- (void)setImage:(nullable UIImage *)image forState:(UIControlState)state;
-(void)setBackgroundColor:(UIColor *)backgroundColor forState:(UIControlState)state;

//在属性确定下，逻辑上的宽度
-(CGFloat)contentWidth;


@end

NS_ASSUME_NONNULL_END
