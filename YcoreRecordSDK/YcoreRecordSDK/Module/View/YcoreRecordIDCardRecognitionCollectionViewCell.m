//
//  YcoreRecordIDCardRecognitionCollectionViewCell.m
//  YcoreRecordSDK
//
//  Created by glw on 2021/3/17.
//

#import "YcoreRecordIDCardRecognitionCollectionViewCell.h"

@interface YcoreRecordIDCardRecognitionCollectionViewCell ()

@property (nonatomic,strong) UILabel *resultLab;
@property (nonatomic,strong) UIView *line;

///未开始采集时的UI
@property (nonatomic,strong) UIImageView *defaultImageView;
@property (nonatomic,strong) UILabel *defaultLab;
@property (nonatomic,strong) UIButton *captureBtn;
/** 点击采集按钮回调 */
@property (nonatomic,copy) void(^captureBlock)(void);

@end

@implementation YcoreRecordIDCardRecognitionCollectionViewCell

- (void)setModel:(YcoreRecordIDCardRecognitionCollectionViewCellModel *)model {
    [super setModel:model];
    self.stateTextLab.text = [model text];
    
    switch (model.state) {
        case YcoreRecognitionStateNull:
            self.stateTextLab.hidden = YES;
            self.resultLab.hidden = YES;
            self.line.hidden = YES;
            self.stateImageView.hidden = YES;
            self.reRecognitionBtn.hidden = YES;
            
            self.defaultLab.hidden = NO;
            self.defaultImageView.hidden = NO;
            self.captureBtn.hidden = NO;
            break;
            
        default:
            self.stateTextLab.hidden = NO;
            self.resultLab.hidden = NO;
            self.line.hidden = NO;
            self.stateImageView.hidden = NO;
            self.reRecognitionBtn.hidden = model.state != YcoreRecognitionStateFail;
            
            self.defaultLab.hidden = YES;
            self.defaultImageView.hidden = YES;
            self.captureBtn.hidden = YES;
            break;
    }
    
    self.resultLab.text = model.result;
    
    self.captureBlock = model.captureBlock;
}

- (void)captureBtnClick {
    if (self.captureBlock) self.captureBlock();
}

#pragma mark — 初始化页面
- (void)setupView
{
    NSURL *url = [[YcoreResourcesBundleUtil sharedInstance] urlForResource:@"ycore_idcard_recognize_loading" withExtension:@"gif"];
    [self.loadingImageView loadGifWithUrl:url];
    self.stateTextLab.textAlignment = NSTextAlignmentCenter;
    self.stateTextLab.font = [YcoreFont systemFontOfSize:13];
    CGFloat stateImageAndTextMargin = 15;
    CGFloat stateTextHeight = self.stateTextLab.font.lineHeight;
    CGFloat stateImageCenterY_offset = (stateTextHeight + stateImageAndTextMargin)/2.0;
    
    [self.loadingImageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.stateImageView);
    }];
    
    [self.stateImageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.centerView.mas_centerY).offset(-stateImageCenterY_offset);
        make.width.and.height.mas_equalTo(Ycore_Height(35));
        make.centerX.equalTo(self.stateTextLab);
    }];
    
    [self.stateTextLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.stateImageView.mas_bottom).offset(stateImageAndTextMargin);
        make.left.mas_equalTo(15);
        make.width.mas_greaterThanOrEqualTo(Ycore_Width(100));
    }];
    
    [self.line mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.mas_equalTo(1);
        make.top.mas_equalTo(Ycore_Height(7));
        make.left.equalTo(self.stateTextLab.mas_right).offset(15);
        make.centerY.equalTo(self.centerView);
    }];
    
    [self.resultLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.bottom.equalTo(self.stateImageView);
        make.left.equalTo(self.line.mas_right).offset(Ycore_Width(20));
    }];
    
    [self.reRecognitionBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.resultLab);
        make.height.mas_equalTo(Ycore_Height(25));
        make.width.mas_equalTo(Ycore_Width(75));
        make.top.equalTo(self.resultLab.mas_bottom).offset(10);
    }];
    
    [self.defaultImageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(15);
        make.left.mas_equalTo(15);
        make.bottom.mas_equalTo(-15);
        make.width.equalTo(self.defaultImageView.mas_height).multipliedBy(1.5);
    }];
    
    [self.defaultLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.defaultImageView);
        make.left.equalTo(self.defaultImageView.mas_right).offset(15);
        make.right.equalTo(self.captureBtn.mas_left).offset(-15);
    }];
    
    [self.captureBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.mas_equalTo(-15);
        make.width.mas_equalTo(80);
        make.height.mas_equalTo(30);
        make.centerY.equalTo(self.defaultImageView);
    }];
}

