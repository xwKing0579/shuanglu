//
//  YcoreTransactionListCollectionViewCell.m
//  YcoreRecordSDK
//
//  Created by glw on 2020/12/29.
//

#import "YcoreTransactionListCollectionViewCell.h"

#import "YcoreDateUtil.h"
#import "YcoreFileUtil.h"

///view
#import "YcoreTagLabel.h"
#import "YcorePresentationLabel.h"
#import "YcoreCollectionViewAligmentLayout.h"

@interface YcoreTransactionListCollectionViewCell ()<UITableViewDelegate, UITableViewDataSource>

@property (nonatomic,strong) UIView *bgView;
@property (nonatomic,strong) UITableView *tableView;
@property (nonatomic,strong) UIImageView *typeImagView;
@property (nonatomic,assign) UIEdgeInsets insets;

@end

@implementation YcoreTransactionListCollectionViewCell

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self setupView];
    }
    return self;
}

- (void)setModel:(YcoreTransactionListCellModel *)model {
    _model = model;
    [self.tableView reloadData];
    
    [self.tableView mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.edges.mas_equalTo(model.contentInsets);
    }];
    
    ///保单类型标示图
    NSString *imageName = nil;
    switch ([model.transaction getInsuranceTypeValue]) {
            ///手工单
        case YcoreInsuranceType_Manual:
            imageName = @"ycore_transaction_list_manual";
            break;
            ///系统单
        case YcoreInsuranceType_System:
            imageName = @"ycore_transaction_list_system";
            break;
            
        default:
            break;
    }
    self.typeImagView.image = [[YcoreResourcesBundleUtil sharedInstance] imageNamed:imageName];
}

#pragma mark ————— UITableViewDataSource —————
-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    return 3 + (self.model.hiddenUpload ? 0 : 1);
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    if (section == 0) {
        return self.model.riskNameModels.count;
    }
    return 1;
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    switch (indexPath.section) {
            ///主险名称
        case 0:
        {
            YcoreTransactionMainRiskNameTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"YcoreTransactionMainRiskNameTableViewCell" forIndexPath:indexPath];
            if (Ycore_ValidArrayCountGreaterNum(self.model.riskNameModels, indexPath.row)) {
                cell.model = self.model.riskNameModels[indexPath.row];
            }
            return cell;
        }
            break;
            ///保险信息
        case 1:
        {
            YcoreTransactionDetailInfoTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"YcoreTransactionDetailInfoTableViewCell" forIndexPath:indexPath];
            cell.model = self.model;
            return cell;
        }
            break;
            ///底部标签和按钮
        case 2:
        {
            YcoreTransactionTagAndButtonTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"YcoreTransactionTagAndButtonTableViewCell" forIndexPath:indexPath];
            cell.model = self.model;
            cell.block = self.block;
            return cell;
        }
            break;
            ///上传进度
        case 3:
        {
            YcoreTransactionUploadProgressTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"YcoreTransactionUploadProgressTableViewCell" forIndexPath:indexPath];
            cell.progress = self.model.uplodProgress;
            cell.userInteractionEnabled = NO;
            return cell;
        }
            break;
            
        default:
            return nil;
            break;
    }
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    CGFloat height = 0;
    switch (indexPath.section) {
        case 0:
        {
            if (Ycore_ValidArrayCountGreaterNum(self.model.riskNameModels, indexPath.row)) {
                height = self.model.riskNameModels[indexPath.row].cellHeight;
            }
        }
            break;
        case 1:
            height = self.model.transactionDetailInfoHeight;
            break;
        case 2:
            height = self.model.tagAndBtnContentHeight;
            break;
        case 3:
            height = self.model.uplodContentHeight;
            break;
            
        default:
            break;
    }
    return height;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    if (self.block) self.block(YcoreTransactionListBtnItemActionType_Selected);
}

#pragma mark — 初始化页面
- (void)setupView
{
    
    [self.bgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(8);
        make.centerX.and.centerY.and.height.equalTo(self.contentView);
    }];
    [self.tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.contentView);
    }];
    [self.typeImagView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.right.equalTo(self.bgView);
        make.height.equalTo(self.typeImagView.mas_width);
        make.width.mas_equalTo(Ycore_Height(35));
    }];
}

