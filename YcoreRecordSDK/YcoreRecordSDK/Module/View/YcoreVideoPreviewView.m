//
//  YcoreVideoPreviewView.m
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/5.
//

#import "YcoreVideoPreviewView.h"
#import "YcoreTagLabel.h"
#import "YcoreUserManager.h"
@interface YcoreVideoPreviewView ()

@property (nonatomic,strong) YcoreTagLabel *faceNumLab;
@property (nonatomic,strong) UIView *pointView;
@property (nonatomic,strong) UILabel *durationLab;
@property (nonatomic,strong) YcoreTagLabel *addressLab;

@property (nonatomic,strong) UIStackView *leftBottomStackView;
@property (nonatomic,strong) YcoreTagLabel *roleLab;
@property (nonatomic,strong) YcoreNetworkStateView *networkView;

@property (nonatomic,strong) NSMutableArray<CAShapeLayer *> *faceLayers;

@property (nonatomic,strong) YcorePreviewAssistView *recognizeAssistView;

/** 闪烁动画的layer */
@property (nonatomic,strong) UIView *flashView;

@end

@implementation YcoreVideoPreviewView

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        _faceLayers = [NSMutableArray array];
        [self setupView];
    }
    return self;
}

- (void)setPreviewView:(YcoreVideoPreviewLayerView *)previewView {
    if (_previewView) {
        [_previewView removeFromSuperview];
        _previewView = nil;
    }
    
    _previewView = previewView;
    [self insertSubview:previewView atIndex:0];
    [previewView mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self);
    }];
}

- (void)setFaceRects:(NSArray<NSString *> *)faceRects {
    _faceRects = faceRects;
    [self updateFaceNum];
//    [self updateFaceLocationLayer];
}

- (void)setRole:(NSString *)role {
    _role = role;
    self.roleLab.text = role;
}

- (void)setDuration:(NSString *)duration {
    _duration =  duration;
    self.pointView.hidden = NO;
    self.durationLab.hidden = NO;
    self.durationLab.text = duration;
}

- (void)setLocationAddress:(NSString *)locationAddress {
    _locationAddress = locationAddress;
    dispatch_async(dispatch_get_main_queue(), ^{
        self.addressLab.text = locationAddress;
        self.addressLab.hidden = !Ycore_ValidString(locationAddress);
        self.addressLab.hidden = ![YcoreUserManager sharedInstance].isShowAddress;
    });
}

- (void)setHiddenFaceNumberLab:(BOOL)hiddenFaceNumberLab {
    _hiddenFaceNumberLab = hiddenFaceNumberLab;
    self.faceNumLab.hidden = hiddenFaceNumberLab;
    if (hiddenFaceNumberLab)
        self.flashView.hidden = YES;
    else
        [self updateFaceNum];
    if (hiddenFaceNumberLab) [self clearFaceLocationLayer];
}

- (void)setHiddenRecognizeAssistView:(BOOL)hiddenRecognizeAssistView {
    _hiddenRecognizeAssistView = hiddenRecognizeAssistView;
    self.recognizeAssistView.hidden = hiddenRecognizeAssistView;
}

- (void)setRecognizeAssistViewType:(YcorePreviewAssistViewType)recognizeAssistViewType {
    _recognizeAssistViewType = recognizeAssistViewType;
    self.recognizeAssistView.type = recognizeAssistViewType;
}

- (void)setNetworkState:(YcoreNetPingState)networkState {
    self.networkView.hidden = NO;
    self.networkView.networkState = networkState;
}

#pragma mark — Private

/** 更新人脸数量显示 */
- (void)updateFaceNum {
    NSString *title = @"同框";
    if (self.isRTC) {
        title = self.isRemote ? @"远端" : @"本地";
    }
    
    NSInteger faceNum = self.faceRects.count;
    BOOL isRequire = faceNum >= self.requireFaceNum && faceNum > 0;// 人脸数量是否满足要求
    
    self.faceNumLab.hidden = NO;
    self.faceNumLab.text = [NSString stringWithFormat:@"%@%ld人", title, faceNum];
    self.faceNumLab.tintColor = isRequire ? ycore_ColorHex(@"#05AE61") : ycore_ColorHex(@"#D31146");
    self.flashView.hidden = isRequire;
//    NSLog(@"updateFaceNum %ld,  %ld, hidden == %ld", faceNum, self.requireFaceNum, self.flashView.hidden);
}

