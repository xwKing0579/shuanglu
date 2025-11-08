//
//  YcoreAboutRecordAlert.m
//  YcoreVideoCapture
//
//  Created by glw on 2021/3/9.
//  Copyright © 2021 苟欣. All rights reserved.
//

#import "YcoreAboutRecordAlert.h"
#import "UIButton+YcoreAdd.h"

@implementation YcoreAboutRecordAlert

- (instancetype)init {
    self = [super init];
    if (self) {
        self.duration = 0;
    }
    return self;
}

- (void)setupView {
    [super setupView];
    [self.contentView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.and.centerY.equalTo(self);
        make.left.mas_equalTo(15);
    }];
    
    [self.titleLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.and.left.and.right.equalTo(self.contentView);
        make.height.mas_equalTo(60);
    }];
    
    [self.closeBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.and.bottom.and.top.equalTo(self.titleLab);
        make.width.equalTo(self.closeBtn.mas_height);
    }];
    
    [self.line mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.and.right.and.left.equalTo(self.titleLab);
        make.height.mas_equalTo(1);
    }];
}

- (void)setTitle:(NSString *)title {
    self.titleLab.text = title;
}

- (void)closeBtnClicked {
    [self dismiss];
}

#pragma mark - 懒加载
- (UIView *)contentView {
    if (!_contentView) {
        _contentView = [[UIView alloc] init];
        _contentView.backgroundColor = [UIColor whiteColor];
        _contentView.layer.cornerRadius = 5;
        _contentView.layer.masksToBounds = YES;
        [self addSubview:_contentView];
    }
    return _contentView;;
}

- (UILabel *)titleLab {
    if (!_titleLab) {
        _titleLab = [[UILabel alloc] init];
        _titleLab.font = [UIFont boldSystemFontOfSize:16];
        _titleLab.textColor = [UIColor yc_colorWithHexString:@"#383838"];
        _titleLab.textAlignment = NSTextAlignmentCenter;
        [self.contentView addSubview:_titleLab];
    }
    return _titleLab;
}

- (UIButton *)closeBtn {
    if (!_closeBtn) {
        _closeBtn = [UIButton buttonWithType:UIButtonTypeCustom];
//        _closeBtn.hidden = YES;
        [_closeBtn addTarget:self action:@selector(closeBtnClicked) forControlEvents:UIControlEventTouchUpInside];
        [self.contentView addSubview:_closeBtn];
        
        UIImage *image = [[YcoreResourcesBundleUtil sharedInstance] imageNamed:@"ycore_hud_close"];
        UIImageView *imageView = [[UIImageView alloc] initWithImage:image];
        imageView.contentMode = UIViewContentModeScaleAspectFit;
        [_closeBtn addSubview:imageView];
        [imageView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerX.and.centerY.equalTo(_closeBtn);
            make.width.and.width.mas_equalTo(15);
        }];
    }
    return _closeBtn;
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

#pragma mark —---------------------------------------------- RTC分享弹框
@interface YcoreShareAlert ()

@property (nonatomic,strong) UILabel *messageLab;
@property (nonatomic,strong) UIView *actionView;

@property (nonatomic,strong) NSMutableArray *actionList;

@end
@implementation YcoreShareAlert

- (void)setMessage:(NSString *)message {
    self.messageLab.text = message;
}

- (void)addAction:(YcoreShareAlertAction *)action {
    if ([action isKindOfClass:[YcoreShareAlertAction class]]) {
        [self.actionList addObject:action];
    }
}

- (void)setupView {
    [super setupView];
    
    [self.messageLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.titleLab.mas_bottom).offset(30);
        make.left.mas_equalTo(20);
        make.centerX.equalTo(self.contentView);
    }];
    
    BOOL hasAction = Ycore_ValidArray(self.actionList);
    [self.actionView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.messageLab.mas_bottom).offset(hasAction ? 30 : 0);
        make.height.mas_equalTo(hasAction ? 40 : 0);
        make.centerX.equalTo(self.contentView);
        make.left.mas_equalTo(20);
        make.bottom.mas_equalTo(-20);
    }];
    
    [self updateActionBtn];
}

