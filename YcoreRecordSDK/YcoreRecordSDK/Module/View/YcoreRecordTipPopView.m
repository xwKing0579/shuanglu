//
//  YcoreRecordTipPopView.m
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/11.
//

#import "YcoreRecordTipPopView.h"
#import "YcoreButton.h"

@interface YcoreRecordTipPopView ()

@property (nonatomic,strong) YcoreRecordTipPopHeaderView *headerView;
@property (nonatomic,strong) YcoreRecordTipListView *listView;
@property (nonatomic,strong) YcoreRecordTipPopAlertView *alert;

@end

@implementation YcoreRecordTipPopView
- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self setupView];
    }
    return self;
}

- (void)setTitle:(NSString *)title
{
    _title = title;
    self.headerView.titleLab.text = title;
}

- (void)setAlertMessage:(NSString *)alertMessage {
    _alertMessage = alertMessage;
    self.alert.message = alertMessage;
    self.alert.hidden = !Ycore_ValidString(alertMessage);
}

- (void)setCountdown:(NSInteger)countdown {
    _countdown = countdown;
    if (_countdown > 0) {
        self.headerView.countdown = countdown;
        [self.headerView startTimer];
    }
}

- (void)setCloseBlock:(void (^)(void))closeBlock {
    self.headerView.closeBlock = closeBlock;
}

- (void)reload {
    [self layoutIfNeeded];
    self.listView.dataSource = self.dataSource;
    [self adjustContentCellHeight];
    [self.listView reload];
}

/** 调整cell的高度 */
- (void)adjustContentCellHeight {
    switch (self.type) {
        case YcoreRecordPopContentTypePDFAndSign:
        {
            __block CGFloat pdfCellHeight = self.listView.bounds.size.height;
            __block YcoreRecordTipPDFCollectionViewCellModel *pdfCellModel = nil;
            
            [self.dataSource enumerateObjectsUsingBlock:^(YcoreRecordTipListBaseSectionHeaderViewModel * _Nonnull sectionModel, NSUInteger idx, BOOL * _Nonnull stop) {
                if ([sectionModel isKindOfClass:[YcoreRecordTipListPopSignSectionHeaderViewModel class]]) {
                    pdfCellHeight -= sectionModel.height;
                }
                [sectionModel.cellModels enumerateObjectsUsingBlock:^(YcoreRecordTipListBaseCollectionViewCellModel * _Nonnull cellModel, NSUInteger idx, BOOL * _Nonnull stop) {
                    if ([cellModel isKindOfClass:[YcoreRecordTipPDFCollectionViewCellModel class]]) {
                        pdfCellModel = (YcoreRecordTipPDFCollectionViewCellModel *)cellModel;
                    }
                    else {
                        pdfCellHeight -= cellModel.cellHeight;
                    }
                }];
            }];
            
            pdfCellModel.cellHeight = pdfCellHeight;
        }
            break;
            
        default:
            [self.dataSource enumerateObjectsUsingBlock:^(YcoreRecordTipListBaseSectionHeaderViewModel * _Nonnull sectionModel, NSUInteger idx, BOOL * _Nonnull stop) {
                [sectionModel.cellModels enumerateObjectsUsingBlock:^(YcoreRecordTipListBaseCollectionViewCellModel * _Nonnull cellModel, NSUInteger idx, BOOL * _Nonnull stop) {
                    cellModel.cellHeight = self.listView.bounds.size.height;
                }];
            }];
            break;
    }
}

#pragma mark — 初始化页面
- (void)setupView
{
    self.backgroundColor = ycore_ColorHex(@"#636363");
    [self.headerView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.height.mas_equalTo(Ycore_Height(30));
        make.left.and.top.and.right.equalTo(self);
    }];
    
    [self.listView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.headerView.mas_bottom).offset(5);
        make.left.mas_equalTo(5);
        make.bottom.and.right.mas_equalTo(-5);
    }];
    
    [self.alert mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.and.right.and.bottom.equalTo(self);
    }];
}

#pragma mark - 懒加载
- (YcoreRecordTipPopHeaderView *)headerView {
    if (!_headerView) {
        _headerView = [[YcoreRecordTipPopHeaderView alloc] init];
        _headerView.backgroundColor = ycore_ColorHex(@"#1296DB");
        [self addSubview:_headerView];
    }
    return _headerView;
}

- (YcoreRecordTipListView *)listView {
    if (!_listView) {
        _listView = [[YcoreRecordTipListView alloc] init];
        [self addSubview:_listView];
    }
    return _listView;
}

- (YcoreRecordTipPopAlertView *)alert {
    if (!_alert) {
        _alert = [[YcoreRecordTipPopAlertView alloc] init];
        [self addSubview:_alert];
    }
    return _alert;
}
@end

@interface YcoreRecordTipPopHeaderView ()

@property (nonatomic,strong) UIView *line;
@property (nonatomic,strong) YcoreButton *closeBtn;
@property (nonatomic,strong) UILabel *countDownLab;

@property (nonatomic,strong) dispatch_source_t timer;

@end

@implementation YcoreRecordTipPopHeaderView

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self setupView];
    }
    return self;
}

- (void)dealloc {
    if (_timer) {
        dispatch_source_cancel(_timer);
        _timer = nil;
    }
}

- (void)closeBtnClicked {
    if (_timer) {
        dispatch_source_cancel(_timer);
        _timer = nil;
    }
    if (self.closeBlock) self.closeBlock();
}

