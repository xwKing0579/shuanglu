//
//  YcoreSettingLogic.m
//  YcoreRecordSDK
//
//  Created by glw on 2021/6/25.
//

#import "YcoreSettingLogic.h"

#import "YcoreNotificationConfig.h"

///manager
#import "YCOTTSManager.h"
#import "YCOHttpManager.h"
#import "YcoreUserManager.h"

///view
#import "LEEAlert.h"
#import "YcoreSettingTableViewCell.h"

///model
#import "YcoreSetMenuModel.h"

@interface YcoreSettingLogic ()

@property (nonatomic,strong) NSArray<YcoreSetMenuModel *> *menuList;
@property (nonatomic,strong) NSArray *dataSource;

@property (nonatomic,strong) YCOTTSManager *ttsManager;

@end

@implementation YcoreSettingLogic

- (instancetype)init {
    self = [super init];
    if (self) {
        [self reload];
    }
    return self;
}

#pragma mark —---------------------------------------------- Public
- (void)chooseTTSVoice {
    [self showChooseTTSVoiceAlert];
}

- (void)chooseTTSSpeed {
    [self showChooseTTSSpeedAlert];
}

/** 试听 */
- (void)tryTTSWithCompletion:(YcoreRecordCompletion)completion {
    self.ttsFinishedBlock = completion;
    NSString *speedTitle = [YCOTTSManager titleWithSpeedType:[YcoreUserManager sharedInstance].ttsSpeed];
    NSString *voiceTitle = [YCOTTSManager titleWithVoiceType:[YcoreUserManager sharedInstance].ttsVoiceRole];
    self.ttsManager.speakString = [NSString stringWithFormat:@"当前语音语速：%@，语音角色：%@", speedTitle, voiceTitle];
    [self.ttsManager startSpeak];
}

- (void)stopTTS {
    [self.ttsManager stopSpeak];
}

- (void)logout {
    [[YcoreUserManager sharedInstance] deleteLoginInfo];
    [[NSNotificationCenter defaultCenter] postNotificationName:YcoreLoginStateDidChangeNotification object:nil];
}

- (void)refreshWithCompletion:(YcoreRecordCompletion)completion {
    
    __block YCOBaseError *err = nil;
    dispatch_group_t group = dispatch_group_create();
    
    dispatch_group_enter(group);
    [self getMenuListWithCompletion:^(YCOBaseError * _Nullable error) {
        if (!err && error) err = error;
        dispatch_group_leave(group);
    }];
    
    dispatch_group_enter(group);
    [[YcoreUserManager sharedInstance] getConfigWithCompletion:^(NSError * _Nullable error) {
        if (!err && error) err = [[YCOBaseError alloc] initWithErrorType:YcoreBaseErrorType_Null localizedDesc:error.localizedDescription];
        dispatch_group_leave(group);
    }];
    
    dispatch_group_notify(group, dispatch_get_main_queue(), ^{
        if (completion) completion(err);
    });
}

#pragma mark —---------------------------------------------- Private
- (void)getMenuListWithCompletion:(YcoreRecordCompletion)completion {
    Ycore_WeakSelf(self)
    [[YCOHttpManager sharedInstance] getSetMenuListWithSuccess:^(NSArray * _Nonnull array) {
        weakself.menuList = [NSArray yy_modelArrayWithClass:[YcoreSetMenuModel class] json:array];
        [weakself reload];
        if (completion) completion(nil);
    } failure:^(YCOBaseError * _Nonnull error) {
        weakself.menuList = nil;
        [weakself reload];
        if (completion) completion(error);
    }];
}

- (void)reload {
    Ycore_WeakSelf(self)
    
    /** 第一组 */
    NSMutableArray *firSection = [NSMutableArray array];
    
//    ///仅WIFI上传
//    YcoreSettingTableViewCellModel *wifiCellModel = [[YcoreSettingTableViewCellModel alloc] init];
//    wifiCellModel.title = @"仅WIFI上传";
//    wifiCellModel.imageName = @"ycore_setting_wifi";
//    wifiCellModel.cellStyle = YcoreSettingTableViewCellStyleSwitch;
//    wifiCellModel.switchBlock = ^(BOOL isOn) {
//        [YcoreUserManager sharedInstance].onlyUploadInWifi = isOn;
//        [[NSNotificationCenter defaultCenter] postNotificationName:YcoreOnlyUploadInWifiNotification object:nil];
//    };
//    [firSection addObject:wifiCellModel];
    
    ///菜单列表
    if (Ycore_ValidArray(self.menuList)) {
        [self.menuList enumerateObjectsUsingBlock:^(YcoreSetMenuModel * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
            
            NSString *url = obj.skipUrl;
            if ([obj.text containsString:@"证件上传"]) {
                url = [NSString stringWithFormat:@"%@?account=%@", obj.skipUrl, [YcoreUserManager sharedInstance].account];
            }
            
            YcoreSettingTableViewCellModel *cellModel = [[YcoreSettingTableViewCellModel alloc] init];
            cellModel.title = obj.text;
            cellModel.imageUrl = obj.iconUrl;
            cellModel.skipUrl = url;
            [firSection addObject:cellModel];
        }];
    }
    
    /** 第二组 */
    NSMutableArray *secSection = [NSMutableArray array];
    NSArray *titles = @[@"语音角色",
                        @"语音速度",
                        @"试听"];
    NSArray *imageNames = @[@"ycore_setting_voice_role",
                            @"ycore_setting_voice_speed",
                            @"ycore_setting_voice_try"];
    
    [titles enumerateObjectsUsingBlock:^(NSString * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        YcoreSettingTableViewCellModel *cellModel = [[YcoreSettingTableViewCellModel alloc] init];
        cellModel.title = obj;
        switch (idx) {
            case 0:
                cellModel.detail = [YCOTTSManager titleWithVoiceType:[YcoreUserManager sharedInstance].ttsVoiceRole];
                break;
            case 1:
                cellModel.detail = [YCOTTSManager titleWithSpeedType:[YcoreUserManager sharedInstance].ttsSpeed];
                break;
                
            default:
                break;
        }
        if (Ycore_ValidArrayCountGreaterNum(imageNames, idx)) {
            cellModel.imageName = imageNames[idx];
        }
        [secSection addObject:cellModel];
    }];
    
    /** 第三组 */
    NSMutableArray *forthSection = [NSMutableArray array];
    YcoreSettingTableViewCellModel *cellModel = [[YcoreSettingTableViewCellModel alloc] init];
    cellModel.title = @"版本号";
    cellModel.detail = [YcoreDeviceUtil getAppVersion];
    cellModel.imageName = @"ycore_setting_version";
    cellModel.cellStyle = YcoreSettingTableViewCellStyleDetail;
    [forthSection addObject:cellModel];
    
    NSMutableArray *fifthSection = [NSMutableArray array];
    YcoreSettingTableViewCellModel *logCellModel = [[YcoreSettingTableViewCellModel alloc] init];
    logCellModel.title = @"日志文件";
    logCellModel.imageName = @"ycore_setting_log";
    logCellModel.cellStyle = YcoreSettingTableViewCellStyleNext;
    [fifthSection addObject:logCellModel];
    
    self.dataSource = @[firSection, secSection, forthSection, fifthSection];
}

