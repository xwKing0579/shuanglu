//
//  YcoreRecordTipListBaseSectionHeaderView.m
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/12.
//

#import "YcoreRecordTipListBaseSectionHeaderView.h"

@implementation YcoreRecordTipListBaseSectionHeaderView

- (void)setModel:(YcoreRecordTipListBaseSectionHeaderViewModel *)model {
    if (![model isMemberOfClass:[YcoreRecordTipListBaseSectionHeaderViewModel class]]) {
        return;
    }
}

@end

@implementation YcoreRecordTipListBaseSectionHeaderViewModel

- (instancetype)init {
    self = [super init];
    if (self) {
        _height = 0;
        _reuseIdentifier = @"YcoreRecordTipListBaseSectionHeaderView";
    }
    return self;
}

- (void)updateHeaderHeight {
    
}

@end
