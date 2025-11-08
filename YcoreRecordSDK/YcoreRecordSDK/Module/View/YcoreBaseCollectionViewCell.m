//
//  YcoreBaseCollectionViewCell.m
//  YcoreRecordSDK
//
//  Created by glw on 2020/12/29.
//

#import "YcoreBaseCollectionViewCell.h"

@implementation YcoreBaseCollectionViewCell

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self.contentView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self);
        }];
    }
    return self;
}

@end