/** 更新人脸框 */
- (void)updateFaceLocationLayer {
    [self clearFaceLocationLayer];
    for (NSString *rectString in _faceRects) {
        CGRect rect = CGRectFromString(rectString);
        if (!CGRectEqualToRect(rect, CGRectZero)) {
            CAShapeLayer *layer = [self createShapeLayerWithRect:rect];
            [_faceLayers addObject:layer];
            [self.layer addSublayer:layer];
        }
    }
}

- (void)clearFaceLocationLayer {
    for (CAShapeLayer *layer in _faceLayers) {
        [layer removeFromSuperlayer];
    }
    [_faceLayers removeAllObjects];
}

-(CAShapeLayer *)createShapeLayerWithRect:(CGRect)rect {
    CAShapeLayer *rectLayer = [[CAShapeLayer alloc] init];
    rectLayer.strokeColor = [UIColor redColor].CGColor;
    rectLayer.fillColor = [UIColor clearColor].CGColor;
    rectLayer.path = [UIBezierPath bezierPathWithRect:CGRectMake(0, 0, rect.size.width, rect.size.height)].CGPath;
    rectLayer.frame = rect;
    return rectLayer;
}

/** 开启人脸不满足条件的提示动画 */
- (void)startAnimation {
    CABasicAnimation *animation = [CABasicAnimation animationWithKeyPath:@"opacity"];
    animation.fromValue = [NSNumber numberWithFloat:1.0f];
    animation.toValue = [NSNumber numberWithFloat:0.0f];
    animation.duration = 1.f;//动画时长
    animation.repeatCount = MAXFLOAT;
    animation.autoreverses = YES;
    animation.removedOnCompletion = NO;//是否在完成时移除
    animation.fillMode = kCAFillModeForwards;//动画结束后是否保持状态
    [self.flashView.layer addAnimation:animation forKey:@"animation"];
}

- (void)stopAnimation {
    [self.flashView.layer removeAnimationForKey:@"animation"];
}

- (void)layoutSubviews{
    [super layoutSubviews];
    [self.pointView yc_layerToCircle];
    [self.recognizeAssistView reload];
}

#pragma mark — 初始化页面
- (void)setupView
{
    
    [self updateFaceNum];
    self.faceNumLab.hidden = YES;
    [self.faceNumLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(4);
        make.left.mas_equalTo(3);
    }];
    
    [self.addressLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.and.bottom.equalTo(self);
    }];
    
    [self.leftBottomStackView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.bottom.equalTo(self);
    }];
    
    [self.networkView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(self.leftBottomStackView.spacing);
        make.height.width.equalTo(self.roleLab.mas_height).multipliedBy(0.5);
    }];
    
    [self.durationLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.faceNumLab);
        make.width.mas_equalTo(self.durationLab.font.lineHeight * 4);
        make.right.mas_equalTo(0);
    }];
    
    [self.pointView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.faceNumLab);
        make.width.and.height.mas_equalTo(5);
        make.right.equalTo(self.durationLab.mas_left).offset(-3);
    }];
    
    [self bringSubviewToFront:_recognizeAssistView];
    [self.recognizeAssistView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self);
    }];
    
    [self bringSubviewToFront:self.flashView];
    [self.flashView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self);
    }];
    
    [self startAnimation];
    [self updateFaceNum];
    self.faceNumLab.hidden = YES;
    self.flashView.hidden = YES;
}

#pragma mark - 懒加载