#pragma mark - 懒加载
- (UIView *)bgView {
    if (!_bgView) {
        _bgView = [[UIView alloc] init];
        _bgView.layer.cornerRadius = 5;
        _bgView.layer.masksToBounds = YES;
        _bgView.backgroundColor = [UIColor whiteColor];
        [self.contentView addSubview:_bgView];
    }
    return _bgView;
}

-(UITableView *)tableView {
    if (!_tableView) {
        _tableView = [[UITableView alloc] init];
        _tableView.delegate = self;
        _tableView.dataSource = self;
        _tableView.scrollEnabled = NO;
//        _tableView.userInteractionEnabled = NO;
        _tableView.backgroundColor = [UIColor clearColor];
        _tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
        [self.contentView addSubview:_tableView];
        [_tableView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.mas_equalTo(self.insets);
        }];
        
        NSArray *cellClassNames = @[@"YcoreTransactionMainRiskNameTableViewCell", @"YcoreTransactionDetailInfoTableViewCell", @"YcoreTransactionTagAndButtonTableViewCell", @"YcoreTransactionUploadProgressTableViewCell"];
        [cellClassNames enumerateObjectsUsingBlock:^(id  _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
            [_tableView registerClass:NSClassFromString(obj) forCellReuseIdentifier:obj];
        }];
    }
    return _tableView;
}

- (UIImageView *)typeImagView {
    if (!_typeImagView) {
        _typeImagView = [[UIImageView alloc] init];
        _typeImagView.contentMode = UIViewContentModeScaleAspectFit;
        [self.contentView addSubview:_typeImagView];
    }
    return _typeImagView;
}

@end

@interface YcoreTransactionMainRiskNameTableViewCell ()

@property (nonatomic,strong) UILabel *indexLab;
@property (nonatomic,strong) UILabel *riskNameLab;

@end

@implementation YcoreTransactionMainRiskNameTableViewCell

- (void)setModel:(YcoreTransactionListRiskNameCellModel *)model {
    _model = model;
    [self setupView];
}

#pragma mark — 初始化页面
- (void)setupView
{
    CGFloat indexLabWidth = 0;
    if (!self.model.hiddenRiskIndex) {
        ///险种序号
        self.indexLab.text = self.model.riskIndex;
        CGSize size = [self.indexLab sizeThatFits:CGSizeMake(Ycore_ScreenWidth, 20)];
        indexLabWidth = size.width;
    }
    
    ///险种名称
    self.riskNameLab.text = self.model.riskName;
    
    [self.indexLab mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.width.mas_equalTo(indexLabWidth);
        make.top.and.left.equalTo(self.contentView);
    }];
    
    [self.riskNameLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.indexLab.mas_right);
        make.top.and.right.equalTo(self.contentView);
        make.bottom.mas_lessThanOrEqualTo(0);
    }];
}

#pragma mark - 懒加载
- (UILabel *)indexLab {
    if (!_indexLab) {
        _indexLab = [[UILabel alloc] init];
        _indexLab.textColor = Ycore_MainColor;
        _indexLab.font = [YcoreFont systemFontOfSize:14];
        [self.contentView addSubview:_indexLab];
    }
    return _indexLab;
}

- (UILabel *)riskNameLab {
    if (!_riskNameLab) {
        _riskNameLab = [[UILabel alloc] init];
        _riskNameLab.numberOfLines = 0;
        _riskNameLab.textColor = Ycore_TextColor_Title;
        _riskNameLab.font = [YcoreFont boldSystemFontOfSize:14];
        [self.contentView addSubview:_riskNameLab];
    }
    return _riskNameLab;
}

@end

@interface YcoreTransactionDetailInfoTableViewCell ()

