//
//  YcoreReadyRecordFunctionCheckStartTableViewCell.m
//  YcoreRecordSDK
//
//  Created by glw on 2022/4/22.
//

#import "YcoreReadyRecordFunctionCheckTableViewCell.h"

///view
#import "YcoreButton.h"

#define YcoreReadyRecordFunctionCheck_colletionView_minimumLineSpacing 15
#define YcoreReadyRecordFunctionCheck_colletionView_cellHeight Ycore_Height(40)

@interface YcoreReadyRecordFunctionCheckTableViewCell ()<UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout>

@property (nonatomic,strong) UILabel *titleLab;

@property (nonatomic,strong) UILabel *detailLab;

@property (nonatomic,strong) YcoreButton *skipOrRestartBtn;///跳过检测（重新检测）按钮

@property (nonatomic,strong) YcoreButton *startBtn;

@property (nonatomic,strong) UICollectionView *collectionView;

@property (nonatomic,strong) NSArray *resultList;

@property (nonatomic,assign) YcoreReadyRecordFunctionCheckState currentState;///整个检测进度状态

@property (nonatomic,assign) CGFloat cellWidth;

@end

@implementation YcoreReadyRecordFunctionCheckTableViewCell

-(instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        [self setupView];
    }
    return self;
}

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

- (void)reloadWithCheckResult:(NSArray<YcoreReadyRecordFunctionCheckResultModel *> *)checkResult {
    _resultList = checkResult;
    
    __block YcoreReadyRecordFunctionCheckState state = YcoreReadyRecordFunctionCheckState_pass;
    [checkResult enumerateObjectsUsingBlock:^(YcoreReadyRecordFunctionCheckResultModel * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        switch (obj.state) {
            case YcoreReadyRecordFunctionCheckState_doing:
            case YcoreReadyRecordFunctionCheckState_Idle:
                state = obj.state;
                *stop = YES;
                break;
                
            default:
                break;
        }
    }];
    
    self.currentState =state;
    
    [self reload];
}

- (void)startBtnClicked {
    if (self.startBlock) self.startBlock();
}

- (void)skipOrRestartBtnClicked {
    if (self.currentState == YcoreReadyRecordFunctionCheckState_doing) {
        if (self.skipBlock) self.skipBlock();
    }
    else if (self.startBlock) {
        self.startBlock();
    }
}

#pragma mark - UICollectionViewDataSource
-(NSInteger)numberOfSectionsInCollectionView:(UICollectionView *)collectionView
{
    return 1;
}
-(NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section
{
    return self.resultList.count;
}

-(UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath
{
    YcoreReadyRecordFunctionCheckResultListCollectionViewCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"YcoreReadyRecordFunctionCheckResultListCollectionViewCell" forIndexPath:indexPath];
    if (Ycore_ValidArrayCountGreaterNum(self.resultList, indexPath.item)) {
        cell.model = self.resultList[indexPath.item];
        Ycore_WeakSelf(self)
        cell.seeErrorBlock = ^(YcoreReadyRecordFunctionCheckResultModel * _Nonnull model) {
            if (weakself.seeErrorBlock) weakself.seeErrorBlock(model);
        };
    }
    return cell;
}

- (CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout*)collectionViewLayout sizeForItemAtIndexPath:(NSIndexPath *)indexPath {
    return CGSizeMake(floor(self.cellWidth), YcoreReadyRecordFunctionCheck_colletionView_cellHeight);
}

#pragma mark — 初始化页面
- (void)layoutSubviews {
    if (self.cellWidth != self.frame.size.width - 18 * 2) {
        self.cellWidth = self.frame.size.width - 18 * 2;
        if (!self.collectionView.hidden) [self.collectionView reloadData];
    }
}
- (void)setupView
{
    self.currentState = YcoreReadyRecordFunctionCheckState_Idle;
    
    ///标题
    [self.titleLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(25);
        make.left.mas_equalTo(18);
    }];
    
    ///跳过按钮（重新检测按钮）
    [self.skipOrRestartBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.titleLab);
        make.right.mas_equalTo(-18);
        make.width.mas_equalTo(Ycore_Height(100));
        make.top.equalTo(self.titleLab.mas_top).offset(-10);
    }];
    
    [self.detailLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.titleLab.mas_bottom).offset(15);
        make.left.equalTo(self.titleLab);
        make.right.equalTo(self.skipOrRestartBtn);
    }];
    
    [self reload];
    
    ///用以兼容低版本首次加载自适应不准确的问题
    [self setNeedsLayout];
    [self layoutIfNeeded];
}

