//
//  YcoreRecordTipListView.m
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/8.
//

#import "YcoreRecordTipListView.h"

@interface YcoreRecordTipListView ()<UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout>

@property (nonatomic,strong) UICollectionView *collectionView;

@end

@implementation YcoreRecordTipListView

- (void)setDataSource:(NSArray<YcoreRecordTipListBaseSectionHeaderViewModel *> *)dataSource {
    _dataSource = dataSource;
    
    Ycore_WeakSelf(self)
    [dataSource enumerateObjectsUsingBlock:^(YcoreRecordTipListBaseSectionHeaderViewModel * _Nonnull obj, NSUInteger section, BOOL * _Nonnull stop) {
        obj.width = self.bounds.size.width;
        if ([obj isKindOfClass:[YcoreRecordTipListTextSectionHeaderViewModel class]]) {
            [obj updateHeaderHeight];
        }
        [obj.cellModels enumerateObjectsUsingBlock:^(YcoreRecordTipListBaseCollectionViewCellModel * _Nonnull cellModel, NSUInteger item, BOOL * _Nonnull stop2) {
            cellModel.cellWidth = self.bounds.size.width;
            [cellModel updateCellHeight];
            
            // 话术播报文本高度发生变化
            if ([cellModel isKindOfClass:[YcoreRecordTipTextCollectionViewCellModel class]]) {
                YcoreRecordTipTextCollectionViewCellModel *tipTextCellModel = (YcoreRecordTipTextCollectionViewCellModel *)cellModel;
                tipTextCellModel.ttsHeightChangedBlock = ^(CGFloat textHeight) {
                    [weakself updateTTSOffset:textHeight atIndexPath:[NSIndexPath indexPathForItem:item inSection:section]];
                };
            }
        }];
    }];
    
}

- (void)reload {
    if (_collectionView) {
        [_collectionView removeFromSuperview];
        _collectionView = nil;
    }
    
    [self.collectionView reloadData];
    if (self.voiceContentPlayed)
        [self.collectionView scrollToItemAtIndexPath:[NSIndexPath indexPathForItem:self.dataSource.count inSection:0] atScrollPosition:UICollectionViewScrollPositionBottom animated:YES];
}

/** 根据已播报内容的高度，调整collectionView的偏移量，已实现自动滚动播报内容，保持在屏幕可见范围内 */
- (void)updateTTSOffset:(CGFloat)ttsHeight atIndexPath:(NSIndexPath *)indexPath {
    
    UICollectionViewCell *cell = [self.collectionView cellForItemAtIndexPath:indexPath];
    
    CGFloat y = [cell convertPoint:CGPointMake(0, ttsHeight) toView:self.collectionView].y;
    CGFloat offset_y = y - self.collectionView.frame.size.height * 1/2.0;
    offset_y = MAX(0, offset_y);
    offset_y = MIN(self.collectionView.contentSize.height - self.collectionView.frame.size.height, offset_y);
    CGPoint offset = CGPointMake(0, MAX(0, offset_y));
    
    [self.collectionView setContentOffset:offset];
    
}

- (YcoreRecordTipListBaseSectionHeaderViewModel *)getSectionModelAtSection:(NSInteger)section {
    if (Ycore_ValidArrayCountGreaterNum(self.dataSource, section)) {
        return self.dataSource[section];
    }
    return nil;
}

- (YcoreRecordTipListBaseCollectionViewCellModel *)getItemModelAtIndexPath:(NSIndexPath *)indexPath {
    YcoreRecordTipListBaseSectionHeaderViewModel *sectionModel = [self getSectionModelAtSection:indexPath.section];
    NSArray *array = sectionModel.cellModels;
    if (Ycore_ValidArrayCountGreaterNum(array, indexPath.item)) {
        YcoreRecordTipListBaseCollectionViewCellModel *model = array[indexPath.item];
        return model;
    }
    return nil;
}