/** 保单已录视频的缩略图 */
@property (nonatomic,strong) UIImageView *posterImageView;
/** 保单号 */
@property (nonatomic,strong) YcorePresentationLabel *transactionIdLab;
/** 业务类型 */
@property (nonatomic,strong) YcorePresentationLabel *typeLab;
/** 投保人 */
@property (nonatomic,strong) YcorePresentationLabel *insurerLab;
/** 投保日期 */
@property (nonatomic,strong) YcorePresentationLabel *createTimeLab;
@property (nonatomic,strong) UIView *line;

@end

@implementation YcoreTransactionDetailInfoTableViewCell

-(instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier
{
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        [self setupView];
    }
    return self;
}

- (void)setModel:(YcoreTransactionListCellModel *)model {
    _model = model;
    self.typeLab.detailLab.text = [model.transaction getBusinessTypeValue] == YcorebusinessType_New ? @"新单" : @"保全";
    self.transactionIdLab.detailLab.text = model.transactionId;
    self.insurerLab.detailLab.text = model.insurer;
    self.createTimeLab.detailLab.text = model.insureDate;
    YcoreFileBean *file = [YcoreFileDAO getAllFileWithTransactionId:model.transaction.transactionId andFileType:YcoreFileTypeVideo].firstObject;
    NSString *imagePath = [file getFullPosterPath];
    UIImage *image = [UIImage imageWithContentsOfFile:imagePath];
    
    // 只在首页展示缩略图
    self.posterImageView.hidden = model.viewModelType != YcoreTransactionViewModelTypeHome;
    if (image && model.viewModelType == YcoreTransactionViewModelTypeHome) {
        self.posterImageView.image = image;
    }
    else {
        self.posterImageView.image = [[YcoreResourcesBundleUtil sharedInstance] imageNamed:@"ycore_video_default_thumb"];
    }
    
    if (Ycore_ValidArray(model.btnModels) || Ycore_ValidArray(model.tagModels) || !model.hiddenUpload) {
        self.line.hidden = NO;
    }
    else {
        self.line.hidden = YES;
    }
    
    [self setupView];
}

#pragma mark — 初始化页面
- (void)setupView
{
    
    [self.posterImageView mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(self.posterImageView.hidden ? 0 : self.model.posterImageInsets.top);
        make.width.mas_equalTo(self.posterImageView.hidden ? 0 : self.model.posterImageSize.width);
        make.height.mas_equalTo(self.posterImageView.hidden ? 0 : self.model.posterImageSize.height);
        make.left.mas_equalTo(self.posterImageView.hidden ? 0 : self.model.posterImageInsets.left);
    }];
    
    [self.line mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.and.right.and.bottom.equalTo(self.contentView);
        make.height.mas_equalTo(0.5);
    }];
    
    NSArray<YcorePresentationLabel *> *array = @[self.transactionIdLab, self.insurerLab, self.createTimeLab];
//    [array enumerateObjectsUsingBlock:^(YcorePresentationLabel * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
//        obj.titleLab.font = self.model.labFont;
//    }];
    
    [array mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(self.contentView);
        make.left.equalTo(self.posterImageView.mas_right).offset(self.posterImageView.hidden ? 0 :  self.model.posterImageInsets.right);
    }];
    
    [array mas_distributeViewsAlongAxis:MASAxisTypeVertical withFixedSpacing:self.model.labMargin leadSpacing:self.model.posterImageInsets.top tailSpacing:self.model.posterImageInsets.bottom];
}

#pragma mark - 懒加载
- (UIImageView *)posterImageView {
    if (!_posterImageView) {
        _posterImageView = [[UIImageView alloc] init];
        _posterImageView.contentMode = UIViewContentModeScaleAspectFill;
        _posterImageView.layer.cornerRadius = 5;
        _posterImageView.layer.masksToBounds = YES;
        _posterImageView.image = [[YcoreResourcesBundleUtil sharedInstance] imageNamed:@""];
        [self.contentView addSubview:_posterImageView];
    }
    return _posterImageView;
}

- (YcorePresentationLabel *)transactionIdLab {
    if (!_transactionIdLab) {
        _transactionIdLab = [[YcorePresentationLabel alloc] init];
        _transactionIdLab.titleLab.text = @"业务单号：";
        _transactionIdLab.detailLab.text = @"09238923948232";
        _transactionIdLab.titleWidth = Ycore_Width(90);
        [self.contentView addSubview:_transactionIdLab];
    }
    return _transactionIdLab;
}