#pragma mark — TTS

/** 选择语速 */
- (void)showChooseTTSSpeedAlert {
    Ycore_WeakSelf(self)
    [LEEAlert actionsheet].config.LeeTitle(@"选择语速").LeeAction([YCOTTSManager titleWithSpeedType:YcoreTTSSSpeedType_VerySlow], ^{
        [weakself chooseTTSSpeedHandler:YcoreTTSSSpeedType_VerySlow];
    }).LeeAction([YCOTTSManager titleWithSpeedType:YcoreTTSSSpeedType_Slow], ^{
        [weakself chooseTTSSpeedHandler:YcoreTTSSSpeedType_Slow];
        
    }).LeeAction([YCOTTSManager titleWithSpeedType:YcoreTTSSSpeedType_Normal], ^{
        [weakself chooseTTSSpeedHandler:YcoreTTSSSpeedType_Normal];
        
    }).LeeAction([YCOTTSManager titleWithSpeedType:YcoreTTSSSpeedType_Fast], ^{
        [weakself chooseTTSSpeedHandler:YcoreTTSSSpeedType_Fast];
        
    }).LeeAction([YCOTTSManager titleWithSpeedType:YcoreTTSSSpeedType_VeryFast], ^{
        [weakself chooseTTSSpeedHandler:YcoreTTSSSpeedType_VeryFast];
        
    }).LeeCancelAction(@"取消", ^{
        
    }).LeeSupportedInterfaceOrientations(UIInterfaceOrientationMaskPortrait).LeeShow();
}

/** 选择语音角色 */
- (void)showChooseTTSVoiceAlert {
    Ycore_WeakSelf(self)
    [LEEAlert actionsheet].config.LeeTitle(@"选择语音角色").LeeAction([YCOTTSManager titleWithVoiceType:YcoreTTSSVoiceType_Default], ^{
        [weakself chooseTTSVoiceHandler:YcoreTTSSVoiceType_Default];
        
    }).LeeAction([YCOTTSManager titleWithVoiceType:YcoreTTSSVoiceType_1], ^{
        [weakself chooseTTSVoiceHandler:YcoreTTSSVoiceType_1];
        
    }).LeeAction([YCOTTSManager titleWithVoiceType:YcoreTTSSVoiceType_2], ^{
        [weakself chooseTTSVoiceHandler:YcoreTTSSVoiceType_2];
        
    }).LeeAction([YCOTTSManager titleWithVoiceType:YcoreTTSSVoiceType_3], ^{
        [weakself chooseTTSVoiceHandler:YcoreTTSSVoiceType_3];
        
    }).LeeAction([YCOTTSManager titleWithVoiceType:YcoreTTSSVoiceType_4], ^{
        [weakself chooseTTSVoiceHandler:YcoreTTSSVoiceType_4];
        
    }).LeeCancelAction(@"取消", ^{
        
    }).LeeSupportedInterfaceOrientations(UIInterfaceOrientationMaskPortrait).LeeShow();
}

- (void)chooseTTSSpeedHandler:(YcoreTTSSSpeedType)Speed {
    [YcoreUserManager sharedInstance].ttsSpeed = Speed;
    [self reload];
    if (self.chooseVoiceSpeedBlock) self.chooseVoiceSpeedBlock();
}

- (void)chooseTTSVoiceHandler:(YcoreTTSSVoiceType)voice {
    [YcoreUserManager sharedInstance].ttsVoiceRole = voice;
    [self reload];
    if (self.chooseVoiceRoleBlock) self.chooseVoiceRoleBlock();
}

#pragma mark - 懒加载

- (YCOTTSManager *)ttsManager {
    if (!_ttsManager) {
        _ttsManager = [[YCOTTSManager alloc] init];
        _ttsManager.finishedBlock = self.ttsFinishedBlock;
    }
    return _ttsManager;
}
@end
