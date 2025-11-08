//
//  YcoreBannerView.m
//  YcoreRecordSDK
//
//  Created by glw on 2021/6/18.
//

#import "YcoreBannerView.h"
#import <SDWebImage.h>


@interface YcoreBannerView ()<UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout>

@property (nonatomic,strong) UICollectionView *collectionView;

@end

@implementation YcoreBannerView

- (void)layoutSubviews {
    [self.collectionView reloadData];
}

- (void)setBannerList:(NSArray *)bannerList {
    _bannerList = bannerList;
    [self.collectionView reloadData];
}

#pragma mark - UICollectionViewDataSource
-(NSInteger)numberOfSectionsInCollectionView:(UICollectionView *)collectionView
{
    return 1;
}
-(NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section
{
    return self.bannerList.count;
}

-(UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath
{
    YcoreBannerItemCollectionViewCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"YcoreBannerItemCollectionViewCell" forIndexPath:indexPath];
    if (Ycore_ValidArrayCountGreaterNum(self.bannerList, indexPath.item)) {
        cell.model = self.bannerList[indexPath.item];
    }
    return cell;
}

#pragma mark — UICollectionViewDelegateFlowLayout
-(CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout sizeForItemAtIndexPath:(NSIndexPath *)indexPath
{
    return CGSizeMake(self.collectionView.bounds.size.width, self.collectionView.bounds.size.height);
}



#pragma mark - 懒加载
- (UICollectionView *)collectionView {
    if (!_collectionView) {
        UICollectionViewFlowLayout *layout = [[UICollectionViewFlowLayout alloc] init];
        layout.minimumLineSpacing = 0;
        layout.minimumInteritemSpacing = 0;
        _collectionView = [[UICollectionView alloc] initWithFrame:CGRectZero collectionViewLayout:layout];
        _collectionView.delegate = self;
        _collectionView.dataSource = self;
        _collectionView.backgroundColor = [UIColor clearColor];
        [_collectionView registerClass:[YcoreBannerItemCollectionViewCell class] forCellWithReuseIdentifier:@"YcoreBannerItemCollectionViewCell"];
        [self addSubview:_collectionView];
        [_collectionView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self);
        }];
    }
    return _collectionView;
}
@end

#pragma mark —---------------------------------------------- cell
@interface YcoreBannerItemCollectionViewCell ()

@property (nonatomic,strong) UIImageView *bannberImageView;
@property (nonatomic,strong) UILabel *titleLab;
@property (nonatomic,strong) UILabel *descLab;

@end

@implementation YcoreBannerItemCollectionViewCell

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self setupView];
    }
    return self;
}

- (void)setModel:(YcoreBannerModel *)model {
    
    self.titleLab.text = model.title;
    self.descLab.text = model.desc;
    [self.bannberImageView sd_setImageWithURL:[NSURL URLWithString:model.imgUrl]];
}

#pragma mark — 初始化页面
- (void)setupView
{
    [self.bannberImageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.contentView);
    }];
    
    [self.titleLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(Ycore_Width(25));
        make.centerX.equalTo(self.bannberImageView);
        make.bottom.equalTo(self.bannberImageView.mas_centerY).offset(-Ycore_Height(10));
    }];
    
    [self.descLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.and.centerX.equalTo(self.titleLab);
        make.top.equalTo(self.bannberImageView.mas_centerY).offset(Ycore_Height(10));
    }];
}

#pragma mark - 懒加载
- (UIImageView *)bannberImageView {
    if (!_bannberImageView) {
        _bannberImageView = [[UIImageView alloc] init];
        _bannberImageView.contentMode = UIViewContentModeScaleAspectFill;
        _bannberImageView.layer.masksToBounds = YES;
        [self.contentView addSubview:_bannberImageView];
    }
    return _bannberImageView;
}

- (UILabel *)titleLab {
    if (!_titleLab) {
        _titleLab = [[UILabel alloc] init];
        _titleLab.numberOfLines = 0;
        _titleLab.textColor = [UIColor whiteColor];
        _titleLab.font = [YcoreFont systemFontOfSize:15];
        [self.bannberImageView addSubview:_titleLab];
    }
    return _titleLab;
}

- (UILabel *)descLab {
    if (!_descLab) {
        _descLab = [[UILabel alloc] init];
        _descLab.numberOfLines = 0;
        _descLab.textColor = [UIColor whiteColor];
        _descLab.font = [YcoreFont systemFontOfSize:12];
        [self.bannberImageView addSubview:_descLab];
    }
    return _descLab;
}
@end