- (YcoreTagLabel *)faceNumLab {
    if (!_faceNumLab) {
        _faceNumLab = [[YcoreTagLabel alloc] init];
        _faceNumLab.hidden = YES;
        _faceNumLab.textColor = [UIColor whiteColor];
        _faceNumLab.font = [YcoreFont systemFontOfSize:14];
        
        UIImage *image = [[YcoreResourcesBundleUtil sharedInstance] imageNamed:@"ycore_face_number_bg"];
        NSInteger leftCapWidth = image.size.width * 0.5;
        NSInteger topCapHeight = image.size.height * 0.5;
        image = [image stretchableImageWithLeftCapWidth:leftCapWidth topCapHeight:topCapHeight];
        image = [image imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
        _faceNumLab.bgImageView.image = image;
        [self addSubview:_faceNumLab];
    }
    return _faceNumLab;
}

- (UIView *)pointView {
    if (!_pointView) {
        _pointView = [[UIView alloc] init];
        _pointView.hidden = YES;
        _pointView.backgroundColor = Ycore_MainColor;
        [self addSubview:_pointView];
    }
    return _pointView;
}

- (UILabel *)durationLab {
    if (!_durationLab) {
        _durationLab = [[UILabel alloc] init];
        _durationLab.hidden = YES;
        _durationLab.font = [YcoreFont systemFontOfSize:12];
        _durationLab.textColor = [UIColor whiteColor];
        [self addSubview:_durationLab];
    }
    return _durationLab;
}

- (YcoreTagLabel *)addressLab {
    if (!_addressLab) {
        _addressLab = [[YcoreTagLabel alloc] init];
        _addressLab.numberOfLines = 0;
        _addressLab.userInteractionEnabled = NO;
        _addressLab.font = [YcoreFont systemFontOfSize:10];
        _addressLab.textColor = [UIColor whiteColor];
        _addressLab.textAlignment = NSTextAlignmentRight;
        _addressLab.bgImageView.backgroundColor = Ycore_MainColor;
        _addressLab.bgImageView.alpha = 0.5;
        _addressLab.layer.cornerRadius = 5;
        _addressLab.layer.masksToBounds = YES;
        _addressLab.hidden = YES;
        [self addSubview:_addressLab];
    }
    return _addressLab;
}

- (UIStackView *)leftBottomStackView {
    if (!_leftBottomStackView) {
        _leftBottomStackView = [[UIStackView alloc] initWithArrangedSubviews:@[self.networkView, self.roleLab]];
        _leftBottomStackView.spacing = 5;
        _leftBottomStackView.alignment = UIStackViewAlignmentCenter;
        _leftBottomStackView.distribution = UIStackViewDistributionFillProportionally;
        [self addSubview:_leftBottomStackView];
    }
    return _leftBottomStackView;
}

- (YcoreTagLabel *)roleLab {
    if (!_roleLab) {
        _roleLab = [[YcoreTagLabel alloc] init];
        _roleLab.font = [YcoreFont systemFontOfSize:10];
        _roleLab.textColor = [UIColor whiteColor];
        _roleLab.bgImageView.backgroundColor = [UIColor blackColor];
        _roleLab.bgImageView.alpha = 0.5;
        _roleLab.layer.cornerRadius = 5;
        _roleLab.layer.masksToBounds = YES;
    }
    return _roleLab;
}

- (YcoreNetworkStateView *)networkView {
    if (!_networkView) {
        _networkView = [[YcoreNetworkStateView alloc] init];
        _networkView.hidden = YES;
    }
    return _networkView;
}

- (YcorePreviewAssistView *)recognizeAssistView {
    if (!_recognizeAssistView) {
        _recognizeAssistView = [[YcorePreviewAssistView alloc] init];
        _recognizeAssistView.hidden = YES;
        _recognizeAssistView.userInteractionEnabled = NO;
        [self addSubview:_recognizeAssistView];
    }
    return _recognizeAssistView;
}

- (UIView *)flashView {
    if (!_flashView) {
        _flashView = [[UIView alloc] init];
        _flashView.layer.borderColor = [UIColor redColor].CGColor;
        _flashView.layer.borderWidth = 10;
        [self addSubview:_flashView];
    }
    return _flashView;
}

@end

#pragma mark —---------------------------------------------- 识别辅助view
@interface YcorePreviewAssistView ()

@property (nonatomic,strong) YcoreHollowAssistView *hollowView;
@property (nonatomic,strong) YcoreLayerAssistView *layerView;
@property (nonatomic,assign) UIEdgeInsets hollowInsets;

@end

@implementation YcorePreviewAssistView
- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self setupView];
    }
    return self;
}

- (void)setType:(YcorePreviewAssistViewType)type {
    _type = type;
    _hollowView.type = type;
    _layerView.type = type;
    
    [self setupView];
}

- (void)reload {
    [self setupView];
}

#pragma mark — Private
- (void)updateHollowInsets {
    CGFloat top = Ycore_Height(20);
    CGFloat left = Ycore_Height(20);
    if (self.type == YcorePreviewAssistViewType_Circle) {
        CGFloat layerHeight = self.frame.size.height/2.0;
        CGFloat layerWidth = self.frame.size.width/2.0;
        CGFloat length = MAX(layerWidth, layerHeight);
        top = (self.frame.size.height - length)/2.0;
        left = (self.frame.size.width - length)/2.0;
    }
    _hollowInsets = UIEdgeInsetsMake(top, left, top, left);
}

#pragma mark — 初始化页面
- (void)setupView
{
    [self updateHollowInsets];
    self.hollowView.hollowInsets = self.hollowInsets;
    [self.hollowView mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self);
    }];
    
    [self.layerView mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self).insets(self.hollowInsets);
    }];
    
    [self.hollowView setNeedsDisplay];
    [self.layerView setNeedsDisplay];
}

