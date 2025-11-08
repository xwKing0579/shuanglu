//
//  YcoreRecordTipPreCheckView.m
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/7.
//

#import "YcoreRecordTipPreCheckView.h"
#import "YcoreTagLabel.h"
#import "YcoreButton.h"
#import "NSArray+YcoreAdd.h"
#import "YcoreStringUtil.h"

@interface YcoreRecordTipPreCheckView ()<UITableViewDelegate, UITableViewDataSource>

@property (nonatomic,strong) YcoreRecordTipPreCheckHeaderView *headerView;
@property (nonatomic,strong) UITableView *tableView;

@end

@implementation YcoreRecordTipPreCheckView

- (void)reload {
    __block CGFloat totalBuckScore = 0;
    [self.dataSource enumerateObjectsUsingBlock:^(NSArray * _Nonnull tipsList, NSUInteger idx, BOOL * _Nonnull stop) {
        [tipsList enumerateObjectsUsingBlock:^(YcoreTipRecordInfoModel * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
            totalBuckScore += [obj.faceBuckleScore floatValue];
            totalBuckScore += [obj.intelBuckleScore floatValue];
        }];
    }];
    [self.headerView updateScore:(100 - totalBuckScore)/100.0];
    [self.tableView reloadData];
}

#pragma mark ————— UITableViewDataSource —————
-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    return self.dataSource.count;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    NSArray *tipList = [self getTipListAtSection:section];
    return tipList.count;
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    YcoreRecordTipPreCheckTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"YcoreRecordTipPreCheckTableViewCell" forIndexPath:indexPath];
    cell.hiddenLine = indexPath.section == self.dataSource.count - 1;
    NSArray *tipList = [self getTipListAtSection:indexPath.section];
    cell.bottomOffset = (indexPath.row == [tipList count] - 1) ? 0 : 5;
    Ycore_WeakSelf(self)
    cell.rerecordBlock = ^{
        if (weakself.rerecordBlock) weakself.rerecordBlock(indexPath.section, indexPath.row);
    };
    
    [cell setModel:[self getSubTipRecordInfoModelAtSection:indexPath.section Index:indexPath.row]];
    
    return cell;
}

- (UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section {
    YcoreRecordTipPreCheckSectionHeaderView *header = [tableView dequeueReusableHeaderFooterViewWithIdentifier:@"YcoreRecordTipPreCheckSectionHeaderView"];
    header.section = section;
    header.backgroundColor = [UIColor whiteColor];
    header.hiddenTopLine = section == 0;
    header.hiddenBottomLine = section == self.dataSource.count - 1;
    if (Ycore_ValidArrayCountGreaterNum(self.dataSource, section)) {
        YcoreTipRecordInfoModel *model = self.dataSource[section].firstObject;
        header.title = model.mainTitle;
    }
    return header;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    if (self.rerecordBlock) self.rerecordBlock(indexPath.section, indexPath.row);
}

- (NSArray *)getTipListAtSection:(NSInteger)section {
    if (Ycore_ValidArrayCountGreaterNum(self.dataSource, section)) {
        return self.dataSource[section];
    }
    return nil;
}

- (YcoreTipRecordInfoModel *)getSubTipRecordInfoModelAtSection:(NSInteger)section Index:(NSInteger)index {
    NSArray *tipList = [self getTipListAtSection:section];
    if (tipList && Ycore_ValidArrayCountGreaterNum(tipList, index)) {
        return tipList[index];
    }
    return nil;
}

#pragma mark - 懒加载
- (YcoreRecordTipPreCheckHeaderView *)headerView {
    if (!_headerView) {
        _headerView = [[YcoreRecordTipPreCheckHeaderView alloc] initWithFrame:CGRectMake(0, 0, self.frame.size.width, Ycore_Height(95))];
    }
    return _headerView;
}

- (UITableView *)tableView {
    if (!_tableView) {
        _tableView = [[UITableView alloc] initWithFrame:CGRectZero style:UITableViewStyleGrouped];
        _tableView.delegate = self;
        _tableView.dataSource = self;
        _tableView.estimatedRowHeight = 50;
        _tableView.backgroundColor = [UIColor clearColor];
        _tableView.sectionFooterHeight = 0;
        _tableView.rowHeight = UITableViewAutomaticDimension;
        _tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
        [_tableView registerClass:[YcoreRecordTipPreCheckTableViewCell class] forCellReuseIdentifier:@"YcoreRecordTipPreCheckTableViewCell"];
        [_tableView registerClass:[YcoreRecordTipPreCheckSectionHeaderView class] forHeaderFooterViewReuseIdentifier:@"YcoreRecordTipPreCheckSectionHeaderView"];
        _tableView.tableHeaderView = self.headerView;
        [self addSubview:_tableView];
        
        [_tableView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self);
        }];
    }
    return _tableView;
}
@end