- (void)startTimer {
    if (_timer) {
        return;
    }
    Ycore_WeakSelf(self)
    self.closeBtn.hidden = YES;
    self.countDownLab.hidden = NO;
    _timer = dispatch_source_create(DISPATCH_SOURCE_TYPE_TIMER, 0, 0, dispatch_get_global_queue(0, 0));
    dispatch_source_set_timer(_timer, DISPATCH_TIME_NOW, 1.0 * NSEC_PER_SEC, 0 * NSEC_PER_SEC);
    dispatch_source_set_event_handler(_timer, ^{
        [weakself updateCountDown];
    });
    dispatch_resume(_timer);
}

- (void)stopTimer {
    if (_timer) {
        dispatch_source_cancel(_timer);
        _timer = nil;
    }
    Ycore_WeakSelf(self)
    dispatch_async(dispatch_get_main_queue(), ^{
        weakself.closeBtn.hidden = NO;
        weakself.countDownLab.hidden = YES;
    });
}

- (void)updateCountDown {
    _countdown--;
    if (self.countdown <= 0) {
        [self stopTimer];
    }
    Ycore_WeakSelf(self)
    dispatch_async(dispatch_get_main_queue(), ^{
        weakself.countDownLab.text = [NSString stringWithFormat:@"%ld S", weakself.countdown];
    });
}

#pragma mark — 初始化页面
- (void)setupView
{
    [self.line mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self);
        make.width.mas_equalTo(3);
        make.left.mas_equalTo(5);
        make.height.mas_equalTo(self.titleLab.font.capHeight);
    }];
    
    [self.titleLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self);
        make.left.equalTo(self.line.mas_right).offset(10);
        make.right.lessThanOrEqualTo(self.closeBtn.mas_left);
        make.right.lessThanOrEqualTo(self.countDownLab.mas_left);
    }];
    
    [self.closeBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.and.right.and.height.equalTo(self);
        make.width.mas_equalTo(Ycore_Height(40));
    }];
    
    [self.countDownLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self);
        make.right.mas_equalTo(-12);
    }];
    
    [self.titleLab setContentHuggingPriority:UILayoutPriorityFittingSizeLevel forAxis:UILayoutConstraintAxisHorizontal];
    [self.titleLab setContentCompressionResistancePriority:UILayoutPriorityFittingSizeLevel forAxis:UILayoutConstraintAxisHorizontal];
}

#pragma mark - 懒加载
- (UIView *)line {
    if (!_line) {
        _line = [[UIView alloc] init];
        _line.backgroundColor = [UIColor whiteColor];
        [self addSubview:_line];
    }
    return _line;
}

- (UILabel *)titleLab {
    if (!_titleLab) {
        _titleLab = [[UILabel alloc] init];
        _titleLab.textColor = [UIColor whiteColor];
        _titleLab.font = [YcoreFont systemFontOfSize:14];
        [self addSubview:_titleLab];
    }
    return _titleLab;
}

- (YcoreButton *)closeBtn {
    if (!_closeBtn) {
        _closeBtn = [[YcoreButton alloc] init];
        CGFloat height = Ycore_Height(12);
        _closeBtn.imageSize = CGSizeMake(height, height);
        _closeBtn.aligmentType = YcoreButtonContentAligmentTypeCenter;
        [_closeBtn setImage:[[YcoreResourcesBundleUtil sharedInstance] imageNamed:@"ycore_record_pop_close_white"] forState:UIControlStateNormal];
        [_closeBtn addTarget:self action:@selector(closeBtnClicked) forControlEvents:UIControlEventTouchUpInside];
        [self addSubview:_closeBtn];
    }
    return _closeBtn;
}

- (UILabel *)countDownLab {
    if (!_countDownLab) {
        _countDownLab = [[UILabel alloc] init];
        _countDownLab.font = [YcoreFont systemFontOfSize:14];
        _countDownLab.textColor = ycore_ColorHex(@"#FFC000");
        [self addSubview:_countDownLab];
    }
    return _countDownLab;
}
@end

@interface YcoreRecordTipPopAlertView ()

@property (nonatomic,strong) UILabel *messageLab;
@property (nonatomic,strong) YcoreButton *closeBtn;

@end

@implementation YcoreRecordTipPopAlertView

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.backgroundColor = ycore_ColorHex(@"#FDF6EC");
        [self setupView];
    }
    return self;
}

- (void)setMessage:(NSString *)message {
    self.messageLab.text = message;
}

- (void)closeBtnClicked {
    self.hidden = YES;
}

#pragma mark — 初始化页面
- (void)setupView
{
    [self.messageLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self);
        make.top.mas_equalTo(10);
        make.left.mas_equalTo(15);
        make.bottom.mas_equalTo(-10);
        make.height.mas_greaterThanOrEqualTo(30);
        make.right.equalTo(self.closeBtn.mas_left).offset(-15);
    }];
    
    [self.closeBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.and.centerY.equalTo(self);
        make.width.and.height.mas_equalTo(30);
    }];
}


#pragma mark - 懒加载
- (UILabel *)messageLab {
    if (!_messageLab) {
        _messageLab = [[UILabel alloc] init];
        _messageLab.numberOfLines = 0;
        _messageLab.font = [YcoreFont systemFontOfSize:14];
        _messageLab.textColor = ycore_ColorHex(@"#E6A23C");
        [self addSubview:_messageLab];
    }
    return _messageLab;
}
- (YcoreButton *)closeBtn {
    if (!_closeBtn) {
        _closeBtn = [[YcoreButton alloc] init];
        _closeBtn.imageSize = CGSizeMake(15, 15);
        UIImage *image = [[YcoreResourcesBundleUtil sharedInstance] imageNamed:@"ycore_hud_close"];
        [_closeBtn setImage:image forState:UIControlStateNormal];
        [self addSubview:_closeBtn];
        [_closeBtn addTarget:self action:@selector(closeBtnClicked) forControlEvents:UIControlEventTouchUpInside];
    }
    return _closeBtn;
}
@end
