//
//  YcoreReadyRecordViewController.m
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/4.
//

#import "YcoreReadyRecordViewController.h"

#import "WXApi.h"

#import "YcoreUserManager.h"
#import "YcoreShareManager.h"
#import "YcoreRTCUserManager.h"

///api
#import "YCOHttpManager.h"

///view
#import "UIButton+YcoreAdd.h"
#import "YcoreMessageAlert.h"
#import "YcoreAboutRecordAlert.h"
#import "YcoreReadyRecordConditionTableViewCell.h"
#import "YcoreReadyRecordStorgeSpaceTableViewCell.h"
#import "YcoreReadyRecordSelectedTypeTableViewCell.h"
#import "YcoreReadyRecordFunctionCheckTableViewCell.h"

///vc
#import "YcoreRecordViewController.h"

///logic
#import "YcoreReadyRecordLogic.h"
#import "YcoreTransactionDAO.h"

@interface YcoreReadyRecordViewController ()<UITableViewDataSource>

@property (nonatomic,strong) UITableView *tableView;
@property (nonatomic,strong) UIButton *startBtn;
@property (nonatomic,strong) NSArray<NSString *> *cellClassNames;

@property (nonatomic,copy) NSString *sdkAppId;
@property (nonatomic,copy) NSString *userSig;
@property (nonatomic,copy) NSString *roomId;
@property (nonatomic,copy) NSString *userId;

@property (nonatomic,strong) YcoreReadyRecordLogic *logic;

@end

@implementation YcoreReadyRecordViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    self.title = @"温馨提示";
    self.roomId = [self.logic createtRoomId];
    self.userId = [NSString stringWithFormat:@"%@_%@", Ycore_RTC_Identity_Agent, self.roomId];
    [self getShowAddress];
    [self setupView];
    
    
    [self chouldStartRecord];
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    [self.logic stopFunctionCheck];
}

#pragma mark ————— UITableViewDataSource —————
-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    return self.cellClassNames.count;
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    if (Ycore_ValidArrayCountGreaterNum(self.cellClassNames, indexPath.row)) {
        YcoreBaseTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:self.cellClassNames[indexPath.row] forIndexPath:indexPath];
        cell.backgroundColor = [UIColor whiteColor];
        cell.divLine.backgroundColor = Ycore_DivColor;
        cell.divInsets = UIEdgeInsetsMake(0, 18, 0, 18);
        cell.divLine.hidden = indexPath.row == self.cellClassNames.count - 1;
        if ([cell isKindOfClass:[YcoreReadyRecordSelectedTypeTableViewCell class]]) {
            YcoreReadyRecordSelectedTypeTableViewCell *typeCell = (YcoreReadyRecordSelectedTypeTableViewCell *)cell;
            Ycore_WeakSelf(self)
            typeCell.selectedBlock = ^(NSInteger index) {
                weakself.logic.isRTC = index;
            };
        }
        if ([cell isKindOfClass:[YcoreReadyRecordFunctionCheckTableViewCell class]]) {
            YcoreReadyRecordFunctionCheckTableViewCell *typeCell = (YcoreReadyRecordFunctionCheckTableViewCell *)cell;
            [typeCell reloadWithCheckResult:self.logic.checkResult];
            Ycore_WeakSelf(self)
            typeCell.startBlock = ^{
                [weakself.tableView scrollToRowAtIndexPath:indexPath atScrollPosition:UITableViewScrollPositionTop animated:NO];
                [weakself.logic startFunctionCheck];
            };
            typeCell.skipBlock = ^{
                [weakself.logic stopFunctionCheck];
            };
            typeCell.seeErrorBlock = ^(YcoreReadyRecordFunctionCheckResultModel * _Nonnull model) {
                [weakself showFunctionErrorWithResultModel:model];
            };
        }
        return cell;
    }
    return nil;
}

#pragma mark — method
- (void)startBtnClicked {
    self.logic.city = nil;
    [self goToRecord];
}

- (void)goToRecord {
        
        if (![self chouldStartRecord])
            return;
        
        if (!Ycore_ValidString(self.logic.city)) {
            [self getLocation];
            return;
        }
        
        if (!self.logic.isCheck){
            [self checkPrepareInfoOfRecord];
            return;
        }
        
        if (self.logic.isRTC) {
            [self showQuestionAlert];
        }
        else {
            [self pushRecordVC];
        }
    }

