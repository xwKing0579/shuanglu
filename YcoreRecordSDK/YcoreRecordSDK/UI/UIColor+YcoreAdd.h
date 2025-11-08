//
//  UIColor+YcoreAdd.h
//  YcViewLib
//
//  Created by 顾龙威 on 2020/5/6.
//  Copyright © 2020 苟欣. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

///颜色
#define Ycore_RGB(r, g, b) [UIColor colorWithRed:(r)/255.f green:(g)/255.f blue:(b)/255.f alpha:1.f]
#define Ycore_RGBA(r, g, b, a) [UIColor colorWithRed:r/255.0 green:g/255.0 blue:b/255.0 alpha:a]
#define ycore_ColorHex(hex) [UIColor yc_colorWithHexString:(hex)]

@interface UIColor (YcoreAdd)

+(UIColor *)yc_colorWithHexString:(NSString *)hexString;

@end

NS_ASSUME_NONNULL_END
