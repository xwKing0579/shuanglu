//
//  YcoreRecordTipListImageCollectionViewCell.m
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/12.
//

#import "YcoreRecordTipListImageCollectionViewCell.h"

@interface YcoreRecordTipListImageCollectionViewCell ()

@property (nonatomic,strong) UIImageView *imageView;

@end

@implementation YcoreRecordTipListImageCollectionViewCell

- (void)setModel:(YcoreRecordTipListImageCollectionViewCellModel *)model {
    if (![model isMemberOfClass:[YcoreRecordTipListImageCollectionViewCellModel class]]) {
        return;
    }
    self.imageView.image = model.image;
}

#pragma mark - 懒加载
- (UIImageView *)imageView {
    if (!_imageView) {
        _imageView = [[UIImageView alloc] init];
        _imageView.contentMode = UIViewContentModeScaleAspectFit;
        _imageView.layer.borderWidth = 1.0;
        _imageView.layer.borderColor = ycore_ColorHex(@"#C2C2C2").CGColor;
        [self.contentView addSubview:_imageView];
        [_imageView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(10);
            make.right.mas_equalTo(-10);
            make.top.and.bottom.equalTo(self.contentView);
        }];
    }
    return _imageView;
}

@end

@implementation YcoreRecordTipListImageCollectionViewCellModel

- (instancetype)init {
    self = [super init];
    if (self) {
        self.cellHeight = 60;
        self.cellReuseIdentifier = @"YcoreRecordTipListImageCollectionViewCell";
    }
    return self;
}

@end
