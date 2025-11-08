//
//  YcoreDottedBorderView.m
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/11.
//

#import "YcoreDottedBorderView.h"

@interface YcoreDottedBorderView ()

@property (nonatomic,strong) CAShapeLayer *borderLayer;

@end

@implementation YcoreDottedBorderView

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        _dottedWidth = 2;
        _dottedMargin = 2;
        _dottedColor = ycore_ColorHex(@"#A3A3A3");
    }
    return self;
}

- (void)drawRect:(CGRect)rect {
    if (_borderLayer) {
        [_borderLayer removeFromSuperlayer];
    }
    
    _borderLayer = [CAShapeLayer layer];
    
    //虚线的颜色
    _borderLayer.strokeColor = self.dottedColor.CGColor;
    //填充的颜色
    _borderLayer.fillColor = [UIColor clearColor].CGColor;
    
    UIBezierPath *path = [UIBezierPath bezierPathWithRoundedRect:self.bounds cornerRadius:0];
    
    //设置路径
    _borderLayer.path = path.CGPath;
    
    _borderLayer.frame = self.bounds;
    //虚线的宽度
    _borderLayer.lineWidth = 1.f;
    
    
    //设置线条的样式
    //    border.lineCap = @"square";
    //虚线的间隔
    _borderLayer.lineDashPattern = @[@(self.dottedWidth), @(self.dottedMargin)];
    
//    self.layer.cornerRadius = 5.f;
    self.layer.masksToBounds = YES;
    
    [self.layer addSublayer:_borderLayer];
}

@end