- (void)checkPrepareInfoOfRecord {
    [self.hud loadingWithMessage:@"权限校验中..."];
    Ycore_WeakSelf(self)
    [self.logic checkPrepareInfoOfRecordWithCompletion:^(YCOBaseError * _Nullable error) {
        if (error)
            [weakself.hud warningWithMessaege:error.localizedDescription];
        else {
            [weakself.hud dismiss];
            [weakself goToRecord];
        }
    }];
}

- (void)getLocation {
    [self.hud loadingWithMessage:@"定位中..."];
    
    Ycore_WeakSelf(self)
    [self.logic getLocationWithCompletion:^(YCOBaseError * _Nullable error) {
        if (error)
            [YcoreMessageAlert alert].title(@"获取定位失败").message(error.localizedDescription).confirmAction(@"重试", ^{
                [weakself getLocation];
            }).cancelAction(@"取消", ^{
                [weakself backBtnClicked];
            }).showAction();
        else
            [weakself goToRecord];
    }];
}

//是否显示地址信息
- (void)getShowAddress {
//    [self.hud loadingWithMessage:@"获取签名授权中..."];
    NSString *insuranceNo = [YcoreTransactionDAO getInsuranceNo:self.transactionId];
    Ycore_WeakSelf(self)
    [[YCOHttpManager sharedInstance] getIsShowAddres:insuranceNo success:^(NSDictionary * _Nonnull responseObject) {
        [weakself.hud dismiss];
        NSInteger content = [responseObject[YcoreResponseContentKey] integerValue];
        [YcoreUserManager sharedInstance].isShowAddress = content;
    } failure:^(YCOBaseError * _Nonnull error) {
        [weakself.hud warningWithMessaege:error.localizedDescription];
    }];
}
- (void)getRTCSign {
    
    [self.hud loadingWithMessage:@"获取签名授权中..."];
    Ycore_WeakSelf(self)
    [[YCOHttpManager sharedInstance] getSignWithUserId:self.userId success:^(NSDictionary * _Nonnull responseObject) {
        [weakself.hud dismiss];
        NSDictionary *content = responseObject[YcoreResponseContentKey];
        if (Ycore_ValidDictionary(content)) {
            weakself.sdkAppId = content[@"sdkAppId"];
            weakself.userSig = content[@"userSig"];
            [weakself showShareAlert];
        }
        else {
            [weakself.hud warningWithMessaege:@"获取通话签名信息失败"];
        }
        
    } failure:^(YCOBaseError * _Nonnull error) {
        [weakself.hud warningWithMessaege:error.localizedDescription];
    }];
}

- (void)showQuestionAlert {
    YcoreQuestionAlert *alert = [[YcoreQuestionAlert alloc] init];
    [alert setTitle:@"提示"];
    [alert setQuestions:self.questionList];
    
    Ycore_WeakSelf(self)
    alert.sureBlock = ^(YcoreRecordSceneType type) {
        [[YcoreRTCUserManager sharedInstance] updateUserWithScene:type localUserId:weakself.userId];
        [weakself getRTCSign];
    };
    [alert show];
}

- (void)showShareAlert {
    YcoreShareAlert *alert = [[YcoreShareAlert alloc] init];
    [alert setTitle:@"通话编号"];
    NSString *message = [NSString stringWithFormat:@"本次通话编号为：%@\n（直接发送给客户或分享至客户微信）", _roomId];
    [alert setMessage:message];
    
    YcoreShareAlertAction *policyHolderAction = [[YcoreShareAlertAction alloc] init];
    policyHolderAction.style = YcoreShareAlertActionStyleValue2;
    policyHolderAction.insets = UIEdgeInsetsMake(0, 15, 0, 15);
    policyHolderAction.title = @"分享至客户1";
    policyHolderAction.actionBlock = ^{
        [self shareWithType:YcoreRTCIdentityType_Policyholder];
    };
    
    YcoreShareAlertAction *insuredAction = [[YcoreShareAlertAction alloc] init];
    insuredAction.style = YcoreShareAlertActionStyleValue2;
    insuredAction.insets = UIEdgeInsetsMake(0, 15, 0, 15);
    insuredAction.title = @"分享至客户2";
    insuredAction.actionBlock = ^{
        [self shareWithType:YcoreRTCIdentityType_Insured];
    };
    
    YcoreShareAlertAction *rtcAction = [[YcoreShareAlertAction alloc] init];
    rtcAction.style = YcoreShareAlertActionStyleValue3;
    rtcAction.insets = UIEdgeInsetsMake(0, 30, 0, 30);
    rtcAction.title = @"发起通话";
    rtcAction.autoDismiss = YES;
    rtcAction.actionBlock = ^{
        [self pushRecordVC];
    };
    
    switch ([YcoreRTCUserManager sharedInstance].sceneType) {
            ///与投保人在一起
        case YcoreRecordSceneType_AgentAndPolicyholderAreTogether:
            [alert addAction:insuredAction];
            break;
            ///与被保人在一起
        case YcoreRecordSceneType_AgentAndInsuredAreTogether:
            [alert addAction:policyHolderAction];
            break;
            ///投被保人在一起（或为同一人）
        case YcoreRecordSceneType_PolicyholderAndInsuredAreTogether:
            policyHolderAction.title = @"分享至微信";
            [alert addAction:policyHolderAction];
            break;
            ///三者都不在一起
        case YcoreRecordSceneType_AllNotTogether:
            policyHolderAction.insets = UIEdgeInsetsMake(0, 7, 0, 7);
            insuredAction.insets = UIEdgeInsetsMake(0, 7, 0, 7);
            rtcAction.insets = UIEdgeInsetsMake(0, 10, 0, 10);
            [alert addAction:policyHolderAction];
            [alert addAction:insuredAction];
            break;
            
        default:
            break;
    }
    
    [alert addAction:rtcAction];
    [alert show];
}