- (YcorePresentationLabel *)typeLab {
    if (!_typeLab) {
        _typeLab = [[YcorePresentationLabel alloc] init];
        _typeLab.titleLab.text = @"业务类型：";
        _typeLab.detailLab.text = @"";
        _typeLab.titleWidth = Ycore_Width(90);
        [self.contentView addSubview:_typeLab];
    }
    return _typeLab;
}

- (YcorePresentationLabel *)insurerLab {
    if (!_insurerLab) {
        _insurerLab = [[YcorePresentationLabel alloc] init];
        _insurerLab.titleLab.text = @"客户姓名：";
        _insurerLab.detailLab.text = @"王小二 ";
        _insurerLab.titleWidth = Ycore_Width(90);
        [self.contentView addSubview:_insurerLab];
    }
    return _insurerLab;
}

- (YcorePresentationLabel *)createTimeLab {
    if (!_createTimeLab) {
        _createTimeLab = [[YcorePresentationLabel alloc] init];
        _createTimeLab.titleLab.text = @"创建时间：";
        _createTimeLab.detailLab.text = @"2020-03-15  00:16";
        _createTimeLab.titleWidth = Ycore_Width(90);
        [self.contentView addSubview:_createTimeLab];
    }
    return _createTimeLab;
}

- (UIView *)line {
    if (!_line) {
        _line = [[UIView alloc] init];
        _line.backgroundColor = Ycore_DivColor;
        [self.contentView addSubview:_line];
    }
    return _line;
}

@end

@interface YcoreTransactionTagAndButtonTableViewCell ()<UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout>

@property (nonatomic,strong) UICollectionView *tagCollectionView;
@property (nonatomic,strong) UICollectionView *btnCollectionView;

@end

@implementation YcoreTransactionTagAndButtonTableViewCell

-(instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        [self setupView];
    }
    return self;
}

-(void)setModel:(YcoreTransactionListCellModel *)model {
    _model = model;
    [self.tagCollectionView reloadData];
    [self.btnCollectionView reloadData];
}

#pragma mark - UICollectionViewDataSource
-(NSInteger)numberOfSectionsInCollectionView:(UICollectionView *)collectionView
{
    return 1;
}
-(NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section
{
    NSInteger number = 0;
    if ([collectionView isEqual:self.tagCollectionView]) {
        number = self.model.tagModels.count;
    }
    else if ([collectionView isEqual:self.btnCollectionView]) {
        number = self.model.btnModels.count;
    }
    return number;
}

-(UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath
{
    if ([collectionView isEqual:self.tagCollectionView]) {
        ycoreTransactionTagItemCollectionViewCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"ycoreTransactionTagItemCollectionViewCell" forIndexPath:indexPath];
        if (Ycore_ValidArrayCountGreaterNum(self.model.tagModels, indexPath.item)) {
            cell.model = self.model.tagModels[indexPath.item];
        }
        return cell;
    }
    else if ([collectionView isEqual:self.btnCollectionView]) {
        YcoreTransactionButtonItemCollectionViewCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"YcoreTransactionButtonItemCollectionViewCell" forIndexPath:indexPath];
        if (Ycore_ValidArrayCountGreaterNum(self.model.btnModels, indexPath.item)) {
            cell.model = self.model.btnModels[indexPath.item];
        }
        return cell;
    }
    
    return nil;
}