@interface YcoreRecordTipPreCheckHeaderView ()

@property (nonatomic,strong) UIView *contentView;
@property (nonatomic,strong) UILabel *titleLab;
@property (nonatomic,strong) YcorePercentScoreProgressView *scoreView;

@end

@implementation YcoreRecordTipPreCheckHeaderView

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self setupView];
    }
    return self;
}

- (void)updateScore:(CGFloat)score {
    self.titleLab.text = [self getTitleWithScore:score];
    self.titleLab.textColor = [self getColorWithScore:score];
    self.scoreView.themeColor = [self getColorWithScore:score];
    self.scoreView.progress = score;
}

- (NSString *)getTitleWithScore:(CGFloat)score {
    if (score < 0.6) {
        return @"视频质量较差，如被抽中质检，极可能质检不通过，建议返回上一步，修正评分较低的内容";
    }
    else if (score < 0.8) {
        return @"视频质量一般，如被抽中质检，可能质检不通过，建议返回上一步，修正评分较低的内容";
    }
    else {
        return @"视频质量很好，继续努力";
    }
}

- (UIColor *)getColorWithScore:(CGFloat)score {
    if (score < 0.6) {
        return Ycore_MainColor;
    }
    else if (score < 0.8) {
        return ycore_ColorHex(@"#FF9C00");
    }
    else {
        return ycore_ColorHex(@"#1CA718");
    }
}

#pragma mark — 初始化页面
- (void)setupView
{
    CGFloat scoreViewWidth = Ycore_Height(75);
    CGFloat margin = 15;
    
    [self.contentView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.and.centerY.equalTo(self);
        make.top.mas_equalTo(5);
        make.left.mas_equalTo(10);
    }];
    
    [self.scoreView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.contentView);
        make.width.and.height.mas_equalTo(scoreViewWidth);
        make.right.equalTo(self.titleLab.mas_left).offset(-margin);
    }];
    
    [self.titleLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.and.bottom.equalTo(self.contentView);
        make.right.mas_lessThanOrEqualTo(0);
        make.centerX.equalTo(self.contentView.mas_centerX).offset((scoreViewWidth + margin)/2.0);
    }];
}

#pragma mark - 懒加载
- (UIView *)contentView {
    if (!_contentView) {
        _contentView = [[UIView alloc] init];
        _contentView.layer.cornerRadius = 5;
        _contentView.backgroundColor = ycore_ColorHex(@"#FAFAFA");
        [self addSubview:_contentView];
    }
    return _contentView;
}

- (UILabel *)titleLab {
    if (!_titleLab) {
        _titleLab = [[UILabel alloc] init];
        _titleLab.font = [YcoreFont boldSystemFontOfSize:16];
        _titleLab.textColor = ycore_ColorHex(@"#2E2E2E");
        _titleLab.numberOfLines = 0;
        [self.contentView addSubview:_titleLab];
    }
    return _titleLab;
}

- (YcorePercentScoreProgressView *)scoreView {
    if (!_scoreView) {
        _scoreView = [[YcorePercentScoreProgressView alloc] init];
        [self.contentView addSubview:_scoreView];
    }
    return _scoreView;
}

@end

@interface YcoreRecordTipPreCheckSectionHeaderView ()

@property (nonatomic,strong) UIView *topLine;
@property (nonatomic,strong) UIView *bottomLine;
@property (nonatomic,strong) UIView *centerCircleView;
@property (nonatomic,strong) UILabel *titleLab;

@end

@implementation YcoreRecordTipPreCheckSectionHeaderView

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self setupView];
    }
    return self;
}

- (instancetype)initWithReuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithReuseIdentifier:reuseIdentifier];
    if (self) {
        [self setupView];
    }
    return self;
}

- (void)setHiddenTopLine:(BOOL)hiddenTopLine {
    _hiddenTopLine = hiddenTopLine;
    self.topLine.hidden = hiddenTopLine;
}