- (void)pushRecordVC {
    YcoreRecordViewController *vc = [[YcoreRecordViewController alloc] init];
    vc.transactionId = self.transactionId;
    vc.startDuration = self.startDuration;
    vc.tipJsonString = self.tip;
    vc.isRTC = self.logic.isRTC;
    vc.needNetDate = YES;
    vc.needLocation = YES;
    if (self.logic.isRTC) {
        vc.roomId = self.roomId;
        vc.sdkAppId = self.sdkAppId;
        vc.userSig = self.userSig;
        vc.userId = self.userId;
    }
    else {
        [[YcoreRTCUserManager sharedInstance] updateUserWithScene:YcoreRecordSceneType_Local localUserId:self.userId];
    }
    
    Ycore_WeakSelf(self)
    vc.backBlock = ^{
        [weakself backBtnClicked];
    };
    vc.modalPresentationStyle = UIModalPresentationFullScreen;
    [self presentViewController:vc animated:YES completion:nil];
}




- (void)shareWithType:(YcoreRTCIdentityType)type {
    if ([WXApi isWXAppInstalled]) {
        [[YcoreShareManager sharedInstance] shareWithRoomId:self.roomId toUser:type];
    }
    else
    {
        [self.hud warningWithMessaege:@"您尚未安装微信,无法分享"];
    }
}

- (NSArray *)questionList {
    NSArray *types = nil;
    if (!self.logic.isRTC)
        return nil;
    
    if (self.logic.policyRtc && self.logic.insureRtc) {
        types = @[@(YcoreRecordSceneType_AgentAndPolicyholderAreTogether),
                @(YcoreRecordSceneType_AgentAndInsuredAreTogether),
                @(YcoreRecordSceneType_PolicyholderAndInsuredAreTogether),
                @(YcoreRecordSceneType_AllNotTogether)];
    }
    else if (self.logic.policyRtc && !self.logic.insureRtc) {
        types = @[@(YcoreRecordSceneType_AgentAndInsuredAreTogether),
                @(YcoreRecordSceneType_PolicyholderAndInsuredAreTogether)];
    }
    else if (!self.logic.policyRtc && self.logic.insureRtc) {
        types = @[@(YcoreRecordSceneType_AgentAndPolicyholderAreTogether),
                @(YcoreRecordSceneType_PolicyholderAndInsuredAreTogether)];
    }
    
    NSMutableArray *arr = [NSMutableArray array];
    for (NSInteger i = 0; i < types.count; i++) {
        YcoreBeforeRecordQuestionTableViewCellModel *model = [YcoreBeforeRecordQuestionTableViewCellModel new];
        model.type = (YcoreRecordSceneType)[types[i] integerValue];
        [arr addObject:model];
    }
    
    return [arr copy];
}

- (void)showFunctionErrorWithResultModel:(YcoreReadyRecordFunctionCheckResultModel *)model {
    BOOL isAuthor = NO;
    NSString *message = model.error.localizedDescription;
    switch (model.error.errorType) {
        case YcoreBaseErrorType_ReadyRecordFunctionCheck_Authorization_Camera_Unavailable:
        case YcoreBaseErrorType_ReadyRecordFunctionCheck_Authorization_Microphone_Unavailable:
            isAuthor = YES;
            break;
            
        default:
            break;
    }
    
    Ycore_WeakSelf(self)
    NSString *title = [NSString stringWithFormat:@"%@不合格", model.title];
    NSString *actionText = isAuthor ? @"去设置" : @"确认";
    YcoreMessageAlert *alert = [YcoreMessageAlert alert].title(title).message(message);
    
    if (isAuthor) alert.cancelAction(@"取消", ^{
    });
    
    alert.confirmAction(actionText, ^{
        if (isAuthor) [weakself.logic gotoAuthorSetting];
    });
    
    alert.showAction();
}