- (void)reload
{
    self.detailLab.hidden = self.startBtn.hidden = self.currentState != YcoreReadyRecordFunctionCheckState_Idle;
    self.skipOrRestartBtn.hidden = self.collectionView.hidden = !self.detailLab.hidden;
    self.skipOrRestartBtn.selected = self.currentState == YcoreReadyRecordFunctionCheckState_doing;
    
    CGFloat height = Ycore_Height(35);
    self.startBtn.layer.cornerRadius = height/2.0;
    self.startBtn.layer.masksToBounds = YES;
    [self.startBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.detailLab.mas_bottom).offset(30);
        make.centerX.equalTo(self.contentView);
        make.height.mas_equalTo(height);
        make.width.mas_equalTo(Ycore_Width(120));
        if (!self.startBtn.hidden) {
            make.bottom.mas_equalTo(-60);
        }
    }];
    
    CGFloat collectionView_height = YcoreReadyRecordFunctionCheck_colletionView_cellHeight * self.resultList.count + YcoreReadyRecordFunctionCheck_colletionView_minimumLineSpacing * (self.resultList.count - 1);
    [self.collectionView mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.top.left.right.equalTo(self.detailLab);
        make.height.mas_equalTo(collectionView_height);
        if (!self.collectionView.hidden) {
            make.bottom.mas_equalTo(-10);
        }
    }];
    
    if (!self.collectionView.hidden) [self.collectionView reloadData];
}

#pragma mark - 懒加载
- (UILabel *)titleLab {
    if (!_titleLab) {
        _titleLab = [[UILabel alloc] init];
        _titleLab.font = [YcoreFont systemFontOfSize:16];
        _titleLab.textColor = Ycore_MainColor;
        _titleLab.text = @"录前环境检测：";
        [self.contentView addSubview:_titleLab];
    }
    return _titleLab;
}

- (UILabel *)detailLab {
    if (!_detailLab) {
        _detailLab = [[UILabel alloc] init];
        _detailLab.font = [YcoreFont systemFontOfSize:14];
        _detailLab.textColor = ycore_ColorHex(@"#444444");
        _detailLab.numberOfLines = 0;
        _detailLab.text = @"为提高双录视频质量，系统将在双录前进行环境检测。";
        [self.contentView addSubview:_detailLab];
    }
    return _detailLab;
}

- (YcoreButton *)skipOrRestartBtn {
    if (!_skipOrRestartBtn) {
        _skipOrRestartBtn = [[YcoreButton alloc] init];
        _skipOrRestartBtn.margin = 6;
        _skipOrRestartBtn.glw_font = [YcoreFont systemFontOfSize:14];
        CGFloat add = [YcoreDeviceUtil isPad] ? 5 : 0;
        _skipOrRestartBtn.imageSize = CGSizeMake(8 + add, 12 + add);
        _skipOrRestartBtn.layoutType = YcoreButtonContentLayoutTypeRightImage;
        _skipOrRestartBtn.aligmentType = YcoreButtonContentAligmentTypeLeft;
        [_skipOrRestartBtn setTitle:@"重新检测" forState:UIControlStateNormal];
        [_skipOrRestartBtn setTitle:@"跳过检测" forState:UIControlStateSelected];
        [_skipOrRestartBtn setTitleColor:ycore_ColorHex(@"#444444") forState:UIControlStateNormal];
        [_skipOrRestartBtn setImage:[[YcoreResourcesBundleUtil sharedInstance] imageNamed:@"ycore_setting_next"] forState:UIControlStateNormal];
        [_skipOrRestartBtn setImage:[[YcoreResourcesBundleUtil sharedInstance] imageNamed:@"ycore_setting_next"] forState:UIControlStateSelected];
        [_skipOrRestartBtn addTarget:self action:@selector(skipOrRestartBtnClicked) forControlEvents:UIControlEventTouchUpInside];
        [self.contentView addSubview:_skipOrRestartBtn];
    }
    return _skipOrRestartBtn;
}