- (void)setHiddenBottomLine:(BOOL)hiddenBottomLine {
    _hiddenBottomLine = hiddenBottomLine;
    self.bottomLine.hidden = hiddenBottomLine;
}

- (void)setTitle:(NSString *)title {
    _title = title;
    self.titleLab.text = title;
}

- (void)layoutSubviews {
    [super layoutSubviews];
    [self.contentView layoutIfNeeded];
    [self.centerCircleView yc_layerToCircle];
}

#pragma mark — 初始化页面
- (void)setupView
{
    [self.topLine mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.mas_equalTo(1);
        make.left.mas_equalTo(24);
        make.top.equalTo(self.contentView);
        make.bottom.equalTo(self.centerCircleView);
    }];
    
    [self.bottomLine mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.equalTo(self.topLine);
        make.bottom.equalTo(self.contentView);
        make.centerX.and.top.equalTo(self.centerCircleView);
    }];
    
    [self.centerCircleView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.and.height.mas_equalTo(11);
        make.centerY.equalTo(self.contentView);
        make.centerX.equalTo(self.topLine);
    }];
    
    [self.titleLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(10);
        make.left.mas_equalTo(35);
        make.right.mas_equalTo(-10);
        make.centerY.equalTo(self.contentView);
    }];
}

#pragma mark - 懒加载
- (UIView *)topLine {
    if (!_topLine) {
        _topLine = [[UIView alloc] init];
        _topLine.backgroundColor = Ycore_MainColor;
        [self.contentView insertSubview:_topLine belowSubview:self.centerCircleView];
    }
    return _topLine;
}

- (UIView *)bottomLine {
    if (!_bottomLine) {
        _bottomLine = [[UIView alloc] init];
        _bottomLine.backgroundColor = Ycore_MainColor;
        [self.contentView insertSubview:_bottomLine belowSubview:self.centerCircleView];
    }
    return _bottomLine;
}

- (UIView *)centerCircleView {
    if (!_centerCircleView) {
        _centerCircleView = [[UIView alloc] init];
        _centerCircleView.backgroundColor = ycore_ColorHex(@"#F0DBDE");
        [self.contentView addSubview:_centerCircleView];
        
        UIView *subView = [[UIView alloc] init];
        CGFloat subWidth = 9;
        subView.backgroundColor = Ycore_MainColor;
        subView.layer.cornerRadius = subWidth * 0.5;
        subView.layer.masksToBounds = YES;
        [_centerCircleView addSubview:subView];
        
        [subView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.width.and.height.mas_equalTo(subWidth);
            make.centerX.and.centerY.equalTo(_centerCircleView);
        }];
    }
    return _centerCircleView;
}

- (UILabel *)titleLab {
    if (!_titleLab) {
        _titleLab = [[UILabel alloc] init];
        _titleLab.numberOfLines = 0;
        _titleLab.font = [YcoreFont systemFontOfSize:12];
        _titleLab.textColor = Ycore_TextColor_Title;
        [self.contentView addSubview:_titleLab];
    }
    return _titleLab;
}
@end

@interface YcoreRecordTipPreCheckTableViewCell ()

@property (nonatomic,strong) UIView *line;
@property (nonatomic,strong) UIView *bgView;
@property (nonatomic,strong) UILabel *textLab;
@property (nonatomic,strong) UIView *horizontalLine;
@property (nonatomic,strong) YcoreRecordTipprecheckItemScoreAndStateView *stateView;
@property (nonatomic,strong) UIButton *rerecordBtn;

@end

@implementation YcoreRecordTipPreCheckTableViewCell

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        [self setupView];
    }
    return self;
}

- (void)setHiddenLine:(BOOL)hiddenLine {
    _hiddenLine = hiddenLine;
    self.line.hidden = hiddenLine;
}

- (void)setBottomOffset:(CGFloat)bottomOffset {
    _bottomOffset = bottomOffset;
    [self.bgView mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(35);
        make.right.mas_equalTo(-9);
        make.bottom.mas_equalTo(-bottomOffset);
        make.top.equalTo(self.contentView);
    }];
}

- (void)setModel:(YcoreTipRecordInfoModel *)model {
    self.textLab.text = model.subTitle;//[YcoreStringUtil stringFromHtmlString:model.templateContent.speechContent];
    
    [self.stateView updatePreCheckItems:model.preCheckItemList];
    
    [self.stateView reload];
}

