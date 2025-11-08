//
//  YcoreRecordTipListBaseCollectionViewCell.m
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/8.
//

#import "YcoreRecordTipListBaseCollectionViewCell.h"

@implementation YcoreRecordTipListBaseCollectionViewCell

- (void)setModel:(YcoreRecordTipListBaseCollectionViewCellModel *)model {
    if (![model isMemberOfClass:[YcoreRecordTipListBaseCollectionViewCellModel class]]) {
        return;
    }
}

#pragma mark - 懒加载
- (YcoreBaseView *)centerView {
    if (!_centerView) {
        _centerView = [[YcoreBaseView alloc] init];
        _centerView.backgroundColor = ycore_ColorHex(@"#EEEEEE");
        [self.contentView addSubview:_centerView];
        
        [_centerView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(YcoreRecordTipListBaseCollectionViewCell_CenterView_Left);
            make.right.mas_equalTo(-YcoreRecordTipListBaseCollectionViewCell_CenterView_Right);
            make.height.and.centerY.equalTo(self.contentView);
        }];
    }
    return _centerView;
}

@end

@implementation YcoreRecordTipListBaseCollectionViewCellModel

- (instancetype)init {
    self = [super init];
    if (self) {
        _cellWidth = 0;
        _cellHeight = Ycore_Height(36);
        _cellReuseIdentifier = NSStringFromClass([YcoreRecordTipListBaseCollectionViewCell class]);
    }
    return self;
}

- (void)updateCellHeight {
    
}

- (CGFloat)centerViewWidth {
    return self.cellWidth - YcoreRecordTipListBaseCollectionViewCell_CenterView_Left - YcoreRecordTipListBaseCollectionViewCell_CenterView_Right;
}

@end
