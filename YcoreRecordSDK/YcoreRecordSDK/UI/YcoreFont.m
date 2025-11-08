//
//  [YcoreFont.m
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/12.
//

#import "YcoreFont.h"
#import "YcoreDeviceUtil.h"

@implementation YcoreFont

+ (YcoreFont *)systemFontOfSize:(CGFloat)fontSize {
    return [super systemFontOfSize:[self fitSize:fontSize]];
}

+ (YcoreFont *)boldSystemFontOfSize:(CGFloat)fontSize {
    return [super boldSystemFontOfSize:[self fitSize:fontSize]];
}

+ (CGFloat)fitSize:(CGFloat)fontSize {
    if ([YcoreDeviceUtil isPad]) {
        fontSize = fontSize + 6;
    }
    return fontSize;
}

@end