- (void)rerecordBtnClicked {
    if (self.rerecordBlock) self.rerecordBlock();
}

- (void)layoutSubviews {
    [self.contentView layoutIfNeeded];
    [self.rerecordBtn yc_layerToCircle];
}

#pragma mark — 初始化页面
- (void)setupView
{
    [self.line mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(24);
        make.width.mas_equalTo(1);
        make.top.and.bottom.equalTo(self.contentView);
    }];
    
    [self.bgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(35);
        make.right.mas_equalTo(-9);
        make.top.and.bottom.equalTo(self.contentView);
    }];
    
    [self.textLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(7);
        make.top.mas_equalTo(7);
        make.centerX.equalTo(self.bgView);
    }];
    
    [self.horizontalLine mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.textLab.mas_bottom).offset(Ycore_Height(9));
        make.left.and.right.equalTo(self.textLab);
        make.height.mas_equalTo(1);
    }];
    
    [self.stateView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.rerecordBtn);
//        make.height.mas_equalTo(Ycore_Height(20));
        make.left.equalTo(self.textLab);
        make.top.equalTo(self.horizontalLine.mas_bottom);
        make.bottom.mas_equalTo(0);
    }];
    
    [self.rerecordBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.mas_equalTo(Ycore_Height(50));
        make.height.mas_equalTo(Ycore_Height(20));
        make.right.mas_equalTo(-8);
        make.top.equalTo(self.horizontalLine.mas_bottom).offset(Ycore_Height(6));
        make.bottom.mas_equalTo(Ycore_Height(-6));
    }];
}

#pragma mark - 懒加载
- (UIView *)line {
    if (!_line) {
        _line = [[UIView alloc] init];
        _line.backgroundColor = Ycore_MainColor;
        [self.contentView addSubview:_line];
    }
    return _line;
}

- (UIView *)bgView {
    if (!_bgView) {
        _bgView = [[UIView alloc] init];
        _bgView.backgroundColor = ycore_ColorHex(@"#F5F5F5");
        [self.contentView addSubview:_bgView];
    }
    return _bgView;
}

- (UILabel *)textLab {
    if (!_textLab) {
        _textLab = [[UILabel alloc] init];
        _textLab.font = [YcoreFont systemFontOfSize:12];
        _textLab.textColor = Ycore_TextColor_Title;
        _textLab.numberOfLines = 0;
        _textLab.text = @"投保人人脸采集  投保人人脸采集  投保人人脸采集  投保人人脸采集  投保人人脸采集  ";
        [self.bgView addSubview:_textLab];
        [_textLab setContentCompressionResistancePriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisVertical];
        [_textLab setContentHuggingPriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisVertical];
    }
    return _textLab;
}

- (UIView *)horizontalLine {
    if (!_horizontalLine) {
        _horizontalLine = [[UIView alloc] init];
        _horizontalLine.backgroundColor = Ycore_DivColor;
        [self.bgView addSubview:_horizontalLine];
    }
    return _horizontalLine;
}

- (YcoreRecordTipprecheckItemScoreAndStateView *)stateView {
    if (!_stateView) {
        _stateView = [[YcoreRecordTipprecheckItemScoreAndStateView alloc] init];
        [self.bgView addSubview:_stateView];
    }
    return _stateView;
}

- (UIButton *)rerecordBtn {
    if (!_rerecordBtn) {
        _rerecordBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        _rerecordBtn.layer.borderWidth = 1.0;
        _rerecordBtn.layer.borderColor = Ycore_MainColor.CGColor;
        _rerecordBtn.titleLabel.font = [YcoreFont systemFontOfSize:14];
        _rerecordBtn.backgroundColor = [UIColor whiteColor];
        [_rerecordBtn setTitle:@"更正" forState:UIControlStateNormal];
        [_rerecordBtn setTitleColor:Ycore_MainColor forState:UIControlStateNormal];
        [_rerecordBtn addTarget:self action:@selector(rerecordBtnClicked) forControlEvents:UIControlEventTouchUpInside];
        [self.bgView addSubview:_rerecordBtn];
    }
    return _rerecordBtn;
}

@end


@interface YcorePercentScoreProgressView ()

@property (nonatomic,strong) UIView *pointView;
@property (nonatomic,strong) UILabel *progressLab;
@property (nonatomic,strong) CAShapeLayer *progressLayer;