- (YcoreButton *)startBtn {
    if (!_startBtn) {
        _startBtn = [[YcoreButton alloc] init];
        _startBtn.margin = 15;
        _startBtn.backgroundColor = Ycore_MainColor;
        _startBtn.glw_font = [YcoreFont systemFontOfSize:14];
        CGFloat width = [YcoreDeviceUtil isPad] ? 25 : 20;
        _startBtn.imageSize = CGSizeMake(width, width);
        _startBtn.layoutType = YcoreButtonContentLayoutTypeLeftImage;
        _startBtn.aligmentType = YcoreButtonContentAligmentTypeCenter;
        [_startBtn setTitle:@"开始检测" forState:UIControlStateNormal];
        [_startBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        [_startBtn setImage:[[YcoreResourcesBundleUtil sharedInstance] imageNamed:@"ycore_record_function_check_start"] forState:UIControlStateNormal];
        [_startBtn addTarget:self action:@selector(startBtnClicked) forControlEvents:UIControlEventTouchUpInside];
        [self.contentView addSubview:_startBtn];
    }
    return _startBtn;
}

- (UICollectionView *)collectionView {
    if (!_collectionView) {
        UICollectionViewFlowLayout *layout = [[UICollectionViewFlowLayout alloc] init];
        layout.minimumLineSpacing = YcoreReadyRecordFunctionCheck_colletionView_minimumLineSpacing;
        layout.minimumInteritemSpacing = 0;
        layout.itemSize = CGSizeMake(200, YcoreReadyRecordFunctionCheck_colletionView_cellHeight);
        _collectionView = [[UICollectionView alloc] initWithFrame:CGRectZero collectionViewLayout:layout];
        _collectionView.delegate = self;
        _collectionView.dataSource = self;
        _collectionView.backgroundColor = [UIColor clearColor];
        [_collectionView registerClass:[YcoreReadyRecordFunctionCheckResultListCollectionViewCell class] forCellWithReuseIdentifier:@"YcoreReadyRecordFunctionCheckResultListCollectionViewCell"];
        [self.contentView addSubview:_collectionView];
    }
    return _collectionView;
}

@end

@interface YcoreReadyRecordFunctionCheckResultListCollectionViewCell ()

@property (nonatomic,strong) YcoreButton *titleBtn;
@property (nonatomic,strong) YcoreButton *stateBtn;

@end

@implementation YcoreReadyRecordFunctionCheckResultListCollectionViewCell

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self setupView];
    }
    return self;
}