- (void)updateActionBtn {
    
    [self.actionView.subviews makeObjectsPerformSelector:@selector(removeFromSuperview)];
    
    if (Ycore_ValidArray(self.actionList)) {
        [self layoutIfNeeded];
        CGFloat width = Ycore_ScreenWidth - 15 * 2 - 20 * 2;
        CGFloat height = 40;
        __block CGFloat totalActionWidth = 0;
        [self.actionList enumerateObjectsUsingBlock:^(YcoreShareAlertAction * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
            totalActionWidth += [obj getActionWidth];
        }];
        
        CGFloat space = (width - totalActionWidth)/(self.actionList.count + 1);
        
        UIButton *preBtn = nil;
        for (NSInteger i = 0; i < self.actionList.count; i++) {
            YcoreShareAlertAction *action = self.actionList[i];
            UIButton *btn = [UIButton buttonWithType:UIButtonTypeCustom];
            btn.tag = 100 + i;
            [btn addTarget:self action:@selector(actionBtnClicked:) forControlEvents:UIControlEventTouchUpInside];
            
            UIColor *textColor = [UIColor blackColor];
            ///样式
            switch (action.style) {
                case YcoreShareAlertActionStyleValue1:
                    btn.layer.cornerRadius = 5;
                    btn.layer.masksToBounds = YES;
                    btn.layer.borderWidth = 1;
                    btn.backgroundColor = [UIColor yc_colorWithHexString:@"#FFF1EF"];
                    btn.layer.borderColor = [UIColor yc_colorWithHexString:@"#FE6150"].CGColor;
                    textColor = [UIColor yc_colorWithHexString:@"#FE6150"];
                    break;
                case YcoreShareAlertActionStyleValue2:
                    btn.layer.cornerRadius = 5;
                    btn.layer.masksToBounds = YES;
                    btn.layer.borderWidth = 1;
                    btn.backgroundColor = [UIColor yc_colorWithHexString:@"#FFEDF2"];
                    btn.layer.borderColor = Ycore_MainColor.CGColor;
                    textColor = Ycore_MainColor;
                    break;
                case YcoreShareAlertActionStyleValue3:
                    btn.layer.cornerRadius = 5;
                    btn.layer.masksToBounds = YES;
                    btn.backgroundColor = Ycore_MainColor;
                    textColor = [UIColor whiteColor];
                    break;
                    
                default:
                    break;
            }
            
            ///长度
            CGFloat btnWidth = [action getActionWidth];
            btnWidth = MIN(width, btnWidth);
            [self.actionView addSubview:btn];
            
            ///title
            UILabel *titleLab = [[UILabel alloc] init];
            titleLab.font = [UIFont systemFontOfSize:13];
            titleLab.textAlignment = NSTextAlignmentCenter;
            titleLab.textColor = textColor;
            titleLab.text = action.title;
            [btn addSubview:titleLab];
            [titleLab mas_makeConstraints:^(MASConstraintMaker *make) {
                make.edges.equalTo(btn).insets(action.insets);
            }];
            
            [btn mas_makeConstraints:^(MASConstraintMaker *make) {
                make.height.mas_equalTo(height);
                make.width.mas_equalTo(btnWidth);
                make.top.and.bottom.equalTo(self.actionView);
                if (preBtn) {
                    make.left.equalTo(preBtn.mas_right).offset(space);
                }
                else {
                    make.left.mas_equalTo(space);
                }
            }];
            preBtn = btn;
        }
    }
}

- (void)actionBtnClicked:(UIButton *)sender {
    NSInteger index = sender.tag - 100;
    if (Ycore_ValidArrayCountGreaterNum(self.actionList, index)) {
        YcoreShareAlertAction *action = self.actionList[index];
        if (action.actionBlock) action.actionBlock();
        if (action.autoDismiss) [self dismiss];
    }
}

#pragma mark - 懒加载
- (UILabel *)messageLab {
    if (!_messageLab) {
        _messageLab = [[UILabel alloc] init];
        _messageLab.font = [UIFont systemFontOfSize:14];
        _messageLab.textColor = [UIColor yc_colorWithHexString:@"#4D4D4D"];
        _messageLab.textAlignment = NSTextAlignmentCenter;
        _messageLab.numberOfLines = 0;
        [self.contentView addSubview:_messageLab];
    }
    return _messageLab;
}

- (UIView *)actionView {
    if (!_actionView) {
        _actionView = [[UIView alloc] init];
        [self.contentView addSubview:_actionView];
    }
    return _actionView;
}

