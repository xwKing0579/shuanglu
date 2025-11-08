//
//  YcoreRecordTipListFaceCheckResultCollectionViewCell.m
//  YcoreHzKit
//
//  Created by glw on 2021/5/12.
//  Copyright © 2021 Denny. All rights reserved.
//

#import "YcoreRecordTipListFaceCheckResultCollectionViewCell.h"

@implementation YcoreRecordTipListFaceCheckResultCollectionViewCell

- (void)setModel:(YcoreRecordTipListBaseCollectionViewCellModel *)model {
    [super setModel:model];
    self.loadingImageView.hidden = YES;
}

#pragma mark — 初始化页面
- (void)setupView
{
    self.centerView.backgroundColor = [UIColor whiteColor];
    [self.stateImageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.and.left.equalTo(self.centerView);
        make.height.and.width.mas_equalTo(Ycore_Height(25));
    }];
    
    [self.stateTextLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.and.right.equalTo(self.centerView);
        make.left.equalTo(self.stateImageView.mas_right).offset(Ycore_Height(5));
    }];
}

@end

@implementation YcoreRecordTipListFaceCheckResultCollectionViewCellModel

- (instancetype)init {
    self = [super init];
    if (self) {
        self.cellHeight = Ycore_Height(45);
        self.cellReuseIdentifier = @"YcoreRecordTipListFaceCheckResultCollectionViewCell";
    }
    return self;
}

- (NSString *)text {
    NSString *text = nil;
    switch (self.state) {
        case YcoreRecognitionStateDoing:
            text = @"认证中...";
            break;
        case YcoreRecognitionStateSuccess:
            text = @"认证通过";
            break;
        case YcoreRecognitionStateFail:
            text = self.errorMsg ?: @"认证失败";
            break;
            
        default:
            break;
    }
    return text;
}


@end