- (void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath {
    
    if ([collectionView isEqual:self.btnCollectionView]) {
        if (Ycore_ValidArrayCountGreaterNum(self.model.btnModels, indexPath.item)) {
            YcoreTransactionListBtnItemCellModel *model = self.model.btnModels[indexPath.item];
            if (!model.userInteractionEnabled) {
                return;
            }
            if (self.block) {
                self.block(model.type);
            }
        }
    }
}

- (CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout sizeForItemAtIndexPath:(NSIndexPath *)indexPath {
    CGFloat width = 0;
    if ([collectionView isEqual:self.tagCollectionView]) {
        if (Ycore_ValidArrayCountGreaterNum(self.model.tagModels, indexPath.item)) {
            width = self.model.tagModels[indexPath.item].cellWidth;
        }
    }
    else if ([collectionView isEqual:self.btnCollectionView]) {
        if (Ycore_ValidArrayCountGreaterNum(self.model.btnModels, indexPath.item)) {
            width = self.model.btnModels[indexPath.item].cellWidth;
        }
    }
    return CGSizeMake(width, self.model.tagAndBtnContentHeight);
}

- (CGFloat)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout minimumInteritemSpacingForSectionAtIndex:(NSInteger)section {
    if ([collectionView isEqual:self.tagCollectionView]) {
        return 6;
    }
    else if ([collectionView isEqual:self.btnCollectionView]) {
        return self.model.btnLeftMargin;
    }
    return 0;
}

#pragma mark — 初始化页面
- (void)setupView
{
    [self.tagCollectionView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.contentView);
    }];
    
    [self.btnCollectionView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.tagCollectionView);
    }];
    
    [self.tagCollectionView reloadData];
    [self.btnCollectionView reloadData];
}

#pragma mark - 懒加载
- (UICollectionView *)tagCollectionView {
    if (!_tagCollectionView) {
        YcoreCollectionViewAligmentLayout *layout = [[YcoreCollectionViewAligmentLayout alloc] init];
        layout.itemsHorizontalAlignment = YcoreCollectionViewItemsHorizontalAlignmentLeft;
        _tagCollectionView = [[UICollectionView alloc] initWithFrame:CGRectZero collectionViewLayout:layout];
        _tagCollectionView.delegate = self;
        _tagCollectionView.dataSource = self;
        _tagCollectionView.scrollEnabled = NO;
        _tagCollectionView.backgroundColor = [UIColor clearColor];
        [_tagCollectionView registerClass:[ycoreTransactionTagItemCollectionViewCell class] forCellWithReuseIdentifier:@"ycoreTransactionTagItemCollectionViewCell"];
        [self.contentView addSubview:_tagCollectionView];
    }
    return _tagCollectionView;
}

- (UICollectionView *)btnCollectionView {
    if (!_btnCollectionView) {
        YcoreCollectionViewAligmentLayout *layout = [[YcoreCollectionViewAligmentLayout alloc] init];
        layout.minimumInteritemSpacing = 10;
        layout.itemsHorizontalAlignment = YcoreCollectionViewItemsHorizontalAlignmentRight;
        _btnCollectionView = [[UICollectionView alloc] initWithFrame:CGRectZero collectionViewLayout:layout];
        _btnCollectionView.delegate = self;
        _btnCollectionView.dataSource = self;
        _btnCollectionView.scrollEnabled = NO;
        _btnCollectionView.backgroundColor = [UIColor clearColor];
        [_btnCollectionView registerClass:[YcoreTransactionButtonItemCollectionViewCell class] forCellWithReuseIdentifier:@"YcoreTransactionButtonItemCollectionViewCell"];
        [self.contentView addSubview:_btnCollectionView];
    }
    return _btnCollectionView;
}
@end

@interface YcoreTransactionUploadProgressTableViewCell ()

@property (nonatomic,strong) UIProgressView *progressView;
@property (nonatomic,strong) UILabel *valueLab;

@end

@implementation YcoreTransactionUploadProgressTableViewCell

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        [self setupView];
    }
    return self;
}

- (void)setProgress:(float)progress {
    if (progress < 0) {
        progress = 0;
    }
    if (progress > 1) {
        progress = 1;
    }
    
    _progress = progress;
    self.progressView.progress = progress;
    self.valueLab.text = [NSString stringWithFormat:@"%ld%%", (NSInteger)(progress * 100)];
    
    UIColor *color = Ycore_MainColor;//progress >= 1 ? ycore_ColorHex(@"#05AE61") : ycore_ColorHex(@"#5979FC");
    self.progressView.progressTintColor = color;
    self.valueLab.textColor = color;
}