@end
@implementation YcorePercentScoreProgressView

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        _themeColor = Ycore_MainColor;
    }
    return self;
}

-(void)setProgress:(double)progress {
    _progress = progress;
    _progress = MAX(_progress, 0);
    _progress = MIN(_progress, 1);
    NSString *unit = @"分";
    NSString *str = [NSString stringWithFormat:@"%ld%@", (NSInteger)(progress * 100), unit];
    NSMutableAttributedString *attrbuteStr = [[NSMutableAttributedString alloc] initWithString:str];
    
    NSRange range = [str rangeOfString:unit];
    [attrbuteStr addAttributes:@{NSFontAttributeName : [YcoreFont systemFontOfSize:15]} range:range];
    
//    self.progressLab.attributedText = attrbuteStr;
    [self setNeedsDisplay];
}

- (void)setThemeColor:(UIColor *)themeColor {
    _themeColor = themeColor;
    [self setNeedsDisplay];
}

-(void)drawRect:(CGRect)rect
{
    [self.progressLayer removeAllAnimations];
    [self.pointView.layer removeAllAnimations];
    
    CGFloat width = self.frame.size.width;
    CGFloat height = self.frame.size.height;
    /** 定义扇形中心 */
    CGPoint origin = CGPointMake(width/2.0, height/2.0);
    
    /** 定义扇形半径 */
    CGFloat radius = floor(MIN(width, height)/2.0);
    
    /** 设计扇形起点位置 */
    CGFloat startAngle = -M_PI_2 + M_PI/6;//M_PI_2 * 3;
    
    /** 根据进度计算扇形结束位置 */
    CGFloat endAngle = startAngle + self.progress * M_PI * 2;
    
    /** 根据起始点、原点、半径绘制弧线 */
    UIBezierPath *sectorPath = [UIBezierPath bezierPathWithArcCenter:origin radius:radius startAngle:startAngle endAngle:endAngle clockwise:YES];
    
    self.progressLayer.strokeColor = self.themeColor.CGColor;
    self.progressLayer.path = sectorPath.CGPath;
    CGPoint point = [self calcCircleCoordinateWithCenter:origin andWithAngle:endAngle andWithRadius:radius];
    self.pointView.center = point;
    self.progressLab.frame = CGRectMake(0, 0, width - 10, height - 10);
    self.progressLab.center = origin;
    [self.progressLab yc_layerToCircle];
}

- (CGPoint)calcCircleCoordinateWithCenter:(CGPoint) center
                            andWithAngle :(CGFloat) angle
                            andWithRadius:(CGFloat) radius{
    CGFloat x2 = radius*cosf(angle);
    CGFloat y2 = radius*sinf(angle);
        return CGPointMake(center.x+x2, center.y+y2);
    }

#pragma mark - 懒加载
-(UIView *)pointView {
    if (!_pointView) {
        _pointView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 2.5, 2.5)];
        _pointView.backgroundColor = self.themeColor;
        [_pointView yc_layerToCircle];
        [self addSubview:_pointView];
    }
    return _pointView;
}

-(UILabel *)progressLab {
    if (!_progressLab) {
        _progressLab = [[UILabel alloc] init];
        _progressLab.textColor = [UIColor whiteColor];
        _progressLab.font = [YcoreFont systemFontOfSize:19];
        _progressLab.textAlignment = NSTextAlignmentCenter;
        _progressLab.backgroundColor = self.themeColor;
        [self addSubview:_progressLab];
    }
    return _progressLab;
}

- (CAShapeLayer *)progressLayer {
    if (!_progressLayer) {
        _progressLayer = [CAShapeLayer layer];
        _progressLayer.frame = self.bounds;
        _progressLayer.fillColor = [UIColor clearColor].CGColor;
        _progressLayer.lineWidth = 1;
        _progressLayer.lineCap = kCALineCapRound;
        _progressLayer.strokeStart = 0;
        _progressLayer.strokeEnd = 1;
        [self.layer addSublayer:_progressLayer];
    }
    return _progressLayer;
}

@end

@interface YcoreRecordTipprecheckItemScoreAndStateView ()

@property (nonatomic,strong) YcoreTagLabel *scoreLab;

@property (nonatomic,strong) NSMutableArray<YcoreButton *> *preCheckItemBtnList;

@end
@implementation YcoreRecordTipprecheckItemScoreAndStateView

