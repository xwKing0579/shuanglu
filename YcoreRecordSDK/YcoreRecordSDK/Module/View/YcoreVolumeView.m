//
//  YcoreVolumeView.m
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/23.
//

#import "YcoreVolumeView.h"

@interface YcoreVolumeView ()

@property (nonatomic,strong) CAGradientLayer *progressLayer;

@end

@implementation YcoreVolumeView

- (void)setVolumeValue:(CGFloat)volumeValue {
    CGFloat width = self.frame.size.width * volumeValue;
    CGFloat height = self.frame.size.height;
    self.progressLayer.frame = CGRectMake(0, 0, width, height);
    self.progressLayer.cornerRadius = height/2.0;
}

#pragma mark - 懒加载
- (CAGradientLayer *)progressLayer {
    if (!_progressLayer) {
        _progressLayer = [[CAGradientLayer alloc] init];
        _progressLayer.colors = [NSArray arrayWithObjects:(id)[ycore_ColorHex(@"#339E33") CGColor], (id)[ycore_ColorHex(@"#33C733") CGColor], nil];
        _progressLayer.startPoint = CGPointMake(0, 0);
        _progressLayer.endPoint = CGPointMake(1, 0);
        [self.layer addSublayer:_progressLayer];
    }
    return _progressLayer;
}
@end