#pragma mark - 懒加载
- (YcoreHollowAssistView *)hollowView {
    if (!_hollowView) {
        _hollowView = [[YcoreHollowAssistView alloc] init];
        _hollowView.hollowInsets = _hollowInsets;
        [self addSubview:_hollowView];
    }
    return _hollowView;
}

- (YcoreLayerAssistView *)layerView {
    if (!_layerView) {
        _layerView = [[YcoreLayerAssistView alloc] init];
        _layerView.layerColor = Ycore_MainColor;
        [self addSubview:_layerView];
    }
    return _layerView;
}
@end

#pragma mark —---------------------------------------------- 镂空view
@interface YcoreHollowAssistView ()

@property (nonatomic,strong) CAShapeLayer *hollowLayer;

@end
@implementation YcoreHollowAssistView

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.backgroundColor = [UIColor grayColor];
        self.alpha = 0.8;
    }
    return self;
}

- (void)drawRect:(CGRect)rect {
    if (_hollowLayer == nil) {
        _hollowLayer = [CAShapeLayer layer];
    }
    CGFloat x = self.hollowInsets.left;
    CGFloat y = self.hollowInsets.top;
    CGFloat width = rect.size.width - self.hollowInsets.left - self.hollowInsets.right;
    CGFloat height = rect.size.height - self.hollowInsets.top - self.hollowInsets.bottom;
    
    CGRect hollowRect = CGRectMake(x, y, width, height);
    UIBezierPath *bgPath = [UIBezierPath bezierPathWithRect:rect];
    
    UIBezierPath *clearPath = [[UIBezierPath bezierPathWithRect:hollowRect] bezierPathByReversingPath];
    switch (self.type) {
        case YcorePreviewAssistViewType_Circle:
            clearPath = [[UIBezierPath bezierPathWithOvalInRect:hollowRect] bezierPathByReversingPath];
            break;
            
        default:
            break;
    }
    [bgPath appendPath:clearPath];
    _hollowLayer.path = bgPath.CGPath;
    self.layer.mask = _hollowLayer;
}


@end

#pragma mark —---------------------------------------------- 边框view
@interface YcoreLayerAssistView ()

@property (nonatomic,strong) CAShapeLayer *shapeLayer;

@end

@implementation YcoreLayerAssistView

- (void)drawRect:(CGRect)rect {
    if(!_shapeLayer){
        _shapeLayer = [CAShapeLayer layer];
        _shapeLayer.lineWidth = 2;
        _shapeLayer.fillColor = [UIColor clearColor].CGColor;
        _shapeLayer.strokeColor = self.layerColor.CGColor;
        _shapeLayer.lineJoin = kCALineJoinRound;
        [self.layer addSublayer:_shapeLayer];
    }

    CGFloat line_H = MIN(rect.size.width, rect.size.height)/5.0;
    CGFloat line_V = MIN(rect.size.width, rect.size.height)/5.0;

    UIBezierPath *path = [[UIBezierPath alloc] init];
    if (self.type == YcorePreviewAssistViewType_Rectangle) {
        [path moveToPoint:CGPointMake(0, 0)];
        [path addLineToPoint:CGPointMake(0, line_H)];
        [path moveToPoint:CGPointMake(0, 0)];
        [path addLineToPoint:CGPointMake(line_V, 0)];
        [path moveToPoint:CGPointMake(0, rect.size.height)];
        [path addLineToPoint:CGPointMake(0, rect.size.height - line_V)];
        [path moveToPoint:CGPointMake(0, rect.size.height)];
        [path addLineToPoint:CGPointMake(line_H,rect.size.height)];
        [path moveToPoint:CGPointMake(rect.size.width, 0)];
        [path addLineToPoint:CGPointMake(rect.size.width - line_H,0)];
        [path moveToPoint:CGPointMake(rect.size.width, 0)];
        [path addLineToPoint:CGPointMake(rect.size.width,line_V)];
        [path moveToPoint:CGPointMake(rect.size.width,rect.size.height)];
        [path addLineToPoint:CGPointMake(rect.size.width,rect.size.height - line_V)];
        [path moveToPoint:CGPointMake(rect.size.width,rect.size.height)];
        [path addLineToPoint:CGPointMake(rect.size.width - line_H,rect.size.height)];
    }
    else {
        path = [UIBezierPath bezierPathWithOvalInRect:rect];
    }
    _shapeLayer.path = path.CGPath;
}


@end
