//
//  YcoreTransactionInfoCollectionViewCell.m
//  YcoreRecordSDK
//
//  Created by glw on 2022/11/2.
//

#import "YcoreTransactionInfoCollectionViewCell.h"

#import "YcoreTitleAndDetailLabel.h"

@interface YcoreTransactionInfoCollectionViewCell ()

@property (nonatomic,strong) UIView *bgView;

@end

@implementation YcoreTransactionInfoCollectionViewCell

- (void)loadWithDataSource:(NSArray<YcoreTransactionInfoItemModel *> *)dataSource {
    [self.bgView.subviews makeObjectsPerformSelector:@selector(removeFromSuperview)];
    
    UIView *preView = self.bgView;
    for (NSInteger i = 0; i < dataSource.count; i++) {
        YcoreTransactionInfoItemModel *model = dataSource[i];
        
        YcoreTitleAndDetailLabel *lab = [[YcoreTitleAndDetailLabel alloc] init];
        lab.titleLab.text = Ycore_SafeString(model.title);
        lab.titleLab.textColor = Ycore_TextColor_Title;
        lab.titleLab.textAlignment = NSTextAlignmentRight;
        lab.titleWidth = Ycore_ScreenWidth * 0.3;
        
        lab.detailLab.text = Ycore_SafeString(model.detail);
        lab.detailLab.textColor = Ycore_TextColor_Title;
        
        [self.bgView addSubview:lab];
        
        BOOL isFirst = i == 0;
        BOOL isLast = i == dataSource.count - 1;
        
        CGFloat margin_vertail = 10;
        
        [lab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(20);
            make.centerX.equalTo(self.bgView);
            if (isFirst)
                make.top.mas_equalTo(margin_vertail);
            else if (preView)
                make.top.equalTo(preView.mas_bottom).offset(margin_vertail);
        }];
        
        ///分割线
        UIView *divLine = [[UIView alloc] init];
        divLine.hidden = dataSource.count < 2;
        divLine.backgroundColor = Ycore_DivColor;
        [self.bgView addSubview:divLine];
        [divLine mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerX.equalTo(self.bgView);
            make.top.equalTo(lab.mas_bottom).offset(margin_vertail);
            make.height.mas_equalTo(1);
            make.left.equalTo(lab.mas_left).offset(10);
            if (isLast)
                make.bottom.mas_equalTo(divLine.hidden ? 0 : -margin_vertail);
        }];
        
        preView = divLine;
    }
}

#pragma mark - 懒加载
- (UIView *)bgView {
    if (!_bgView) {
        _bgView = [[UIView alloc] init];
        _bgView.backgroundColor = [UIColor whiteColor];
        _bgView.layer.cornerRadius = 15;
        _bgView.layer.masksToBounds = YES;
        [self.contentView addSubview:_bgView];
        [_bgView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self.contentView);
            make.width.mas_equalTo(Ycore_ScreenWidth - 40);
        }];
    }
    return _bgView;
}

@end

@implementation YcoreTransactionInfoItemModel

@end