#pragma mark — 初始化页面
- (void)setupView
{
    [self.progressView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(10);
        make.height.mas_equalTo(4);
        make.centerY.equalTo(self);
        make.right.equalTo(self.valueLab.mas_left).offset(-9);
    }];
    
    [self.valueLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.mas_equalTo(Ycore_Height(30));
        make.centerY.and.right.equalTo(self);
    }];
}

#pragma mark - 懒加载
- (UIProgressView *)progressView {
    if (!_progressView) {
        _progressView = [[UIProgressView alloc] init];
        _progressView.layer.cornerRadius = 2;
        _progressView.layer.masksToBounds = YES;
        _progressView.trackTintColor = ycore_ColorHex(@"#EBEBEB");
        [self.contentView addSubview:_progressView];
    }
    return _progressView;
}

- (UILabel *)valueLab {
    if (!_valueLab) {
        _valueLab = [[UILabel alloc] init];
        _valueLab.textColor = Ycore_MainColor;
        _valueLab.font = [YcoreFont systemFontOfSize:10];
        [self.contentView addSubview:_valueLab];
    }
    return _valueLab;
}
@end

@interface ycoreTransactionTagItemCollectionViewCell ()

@property (nonatomic,strong) YcoreTagLabel *tagLab;

@end

@implementation ycoreTransactionTagItemCollectionViewCell

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.tagLab.hidden = NO;
    }
    return self;
}

- (void)layoutSubviews {
    [self.contentView layoutIfNeeded];
    [self.tagLab yc_layerToCircle];
}

- (void)setModel:(YcoreTransactionListTagItemCellModel *)model {
    _model = model;
    self.tagLab.font = model.font;
    self.tagLab.text = model.title;
    self.tagLab.insets = model.insets;
    self.tagLab.textColor = model.textColor;
    self.tagLab.backgroundColor = model.backgroundColor;
}

#pragma mark - 懒加载
- (YcoreTagLabel *)tagLab {
    if (!_tagLab) {
        _tagLab = [[YcoreTagLabel alloc] init];
        _tagLab.text = @"驳回";
        _tagLab.backgroundColor = ycore_ColorHex(@"#FFF4F4");
        _tagLab.textColor = Ycore_MainColor;
        _tagLab.font = [YcoreFont systemFontOfSize:12];
        [self.contentView addSubview:_tagLab];
        [_tagLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerX.and.centerY.equalTo(self.contentView);
        }];
    }
    return _tagLab;
}
@end

@interface YcoreTransactionButtonItemCollectionViewCell ()

@property (nonatomic,strong) UILabel *textLab;
@property (nonatomic,strong) UIView *line;

@end

@implementation YcoreTransactionButtonItemCollectionViewCell

-(instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self setupView];
    }
    return self;
}

- (void)setModel:(YcoreTransactionListBtnItemCellModel *)model {
    _model = model;
    self.textLab.font = model.font;
    self.textLab.text = model.title;
    self.textLab.textColor = model.userInteractionEnabled ? Ycore_MainColor : [UIColor grayColor];
//    self.line.hidden = model.hiddenLine;
}

#pragma mark — 初始化页面
- (void)setupView
{
    [self.line mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.and.centerY.equalTo(self.contentView);
        make.height.equalTo(self.textLab.mas_height);
        make.width.mas_equalTo(1.0);
    }];
    
    [self.textLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.and.right.and.width.equalTo(self.contentView);
    }];
}

#pragma mark - 懒加载
- (UILabel *)textLab {
    if (!_textLab) {
        _textLab = [[UILabel alloc] init];
        _textLab.textColor = Ycore_MainColor;
        _textLab.textAlignment = NSTextAlignmentRight;
        _textLab.font = [YcoreFont systemFontOfSize:14];
        _textLab.text = @"删除";
        [self.contentView addSubview:_textLab];
    }
    return _textLab;
}

- (UIView *)line {
    if (!_line) {
        _line = [[UIView alloc] init];
        _line.hidden = YES;
        _line.backgroundColor = Ycore_DivColor;
        [self.contentView addSubview:_line];
    }
    return _line;
}
@end
