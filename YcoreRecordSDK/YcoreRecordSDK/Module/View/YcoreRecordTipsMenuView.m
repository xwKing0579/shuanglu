//
//  YcoreRecordTipsMenuView.m
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/5.
//

#import "YcoreRecordTipsMenuView.h"

///util
#import "YcoreDeviceUtil.h"

///view
#import "YcoreButton.h"

@interface YcoreRecordTipsMenuView ()<UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout>

/** cell之间的间距 */
@property (nonatomic,assign) CGFloat minSpacing;
@property (nonatomic,strong) UICollectionView *collectionView;

@end

@implementation YcoreRecordTipsMenuView

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self setupView];
    }
    return self;
}

- (void)reload {
    [self.collectionView reloadData];
    if (Ycore_ValidArrayCountGreaterNum(self.titles, self.currentIndex)) {
        [self.collectionView scrollToItemAtIndexPath:[NSIndexPath indexPathForItem:self.currentIndex inSection:0] atScrollPosition:UICollectionViewScrollPositionNone animated:YES];
    }
}


#pragma mark - UICollectionViewDataSource
-(NSInteger)numberOfSectionsInCollectionView:(UICollectionView *)collectionView
{
    return 1;
}
-(NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section
{
    return self.titles.count;
}

-(UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath
{
    YcoreRecordTipMenuItemCollectionViewCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"YcoreRecordTipMenuItemCollectionViewCell" forIndexPath:indexPath];
    cell.title = [self titleAtIndex:indexPath.item];
    cell.yc_selected = self.currentIndex == indexPath.item;
    return cell;
}

- (CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout sizeForItemAtIndexPath:(NSIndexPath *)indexPath {
    CGFloat width = [self itemWidthAtIndex:indexPath.item];
    return CGSizeMake(width, [YcoreRecordTipMenuItemCollectionViewCell itemHeight]);
}

#pragma mark — UICollectionViewDelegate
-(void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath
{
    if (self.selectBlock) {
        self.selectBlock(indexPath.item);
    }
}

#pragma mark — Private
- (CGFloat)itemWidthAtIndex:(NSInteger)index {
    CGFloat width = 0;
    NSString *title = [self titleAtIndex:index];
    if (Ycore_ValidString(title)) {
        
        UIFont *font = [YcoreRecordTipMenuItemCollectionViewCell textFont];
        CGSize imageSize = [YcoreRecordTipMenuItemCollectionViewCell imageSize];
        CGFloat margin = [YcoreRecordTipMenuItemCollectionViewCell imageAndTextMargin];

        ///cell中展示内容（图片文字）左右与cell的间距
        CGFloat contentSpace = 10;

        width = [title boundingRectWithSize:CGSizeMake(MAXFLOAT, 20) options:NSStringDrawingUsesFontLeading | NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName : font} context:nil].size.width + imageSize.width + margin + contentSpace;
    }
    return ceil(width);
}
//{
//
//    ///看见的cell个数
//    CGFloat visiableCount = 7;
//    ///collectionView的宽度
//    CGFloat totalWidth = self.collectionView.frame.size.width;
//    ///每个cell的最小宽度
//    CGFloat itemMinWidth = (totalWidth - (visiableCount - 1) * _minSpacing)/visiableCount;
//
//    CGFloat width = 0;
//    if (itemMinWidth > 0 && index < 7) {
//        width = floor(itemMinWidth);
//    }
//    else {
//        NSString *title = [self titleAtIndex:index];
//        if (title) {
//
//            UIFont *font = [YcoreRecordTipMenuItemCollectionViewCell textFont];
//            CGSize imageSize = [YcoreRecordTipMenuItemCollectionViewCell imageSize];
//            CGFloat margin = [YcoreRecordTipMenuItemCollectionViewCell imageAndTextMargin];
//
//            ///cell中展示内容（图片文字）左右与cell的间距
//            CGFloat contentSpace = itemMinWidth - [@"节点1" boundingRectWithSize:CGSizeMake(MAXFLOAT, 20) options:NSStringDrawingUsesFontLeading | NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName : font} context:nil].size.width - imageSize.width - margin;
//
//            width = [title boundingRectWithSize:CGSizeMake(MAXFLOAT, 20) options:NSStringDrawingUsesFontLeading | NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName : font} context:nil].size.width + imageSize.width + margin + contentSpace;
//        }
//    }
//
//    return ceil(width);
//}

- (NSString *)titleAtIndex:(NSInteger)index {
    NSString *title = nil;
    if (Ycore_ValidArrayCountGreaterNum(self.titles, index)) {
        title = self.titles[index];
    }
    return title;
}

#pragma mark — 初始化页面
- (void)setupView
{
    if ([YcoreDeviceUtil isPad]) {
        _minSpacing = 5;
    }
    else if ([YcoreDeviceUtil isPhone]) {
        _minSpacing = 1;
    }
    
    [self.collectionView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self);
        make.height.mas_equalTo([YcoreRecordTipMenuItemCollectionViewCell itemHeight]);
    }];
}

