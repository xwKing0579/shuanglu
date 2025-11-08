//
//  YcoreFaceCheckRecognitionCollectionViewCell.m
//  YcoreHzKit
//
//  Created by glw on 2021/5/6.
//  Copyright © 2021 Denny. All rights reserved.
//

#import "YcoreFaceCheckRecognitionCollectionViewCell.h"
#import "UIImage+YcoreAdd.h"

@implementation YcoreFaceCheckRecognitionCollectionViewCell

- (void)setModel:(YcoreFaceCheckRecognitionCollectionViewCellModel *)model {
    [super setModel:model];
    self.loadingImageView.hidden = YES;
    self.stateImageView.hidden = NO;
    self.stateTextLab.hidden = NO;
    self.reRecognitionBtn.hidden = NO;
    self.stateImageView.contentMode = UIViewContentModeScaleAspectFill;
    self.stateTextLab.textColor = [UIColor yc_colorWithHexString:@"#FF1296DB"];
    self.stateImageView.image = [[YcoreResourcesBundleUtil sharedInstance] imageNamed:@"ycore_default_portrait"];
    [self.reRecognitionBtn setTitle:@"采集" forState:UIControlStateNormal];
    
    if (model.state == YcoreRecognitionStateSuccess) {
        self.stateTextLab.textColor = [UIColor yc_colorWithHexString:@"#FF05AE61"];
        self.stateImageView.image = [UIImage yc_imageWithBase64String:model.faceImageBase64Str];
        [self.reRecognitionBtn setTitle:@"重新采集" forState:UIControlStateNormal];
    }
}

- (void)layoutSubviews {
    [self.centerView layoutIfNeeded];
    [self.stateImageView yc_layerToCircle];
}

#pragma mark — 初始化页面
- (void)setupView
{
    
    [self.stateImageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.centerView);
        make.left.mas_equalTo(9);
        make.top.mas_equalTo(9);
        make.width.equalTo(self.stateImageView.mas_height);
    }];
    
    [self.stateTextLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.stateImageView);
        make.left.equalTo(self.stateImageView.mas_right).offset(9);
    }];
    
    [self.reRecognitionBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.stateImageView);
        make.height.mas_equalTo(Ycore_Height(25));
        make.width.mas_equalTo(Ycore_Width(75));
        make.right.mas_equalTo(-15);
    }];
}

@end

@implementation YcoreFaceCheckRecognitionCollectionViewCellModel

- (instancetype)init {
    self = [super init];
    if (self) {
        self.cellReuseIdentifier = @"YcoreFaceCheckRecognitionCollectionViewCell";
        self.cellHeight = Ycore_Height(75);
    }
    return self;
}

- (NSString *)text {
    NSString *text = nil;
    switch (self.state) {
        case YcoreRecognitionStateNull:
            text = @"点击采集按钮，采集人像信息";
            break;
        case YcoreRecognitionStateDoing:
            text = @"采集中...";
            break;
        case YcoreRecognitionStateSuccess:
            text = @"采集成功";
            break;
        case YcoreRecognitionStateFail:
            text = @"采集失败";
            break;
            
        default:
            break;
    }
    return text;
}

@end