- (NSMutableArray *)actionList {
    if (!_actionList) {
        _actionList = [NSMutableArray array];
    }
    return _actionList;
}
@end

@implementation YcoreShareAlertAction

- (CGFloat)getActionWidth {
    CGFloat width = [self.title boundingRectWithSize:CGSizeMake(MAXFLOAT, 20) options:NSStringDrawingUsesFontLeading | NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName : [UIFont systemFontOfSize:13]} context:nil].size.width + self.insets.left + self.insets.right;
    return ceil(width);
}

@end

#pragma mark —---------------------------------------------- 开始录制前的问题弹框
@interface YcoreQuestionAlert ()<UITableViewDataSource, UITableViewDelegate>

@property (nonatomic,strong) UITableView *tableView;
@property (nonatomic,strong) UIButton *sureBtn;
@property (nonatomic,strong) NSMutableArray *questionList;
@property (nonatomic,assign) NSInteger selectedIndex;

@end
@implementation YcoreQuestionAlert

- (void)setQuestions:(NSArray<YcoreBeforeRecordQuestionTableViewCellModel *> *)questions {
    _selectedIndex = NSNotFound;
    [self.questionList removeAllObjects];
    if (Ycore_ValidArray(questions)) {
        for (YcoreBeforeRecordQuestionTableViewCellModel *obj in questions) {
            if ([obj isKindOfClass:[YcoreBeforeRecordQuestionTableViewCellModel class]]) {
                [self.questionList addObject:[obj copy]];
                if (obj.selected) self.selectedIndex = [questions indexOfObject:obj];
            }
        }
    }
    [self updateTableViewHeight];
}

- (void)setSelectedIndex:(NSInteger)selectedIndex {
    _selectedIndex = selectedIndex;
    self.sureBtn.yc_enable = YES;
}

- (void)setupView {
    [super setupView];
    
    [self.tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.titleLab.mas_bottom);
        make.left.and.right.equalTo(self.contentView);
    }];
    
    [self.sureBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.tableView.mas_bottom).offset(15);
        make.centerX.equalTo(self.contentView);
        make.bottom.mas_equalTo(-15);
        make.height.mas_equalTo(40);
        make.width.mas_equalTo(150);
    }];
    
}

- (void)sureBtnClicked {
    if (Ycore_ValidArrayCountGreaterNum(self.questionList, self.selectedIndex)) {
        YcoreBeforeRecordQuestionTableViewCellModel *model = self.questionList[self.selectedIndex];
        if (self.sureBlock) self.sureBlock(model.type);
    }
    [self dismiss];
}

- (void)updateTableViewHeight {
    CGFloat contentHeight = self.questionList.count * self.tableView.rowHeight;
    CGFloat maxHeight = Ycore_ScreenHeight - 50/*tableView的顶部间距*/ - 80/*tableView的底部间距*/ - 100/*tableView父视图的上下边距总和*/;
    CGFloat tableViewHeight = MIN(contentHeight, maxHeight);
    [self.tableView mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.titleLab.mas_bottom);
        make.left.and.right.equalTo(self.contentView);
        make.height.mas_equalTo(tableViewHeight);
    }];
}

#pragma mark ————— UITableViewDataSource —————
-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    return self.questionList.count;
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    YcoreBeforeRecordQuestionTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"YcoreBeforeRecordQuestionTableViewCell" forIndexPath:indexPath];
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    if (Ycore_ValidArrayCountGreaterNum(self.questionList, indexPath.row)) {
        [cell setModel:self.questionList[indexPath.row]];
    }
    return cell;
}

#pragma mark - UITableViewDelegate
-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    if (Ycore_ValidArrayCountGreaterNum(self.questionList, indexPath.row)) {
        YcoreBeforeRecordQuestionTableViewCellModel *cellModel = self.questionList[indexPath.row];
        if (cellModel.selected) {
            return;
        }
        [self.questionList enumerateObjectsUsingBlock:^(YcoreBeforeRecordQuestionTableViewCellModel *  _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
            obj.selected = NO;
        }];
        cellModel.selected = YES;
        self.selectedIndex = indexPath.row;
        
        [self.tableView reloadData];
    }
}

