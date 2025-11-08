//
//  UIView+YcoreAdd.m
//  YcoreRecordSDK
//
//  Created by glw on 2020/12/29.
//

#import "UIView+YcoreAdd.h"

@implementation UIView (YcoreAdd)

- (void)yc_layerToCircle {
    CGFloat radius = MIN(self.bounds.size.width, self.bounds.size.height)/2.0;
    self.layer.cornerRadius = radius;
    self.layer.masksToBounds = YES;
}

@end