- (void)setModel:(YcoreReadyRecordFunctionCheckResultModel *)model {
    _model = model;
    
    NSString *titleImageName = nil;
    
    NSString *text = nil;
    UIColor *textColor = ycore_ColorHex(@"#444444");
    NSString *imageName = nil;
    
    self.titleBtn.userInteractionEnabled = NO;
    self.stateBtn.yc_imageView.hidden = NO;
    switch (model.state) {
        case YcoreReadyRecordFunctionCheckState_Idle:
            text = @"未检测";
            imageName = @"ycore_record_function_check_doing";
            self.stateBtn.yc_imageView.hidden = YES;
            break;
        case YcoreReadyRecordFunctionCheckState_doing:
            text = @"检测中";
            textColor = Ycore_MainColor;
            imageName = @"ycore_record_function_check_doing";
            break;
        case YcoreReadyRecordFunctionCheckState_pass:
            text = @"合格";
            textColor = ycore_ColorHex(@"#2BC42E");
            imageName = @"ycore_record_function_check_ok";
            break;
        case YcoreReadyRecordFunctionCheckState_fail:
            text = @"不合格";
            textColor = Ycore_MainColor;
            imageName = @"ycore_record_function_check_warning";
            titleImageName = @"ycore_record_function_check_question";
            self.titleBtn.userInteractionEnabled = YES;
            break;
            
        default:
            break;
    }
    
    [self.titleBtn setTitle:model.title forState:UIControlStateNormal];
    [self.titleBtn setImage:[[YcoreResourcesBundleUtil sharedInstance] imageNamed:titleImageName] forState:UIControlStateNormal];
    
    [self.stateBtn setTitle:text forState:UIControlStateNormal];
    [self.stateBtn setTitleColor:textColor forState:UIControlStateNormal];
    [self.stateBtn setImage:[[YcoreResourcesBundleUtil sharedInstance] imageNamed:imageName] forState:UIControlStateNormal];
}

- (void)titleBtnClicked {
    if (self.seeErrorBlock) self.seeErrorBlock(self.model);
}

#pragma mark — 初始化页面
- (void)setupView
{
    [self.titleBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.bottom.left.equalTo(self.contentView);
        make.right.equalTo(self.stateBtn.mas_left).offset(-40);
        make.height.mas_equalTo(YcoreReadyRecordFunctionCheck_colletionView_cellHeight);
    }];
    
    [self.stateBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.bottom.right.equalTo(self.contentView);
        make.width.mas_equalTo(Ycore_Height(100));
    }];
}

#pragma mark - 懒加载
- (YcoreButton *)titleBtn {
    if (!_titleBtn) {
        _titleBtn = [[YcoreButton alloc] init];
        _titleBtn.margin = 10;
        _titleBtn.glw_font = [YcoreFont systemFontOfSize:14];
        _titleBtn.imageSize = CGSizeMake(15, 15);
        _titleBtn.layoutType = YcoreButtonContentLayoutTypeRightImage;
        _titleBtn.aligmentType = YcoreButtonContentAligmentTypeLeft;
        [_titleBtn addTarget:self action:@selector(titleBtnClicked) forControlEvents:UIControlEventTouchUpInside];
        [self.contentView addSubview:_titleBtn];
    }
    return _titleBtn;
}

- (YcoreButton *)stateBtn {
    if (!_stateBtn) {
        _stateBtn = [[YcoreButton alloc] init];
        _stateBtn.margin = 10;
        _stateBtn.glw_font = [YcoreFont systemFontOfSize:14];
        _stateBtn.imageSize = CGSizeMake(15, 15);
        _stateBtn.layoutType = YcoreButtonContentLayoutTypeLeftImage;
        _stateBtn.aligmentType = YcoreButtonContentAligmentTypeLeft;
        [self.contentView addSubview:_stateBtn];
    }
    return _stateBtn;
}

@end


@implementation YcoreReadyRecordFunctionCheckResultModel

- (NSString *)title {
    if (!_title) {
        switch (self.type) {
            case YcoreReadyRecordFunctionCheckType_Network:
                return @"网络检测";
                break;
            case YcoreReadyRecordFunctionCheckType_video:
                return @"摄像头检测";
                break;
            case YcoreReadyRecordFunctionCheckType_audio:
                return @"麦克风检测";
                break;
            case YcoreReadyRecordFunctionCheckType_tts:
                return @"语音合成检测";
                break;
            case YcoreReadyRecordFunctionCheckType_asr:
                return @"语音识别检测";
                break;
            case YcoreReadyRecordFunctionCheckType_brightness:
                return @"光感检测";
                break;
                
            default:
                break;
        }
    }
    return _title;
}

@end