/** 判断是否满足开启录制的基本条件 */
- (BOOL)chouldStartRecord {
    
    BOOL res = YES;
    
    ///剩余可用存储空间（单位：G）
    float freeSize = [YcoreDeviceUtil getDeviceAvalibleDiskSize]/1000.0;
    
    Ycore_WeakSelf(self)
    if (![self.logic isOKOfCurrentBatteryLevel]) {
        res = NO;
        [YcoreMessageAlert alert].title(@"温馨提示").message(@"请充足电量，电量低于5%将不能开启录制；").confirmAction(@"确定", ^{
            [weakself backBtnClicked];
        }).showAction();
    }
    else if (freeSize < 2.0) {
        res = NO;
        
        [YcoreMessageAlert alert].title(@"温馨提示").message(@"当前可用存储空间小于2048M不能开启录制；").confirmAction(@"确定", ^{
            [weakself backBtnClicked];
        }).showAction();
    }
    
    return res;
}

- (void)updateStartBtnaUserInteractionEnabled {
#ifdef DEBUG
    self.startBtn.yc_enable = YES;
#else
    self.startBtn.yc_enable = [self.logic isOKOfCurrentBatteryLevel] && [self.logic isOKOfFunctionCheck];
#endif
}


#pragma mark — 初始化页面
- (void)setupView
{
    self.cellClassNames = @[@"YcoreReadyRecordConditionTableViewCell", @"YcoreReadyRecordStorgeSpaceTableViewCell", @"YcoreReadyRecordSelectedTypeTableViewCell", @"YcoreReadyRecordFunctionCheckTableViewCell"];
    
    [self.tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(13);
        make.left.mas_equalTo(9);
        make.centerX.equalTo(self.view);
        make.bottom.equalTo(self.startBtn.mas_top).offset(-10);
    }];
    
    [self.startBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(18);
        make.centerX.equalTo(self.view);
        make.height.mas_equalTo(Ycore_Height(40));
        make.bottom.mas_equalTo(-13 - Ycore_BottomHeight);
    }];
    
    [self.tableView reloadData];
    
    [self updateStartBtnaUserInteractionEnabled];
}

#pragma mark - 懒加载
- (UITableView *)tableView {
    if (!_tableView) {
        _tableView = [[UITableView alloc] init];
        _tableView.dataSource = self;
        _tableView.estimatedRowHeight = 100;
        _tableView.rowHeight = UITableViewAutomaticDimension;
        _tableView.tableFooterView = [[UIView alloc] init];
        _tableView.backgroundColor = [UIColor clearColor];
        _tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
        [self.cellClassNames enumerateObjectsUsingBlock:^(NSString *  _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
            [_tableView registerClass:NSClassFromString(obj) forCellReuseIdentifier:obj];
        }];
        
        [self.view addSubview:_tableView];
    }
    return _tableView;
}

- (UIButton *)startBtn {
    if (!_startBtn) {
        _startBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        _startBtn.backgroundColor = Ycore_MainColor;
        _startBtn.layer.cornerRadius = 5;
        _startBtn.layer.masksToBounds = YES;
        _startBtn.titleLabel.font = [YcoreFont systemFontOfSize:16];
        [_startBtn setTitle:@"开始录制" forState:UIControlStateNormal];
        [_startBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        [_startBtn addTarget:self action:@selector(startBtnClicked) forControlEvents:UIControlEventTouchUpInside];
        [self.view addSubview:_startBtn];
    }
    return _startBtn;
}

- (YcoreReadyRecordLogic *)logic {
    if (!_logic) {
        _logic = [[YcoreReadyRecordLogic alloc] init];
        Ycore_WeakSelf(self)
        _logic.checkProgressUpdatedBlock = ^{
            [weakself.tableView reloadData];
            [weakself updateStartBtnaUserInteractionEnabled];
        };
        
        _logic.showLoadingHudBlock = ^(NSString * _Nonnull text, YcoreReadyRecordFunctionCheckType type) {
            if (type == YcoreReadyRecordFunctionCheckType_asr)
                [weakself.hud gifName:@"ycore_asr_loding" message:text];
            else
                [weakself.hud loadingWithMessage:text];
        };
        
        _logic.hiddenHudBlock = ^{
            [weakself.hud dismiss];
        };
    }
    return _logic;
}

@end