#pragma mark - UICollectionViewDataSource
-(NSInteger)numberOfSectionsInCollectionView:(UICollectionView *)collectionView
{
    return self.dataSource.count;
}
-(NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section
{
    NSInteger number = 0;
    YcoreRecordTipListBaseSectionHeaderViewModel *sectionModel = [self getSectionModelAtSection:section];
    number = sectionModel.cellModels.count;
    return number;
}

-(UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath
{
    YcoreRecordTipListBaseCollectionViewCellModel *model = [self getItemModelAtIndexPath:indexPath];
    if (model) {
        YcoreRecordTipListBaseCollectionViewCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:model.cellReuseIdentifier forIndexPath:indexPath];
        [cell setModel:model];
        cell.backgroundColor = [UIColor whiteColor];
        return cell;
    }
    return nil;
}

- (UICollectionReusableView *)collectionView:(UICollectionView *)collectionView viewForSupplementaryElementOfKind:(NSString *)kind atIndexPath:(NSIndexPath *)indexPath {
    YcoreRecordTipListBaseSectionHeaderViewModel *sectionModel = [self getSectionModelAtSection:indexPath.section];
    if (sectionModel) {
        YcoreRecordTipListBaseSectionHeaderView *header = [collectionView dequeueReusableSupplementaryViewOfKind:kind withReuseIdentifier:sectionModel.reuseIdentifier forIndexPath:indexPath];
        [header setModel:sectionModel];
        return header;
    }
    return nil;
}

- (CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout sizeForItemAtIndexPath:(NSIndexPath *)indexPath {
    CGSize size = CGSizeZero;
    YcoreRecordTipListBaseCollectionViewCellModel *model = [self getItemModelAtIndexPath:indexPath];
    if (model) {
        size = CGSizeMake(model.cellWidth, model.cellHeight);
    }
    return size;
}

- (CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout referenceSizeForHeaderInSection:(NSInteger)section {
    CGSize size = CGSizeZero;
    YcoreRecordTipListBaseSectionHeaderViewModel *sectionModel = [self getSectionModelAtSection:section];
    if (sectionModel) {
        size = CGSizeMake(self.bounds.size.width, sectionModel.height);
    }
    return size;
}

#pragma mark - 懒加载
- (UICollectionView *)collectionView {
    if (!_collectionView) {
        UICollectionViewFlowLayout *layout = [[UICollectionViewFlowLayout alloc] init];
        layout.minimumLineSpacing = 10;
        _collectionView = [[UICollectionView alloc] initWithFrame:CGRectZero collectionViewLayout:layout];
        _collectionView.dataSource = self;
        _collectionView.delegate = self;
        _collectionView.backgroundColor = [UIColor clearColor];
        NSArray *cellClassNames = @[
                                    @"YcoreRecordTipTextCollectionViewCell",
                                    @"YcoreRecordSpeechRecognitionCollectionViewCell",
                                    @"YcoreRecordTipQrcodeSignCollectionViewCell",
                                    @"YcoreRecordTipDrawingBoardSignCollectionViewCell",
                                    @"YcoreRecordTipPDFCollectionViewCell",
                                    @"YcoreRecordTipListPureTextCollectionViewCell",
                                    @"YcoreRecordTipListImageCollectionViewCell",
                                    @"YcoreRecordTipListDrawingBoardCollectionViewCell",
                                    @"YcoreRecordTipListRejectCollectionViewCell",
                                    @"YcoreRecordTipListWebRiskAssessmentCollectionViewCell",
                                    @"YcoreRecordTipListWebSignCollectionViewCell",
                                    @"YcoreRecordIDCardRecognitionCollectionViewCell",
                                    @"YcoreFaceCheckRecognitionCollectionViewCell",
                                    @"YcoreRecordTipListFaceCheckResultCollectionViewCell",
                                    @"YcoreRecordSealRecognitionCollectionViewCell"
                                ];
        NSArray *headerClassNames = @[
                                    @"YcoreRecordTipListBaseSectionHeaderView",
                                    @"YcoreRecordTipListTextSectionHeaderView",
                                    @"YcoreRecordTipListSignSectionHeaderView",
                                    @"YcoreRecordTipListPopSignSectionHeaderView",
                                    @"YcoreRecordTipListMarkedWordCopySectionHeaderView"
                                    ];
        [cellClassNames enumerateObjectsUsingBlock:^(NSString *  _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
            [_collectionView registerClass:NSClassFromString(obj) forCellWithReuseIdentifier:obj];
        }];
        
        [headerClassNames enumerateObjectsUsingBlock:^(NSString * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
            [_collectionView registerClass:NSClassFromString(obj) forSupplementaryViewOfKind:UICollectionElementKindSectionHeader withReuseIdentifier:obj];
        }];
        
        [self addSubview:_collectionView];
        [_collectionView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self);
        }];
    }
    return _collectionView;
}
@end