#pragma mark - 懒加载
- (UICollectionView *)collectionView {
    if (!_collectionView) {
        UICollectionViewFlowLayout *layout = [[UICollectionViewFlowLayout alloc] init];
        layout.scrollDirection = UICollectionViewScrollDirectionHorizontal;
        layout.minimumLineSpacing = _minSpacing;
        layout.minimumInteritemSpacing = _minSpacing;
        _collectionView = [[UICollectionView alloc] initWithFrame:CGRectZero collectionViewLayout:layout];
        _collectionView.delegate = self;
        _collectionView.dataSource = self;
        _collectionView.backgroundColor = [UIColor clearColor];
        _collectionView.showsHorizontalScrollIndicator = NO;
        [_collectionView registerClass:[YcoreRecordTipMenuItemCollectionViewCell class] forCellWithReuseIdentifier:@"YcoreRecordTipMenuItemCollectionViewCell"];
        [self addSubview:_collectionView];
    }
    return _collectionView;
}
@end

@interface YcoreRecordTipMenuItemCollectionViewCell ()

@property (nonatomic,strong) UIView *topLine;
@property (nonatomic,strong) YcoreButton *btn;

@end

@implementation YcoreRecordTipMenuItemCollectionViewCell

/** cell的高度 */
+ (CGFloat)itemHeight {
    CGFloat height = 40;
    if ([YcoreDeviceUtil isPad]) {
        height = 50;
    }
    return height;
}

/** btn中图片的size */
+ (CGSize)imageSize {
    return CGSizeMake(12, 12);
}

/** btn中图片和文字的间距 */
+ (CGFloat)imageAndTextMargin {
    return 5;
}

/** btn中文字字体 */
+ (UIFont *)textFont {
    return [YcoreFont systemFontOfSize:14];
}

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self setupView];
    }
    return self;
}

- (void)setTitle:(NSString *)title {
    _title = title;
    [self.btn setTitle:title forState:UIControlStateNormal];
    [self.btn setTitle:title forState:UIControlStateSelected];
}

- (void)setYc_selected:(BOOL)yc_selected {
    _yc_selected = yc_selected;
    self.btn.selected = yc_selected;
    self.topLine.backgroundColor = yc_selected ? Ycore_MainColor : ycore_ColorHex(@"#BDBDBD");
}

- (void)layoutSubviews {
    [super layoutSubviews];
    [self.contentView layoutIfNeeded];
    [self.topLine yc_layerToCircle];
}

#pragma mark — 初始化页面
- (void)setupView
{
    self.backgroundColor = [UIColor whiteColor];
    [self.topLine mas_makeConstraints:^(MASConstraintMaker *make) {
        make.height.mas_equalTo([YcoreDeviceUtil isPad] ? 10 : 7);
        make.top.and.left.and.right.equalTo(self.contentView);
    }];
    
    [self.btn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.topLine.mas_centerY);
        make.left.and.bottom.and.right.equalTo(self.contentView);
    }];
}

#pragma mark - 懒加载
- (UIView *)topLine {
    if (!_topLine) {
        _topLine = [[UIView alloc] init];
        _topLine.backgroundColor = ycore_ColorHex(@"#BDBDBD");
        [self.contentView insertSubview:_topLine belowSubview:self.btn];
    }
    return _topLine;
}

- (YcoreButton *)btn {
    if (!_btn) {
        _btn = [[YcoreButton alloc] init];
        _btn.userInteractionEnabled = NO;
        _btn.margin = [[self class] imageAndTextMargin];
        _btn.glw_font = [[self class] textFont];
        _btn.imageSize = [[self class] imageSize];
        _btn.aligmentType = YcoreButtonContentAligmentTypeCenter;
        _btn.layoutType = YcoreButtonContentLayoutTypeLeftImage;
        _btn.backgroundColor = ycore_ColorHex(@"#EFEFEF");
        [_btn setTitleColor:ycore_ColorHex(@"#9C9C9C") forState:UIControlStateNormal];
        [_btn setTitleColor:Ycore_MainColor forState:UIControlStateSelected];
        [_btn setImage:[[YcoreResourcesBundleUtil sharedInstance] imageNamed:@"ycore_site"] forState:UIControlStateNormal];
        [_btn setImage:[[YcoreResourcesBundleUtil sharedInstance] imageNamed:@"ycore_site_selected"] forState:UIControlStateSelected];
        [self.contentView addSubview:_btn];
    }
    return _btn;
}
@end