#pragma mark - 懒加载
- (UITableView *)tableView {
    if (!_tableView) {
        _tableView  = [[UITableView alloc] init];
        _tableView.dataSource = self;
        _tableView.delegate = self;
        _tableView.rowHeight = 60;
        _tableView.allowsMultipleSelection = YES;
        _tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
        [_tableView registerClass:[YcoreBeforeRecordQuestionTableViewCell class] forCellReuseIdentifier:@"YcoreBeforeRecordQuestionTableViewCell"];
        [self.contentView addSubview:_tableView];
    }
    return _tableView;
}

- (UIButton *)sureBtn {
    if (!_sureBtn) {
        _sureBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        _sureBtn.layer.cornerRadius = 5;
        _sureBtn.layer.masksToBounds = YES;
        _sureBtn.backgroundColor = Ycore_MainColor;
        _sureBtn.yc_enable = NO;
        [_sureBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        [_sureBtn setTitle:@"确认" forState:UIControlStateNormal];
        [_sureBtn addTarget:self action:@selector(sureBtnClicked) forControlEvents:UIControlEventTouchUpInside];
        [self.contentView addSubview:_sureBtn];
    }
    return _sureBtn;
}

- (NSMutableArray *)questionList {
    if (!_questionList) {
        _questionList = [NSMutableArray array];
    }
    return _questionList;
}
@end

@interface YcoreBeforeRecordQuestionTableViewCell ()

@property (nonatomic,strong) UILabel *textLab;
@property (nonatomic,strong) UIImageView *stateImageView;
@property (nonatomic,strong) UIView *line;

@end
@implementation YcoreBeforeRecordQuestionTableViewCell

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        [self setupView];
    }
    return self;
}

- (void)setModel:(YcoreBeforeRecordQuestionTableViewCellModel *)model {
    self.textLab.text = model.title;
    NSString *imageName = model.selected ? @"ycore_record_condition_check" : @"ycore_record_condition_unCheck";
    UIImage *image = [[YcoreResourcesBundleUtil sharedInstance] imageNamed:imageName];
    if (model.selected) {
        image = [image imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
    }
    self.stateImageView.image = image;
}

#pragma mark — 初始化页面
- (void)setupView
{
    [self.textLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.contentView);
        make.left.mas_equalTo(20);
        make.right.mas_equalTo(self.contentView).mas_offset(-50);
        make.top.mas_equalTo(15);
    }];
    
    [self.stateImageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.mas_equalTo(-20);
        make.centerY.equalTo(self.contentView);
        make.width.and.height.mas_equalTo(30);
    }];
    
    [self.line mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.and.left.and.right.equalTo(self.contentView);
        make.height.mas_equalTo(1);
    }];
}
#pragma mark - 懒加载
- (UILabel *)textLab {
    if (!_textLab) {
        _textLab = [[UILabel alloc] init];
        _textLab.font = [UIFont systemFontOfSize:15];
        _textLab.adjustsFontSizeToFitWidth = YES;
        _textLab.textColor = [UIColor yc_colorWithHexString:@"#4D4D4D"];
        [self.contentView addSubview:_textLab];
    }
    return _textLab;
}

- (UIImageView *)stateImageView {
    if (!_stateImageView) {
        _stateImageView = [[UIImageView alloc] init];
        _stateImageView.tintColor = Ycore_MainColor;
        _stateImageView.contentMode = UIViewContentModeScaleAspectFit;
        [self.contentView addSubview:_stateImageView];
    }
    return _stateImageView;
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

@implementation YcoreBeforeRecordQuestionTableViewCellModel

- (NSString *)title {
    switch (self.type) {
        case YcoreRecordSceneType_Local:
            return @"本地录制";
            break;
        case YcoreRecordSceneType_AgentAndPolicyholderAreTogether:
            return @"本人与客户1在一起 ";
            break;
        case YcoreRecordSceneType_AgentAndInsuredAreTogether:
            return @"本人与客户2在一起";
            break;
        case YcoreRecordSceneType_PolicyholderAndInsuredAreTogether:
            return @"客户1与客户2在一起（或为同一人）个贷、保险适用";
            break;
        case YcoreRecordSceneType_AllNotTogether:
            return @"本人与客户1、客户2均不在一起";
            break;
            
        default:
            return nil;
            break;
    }
}

- (id)copy {
    YcoreBeforeRecordQuestionTableViewCellModel *model = [[YcoreBeforeRecordQuestionTableViewCellModel alloc] init];
    model.selected = self.selected;
    model.type = self.type;
    return model;
}
@end