#pragma mark - 懒加载
- (UILabel *)resultLab {
    if (!_resultLab) {
        _resultLab = [[UILabel alloc] init];
        _resultLab.textColor = Ycore_TextColor_Content;
        _resultLab.font = [YcoreFont boldSystemFontOfSize:16];
        _resultLab.text = @"姓名：\n\n身份证号：";
        _resultLab.numberOfLines = 0;
        [self.centerView addSubview:_resultLab];
    }
    return _resultLab;
}

- (UIView *)line {
    if (!_line) {
        _line = [[UIView alloc] init];
        _line.backgroundColor = Ycore_DivColor;
        [self.centerView addSubview:_line];
    }
    return _line;
}

- (UIImageView *)defaultImageView {
    if (!_defaultImageView) {
        _defaultImageView = [[UIImageView alloc] init];
        _defaultImageView.image = [[YcoreResourcesBundleUtil sharedInstance] imageNamed:@"ycore_idcard_recognize_default"];
        _defaultImageView.contentMode = UIViewContentModeScaleAspectFit;
        [self.centerView addSubview:_defaultImageView];
    }
    return _defaultImageView;
}

- (UILabel *)defaultLab {
    if (!_defaultLab) {
        _defaultLab = [[UILabel alloc] init];
        _defaultLab.font = [YcoreFont systemFontOfSize:13];
        _defaultLab.textColor = ycore_ColorHex(@"#0282D7");
        _defaultLab.numberOfLines = 0;
        [self.centerView addSubview:_defaultLab];
    }
    return _defaultLab;
}

- (UIButton *)captureBtn {
    if (!_captureBtn) {
        _captureBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        _captureBtn.titleLabel.font = [YcoreFont systemFontOfSize:13];
        [_captureBtn setTitle:@"采集" forState:UIControlStateNormal];
        [_captureBtn setTitleColor:Ycore_MainColor forState:UIControlStateNormal];
        [_captureBtn addTarget:self action:@selector(captureBtnClick) forControlEvents:UIControlEventTouchUpInside];
        _captureBtn.layer.borderColor = Ycore_MainColor.CGColor;
        _captureBtn.layer.borderWidth = 1;
        _captureBtn.layer.cornerRadius = 5;
        _captureBtn.layer.masksToBounds = YES;
        
        [self.centerView addSubview:_captureBtn];
    }
    return _captureBtn;
}

@end

@implementation YcoreRecordIDCardRecognitionCollectionViewCellModel

- (instancetype)init {
    self = [super init];
    if (self) {
        self.cellReuseIdentifier = @"YcoreRecordIDCardRecognitionCollectionViewCell";
        self.cellHeight = Ycore_Height(115);
    }
    return self;
}

- (void)setState:(YcoreRecognitionState)state {
    [super setState:state];
    switch (state) {
        case YcoreRecognitionStateNull:
            self.cellHeight = 100;
            break;
            
        default:
            self.cellHeight = Ycore_Height(115);
            break;
    }
}

- (NSString *)text {
    NSString *text = nil;
    
    NSString *pre = self.isFront ? @"身份证人像面" : @"身份证国徽面";
    
    switch (self.state) {
        case YcoreRecognitionStateDoing:
            text = [NSString stringWithFormat:@"%@识别中...", pre];
            break;
        case YcoreRecognitionStateSuccess:
            text = [NSString stringWithFormat:@"%@识别成功", pre];
            break;
        case YcoreRecognitionStateFail:
            text = [NSString stringWithFormat:@"未识别到%@", pre];
            break;
            
        default:
            break;
    }
    return text;
}

@end