- (void)reload {
    [self.subviews yc_distributeViewsAlongAxis:MASAxisTypeHorizontal withFixedSpacing:13 leadSpacing:0 tailSpacing:0];
}

/**
 更新评分
 @param score 分值。
 @param shouldHidden    是否隐藏scoreLab。YES:隐藏。
 */
- (void)updateScore:(CGFloat)score shouldHidden:(BOOL)shouldHidden {
    self.scoreLab.text = [NSString stringWithFormat:@"%0.f分", score];
    [self.scoreLab yc_layerToCircle];
    if (shouldHidden) {
        [self.scoreLab removeFromSuperview];
    }
    else {
        [self addSubview:self.scoreLab];
        [self.scoreLab mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.centerY.equalTo(self);
        }];
    }
}


- (void)updatePreCheckItems:(NSArray<YcoreTipRecordPreCheckItemModel *> *)items{
    
    [self.preCheckItemBtnList enumerateObjectsUsingBlock:^(YcoreButton * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        [obj removeFromSuperview];
    }];
    
    NSInteger count = 0;
    NSArray *currentBtnList = [self.preCheckItemBtnList copy];
    
    for (NSInteger i = 0; i < items.count; i++) {
        
        YcoreTipRecordPreCheckItemModel *item = items[i];
        NSString *title = [self titleOfType:item.type];
        
        if (title) {
            YcoreButton *btn = nil;
            if (Ycore_ValidArrayCountGreaterNum(currentBtnList, count)) {
                btn = currentBtnList[count];
                count++;
            }
            else {
                btn = [self createBtn];
                [self.preCheckItemBtnList addObject:btn];
            }
            
            if (item.isCompleted)
                [btn setTitle:title forState:UIControlStateSelected];
            else
                [btn setTitle:title forState:UIControlStateNormal];
            
            btn.selected = item.isCompleted;
            [self addSubview:btn];
            [btn mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.centerY.and.height.equalTo(self);
            }];
        }
        
    }
    
}

- (NSString *)titleOfType:(YcorePreCheckItemType)type {
    
    NSString *title = nil;
    switch (type) {
        case YcorePreCheckItemType_TTS:
            title = @"话术播报";
            break;
        case YcorePreCheckItemType_ASR:
            title = @"语音识别";
            break;
        case YcorePreCheckItemType_IdCardRecognize:
            title = @"身份证识别";
            break;
        case YcorePreCheckItemType_FaceCheck:
            title = @"人脸校验";
            break;
        case YcorePreCheckItemType_PDF:
            title = @"PDF展示";
            break;
        case YcorePreCheckItemType_Sign:
            title = @"签字";
            break;
        case YcorePreCheckItemType_AuthorizationAndDeclaration:
            title = @"风险抄录";
            break;
        case YcorePreCheckItemType_FaceLocation:
            title = @"人脸同框";
            break;
            
        default:
            break;
    }
    
    return title;
    
}

#pragma mark - 懒加载
- (YcoreTagLabel *)scoreLab {
    if (!_scoreLab) {
        _scoreLab = [[YcoreTagLabel alloc] init];
        _scoreLab.textColor = [UIColor whiteColor];
        _scoreLab.font = [YcoreFont systemFontOfSize:12];
        _scoreLab.backgroundColor = ycore_ColorHex(@"#FFA03B");
        _scoreLab.insets = UIEdgeInsetsMake(3, 18, 3, 18);
    }
    return _scoreLab;
}

- (NSMutableArray<YcoreButton *> *)preCheckItemBtnList {
    if (!_preCheckItemBtnList) {
        _preCheckItemBtnList = [NSMutableArray array];
    }
    return _preCheckItemBtnList;
}

- (YcoreButton *)createBtn {
    YcoreButton *btn = [[YcoreButton alloc] init];
    btn.margin = 5;
    btn.imageSize = CGSizeMake(15, 15);
    btn.glw_font = [YcoreFont systemFontOfSize:11];
    [btn setTitleColor:Ycore_TextColor_Content forState:UIControlStateNormal];
//    [btn setTitleColor:Ycore_TextColor_Content forState:UIControlStateSelected];
    [btn setImage:[[YcoreResourcesBundleUtil sharedInstance] imageNamed:@"ycore_detect_fail"] forState:UIControlStateNormal];
    [btn setImage:[[YcoreResourcesBundleUtil sharedInstance] imageNamed:@"ycore_detect_success"] forState:UIControlStateSelected];
    return btn;
}
@end
