//
//  YcoreRecognitionCollectionViewCell.m
//  YcoreRecordSDK
//
//  Created by glw on 2021/3/17.
//

#import "YcoreRecognitionCollectionViewCell.h"
#import "YcoreResourcesBundleUtil.h"

@implementation YcoreRecognitionCollectionViewCell

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self setupView];
    }
    return self;
}

- (void)setModel:(YcoreRecognitionCollectionViewCellModel *)model {
    if (![model isKindOfClass:[YcoreRecognitionCollectionViewCellModel class]]) {
        return;
    }
    self.stateTextLab.text = [model text];
    [self updateRecognitionState:model.state];
    self.reRecognitionBlock = model.rerecognitionBlock;
}

- (void)reRecognitionBtnClicked {
    if (self.reRecognitionBlock) {
        self.reRecognitionBlock();
    }
}

- (void)updateRecognitionState:(YcoreRecognitionState)state {
    NSString *imageName = nil;
    UIColor *color = nil;
    self.stateImageView.hidden = YES;
    self.loadingImageView.hidden = YES;
    self.reRecognitionBtn.hidden = YES;
    switch (state) {
        case YcoreRecognitionStateDoing:
            imageName = @"ycore_asr_loding";
            color = ycore_ColorHex(@"#1296DB");
            self.loadingImageView.hidden = NO;
            [self.loadingImageView startAnimating];
            break;
        case YcoreRecognitionStateSuccess:
            imageName = @"ycore_detect_success";
            color = ycore_ColorHex(@"#36AA59");
            self.stateImageView.hidden = NO;
            break;
        case YcoreRecognitionStateFail:
            imageName = @"ycore_speech_recognition_fail";
            color = Ycore_MainColor;
            self.stateImageView.hidden = NO;
            self.reRecognitionBtn.hidden = NO;
            break;
            
        default:
            break;
    }
    self.stateTextLab.textColor = color;
    self.stateImageView.image = [[YcoreResourcesBundleUtil sharedInstance] imageNamed:imageName];
}

#pragma mark — 初始化页面
- (void)setupView
{
    
}

#pragma mark - 懒加载
- (UIImageView *)stateImageView{
    if (!_stateImageView) {
        _stateImageView = [[UIImageView alloc] init];
        _stateImageView.contentMode = UIViewContentModeScaleAspectFit;
        [self.centerView addSubview:_stateImageView];
    }
    return _stateImageView;
}

- (YcoreGifImageView *)loadingImageView {
    if (!_loadingImageView) {
        _loadingImageView = [[YcoreGifImageView alloc] init];
        _loadingImageView.contentMode = UIViewContentModeScaleAspectFit;
        [self.centerView addSubview:_loadingImageView];
    }
    return _loadingImageView;
}

- (UILabel *)stateTextLab {
    if (!_stateTextLab) {
        _stateTextLab = [[UILabel alloc] init];
        _stateTextLab.numberOfLines = 0;
        _stateTextLab.font = [YcoreFont systemFontOfSize:14];
        [self.centerView addSubview:_stateTextLab];
    }
    return _stateTextLab;
}

- (UIButton *)reRecognitionBtn {
    if (!_reRecognitionBtn) {
        _reRecognitionBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        _reRecognitionBtn.layer.cornerRadius = 5;
        _reRecognitionBtn.layer.borderColor = Ycore_MainColor.CGColor;
        _reRecognitionBtn.layer.borderWidth = 1.0;
        _reRecognitionBtn.titleLabel.font = [YcoreFont systemFontOfSize:14];
        [_reRecognitionBtn setTitle:@"重新识别" forState:UIControlStateNormal];
        [_reRecognitionBtn setTitleColor:Ycore_MainColor forState:UIControlStateNormal];
        [_reRecognitionBtn addTarget:self action:@selector(reRecognitionBtnClicked) forControlEvents:UIControlEventTouchUpInside];
        [self.centerView addSubview:_reRecognitionBtn];
    }
    return _reRecognitionBtn;
}
@end

@implementation YcoreRecognitionCollectionViewCellModel

- (NSString *)text {
    return nil;
}

@end
