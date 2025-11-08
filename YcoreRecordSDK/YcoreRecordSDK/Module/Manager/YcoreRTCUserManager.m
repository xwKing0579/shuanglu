//
//  YcoreRTCUserManager.m
//  YcoreVideoCapture
//
//  Created by glw on 2020/10/16.
//  Copyright © 2020 苟欣. All rights reserved.
//

#import "YcoreRTCUserManager.h"

#import "YcLogTool.h"

@interface YcoreRTCUserModel ()

@property (nonatomic,strong) YcoreDetectFaceManager *faceManager;

@end

@implementation YcoreRTCUserModel

- (instancetype)init {
    self = [super init];
    if (self) {
        _preview = [[YcoreVideoPreviewView alloc] init];
        _faceManager = [[YcoreDetectFaceManager alloc] init];
        
        Ycore_WeakSelf(self)
        _faceManager.faceRectsBlock = ^(NSArray<NSString *> * _Nullable faceRects) {
//            YcLogInfo(@"人脸数量检测更新：faceNumber == %ld, userId == %@", faceRects.count, weakself.userId);
            [weakself updateFaceRects:faceRects];
        };
    }
    return self;
}

- (void)setRoleType:(YcoreRTCIdentityType)roleType {
    _roleType = roleType;
    NSArray *typeValues = @[
        @(YcoreRTCIdentityType_Policyholder),
        @(YcoreRTCIdentityType_Insured),
        @(YcoreRTCIdentityType_Agent),
    ];
    
    NSMutableArray *roles = [NSMutableArray array];
    
    ///远程录制
    if ([YcoreRTCUserManager sharedInstance].isRTC) {
        for (NSNumber *typeValue in typeValues) {
            YcoreRTCIdentityType type = (YcoreRTCIdentityType)[typeValue integerValue];
            if (roleType & type) {
                [roles addObject:[YcoreRTCUserManager roleDescFromType:type]];
            }
        }
        
        NSString *role = [roles componentsJoinedByString:@"、"];
        NSString *tag = self.isRemote ? @"远端" : @"本地";
        self.preview.role = [NSString stringWithFormat:@"%@（%@）", role, tag];
    }
    ///本地录制
    else {
        NSString *role = [YcoreRTCUserManager roleDescFromType:YcoreRTCIdentityType_Agent];
        self.preview.role = [NSString stringWithFormat:@"%@（本地）", role];
    }
}

- (void)updateFaceRects:(NSArray<NSString *> *)faceRects {
    self.preview.faceRects = faceRects;
    if (self.faceRectsBlock) self.faceRectsBlock(faceRects);
}

@end

@interface YcoreRTCUserManager ()

@property (nonatomic,assign) YcoreRecordSceneType sceneType;
@property (nonatomic,strong) NSMutableArray<YcoreRTCUserModel *> *userList;

/** 更新人脸识别结果的计时器 */
@property (nonatomic,strong) dispatch_source_t timer;

@end

@implementation YcoreRTCUserManager

+ (NSString *)roleFromType:(YcoreRTCIdentityType)type {
    NSString *role = nil;
    switch (type) {
        case YcoreRTCIdentityType_Agent:
            role = Ycore_RTC_Identity_Agent;
            break;
        case YcoreRTCIdentityType_Insured:
            role = Ycore_RTC_Identity_Insured;
            break;
        case YcoreRTCIdentityType_Policyholder:
            role = Ycore_RTC_Identity_Policyholder;
            break;
            
        default:
            break;
    }
    return role;
}

+ (NSString *)roleDescFromType:(YcoreRTCIdentityType)type {
    NSString *role = nil;
    switch (type) {
        case YcoreRTCIdentityType_Agent:
            role = @"业务员";
            break;
        case YcoreRTCIdentityType_Insured:
            role = @"客户1";
            break;
        case YcoreRTCIdentityType_Policyholder:
            role = @"客户2";
            break;
            
        default:
            break;
    }
    return role;
}

/// 单例对象
+ (instancetype)sharedInstance {
    static YcoreRTCUserManager *_sharedSingleton = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        //不能再使用alloc方法
        //因为已经重写了allocWithZone方法，所以这里要调用父类的分配空间的方法
        _sharedSingleton = [[super allocWithZone:NULL] init];
        _sharedSingleton.updateFaceNumReusltInterval = 1.0;
    });
    return _sharedSingleton;
}


#pragma mark — Public

- (BOOL)isRTC {
    return self.sceneType != YcoreRecordSceneType_Local;
}

- (void)updateUserWithScene:(YcoreRecordSceneType)scene localUserId:(nonnull NSString *)localUserId {
    
    self.sceneType = scene;
    
    [self.userList removeAllObjects];
    
    /** 1.配置各端的默认值 */
    ///业务员端
    YcoreRTCUserModel *agent = [[YcoreRTCUserModel alloc] init];
    agent.userId = localUserId;
    agent.isEnterRoom = YES;
    agent.roleType = YcoreRTCIdentityType_Agent;
    agent.clientType = YcoreRTCIdentityType_Agent;
    [self.userList addObject:agent];
    
    ///投保人端
    YcoreRTCUserModel *policyholder = [[YcoreRTCUserModel alloc] init];
    policyholder.isRemote = YES;
    policyholder.userId = Ycore_RTC_Identity_Policyholder;
    policyholder.roleType = YcoreRTCIdentityType_Policyholder;
    policyholder.clientType = YcoreRTCIdentityType_Policyholder;
    
    ///被保人端
    YcoreRTCUserModel *insured = [[YcoreRTCUserModel alloc] init];
    insured.isRemote = YES;
    insured.userId = Ycore_RTC_Identity_Insured;
    insured.roleType = YcoreRTCIdentityType_Insured;
    insured.clientType = YcoreRTCIdentityType_Insured;
    
    /** 2.根据选择的场景，修改相关的参数 */
    switch (scene) {
            /** 本地录制 */
        case YcoreRecordSceneType_Local:
            agent.roleType = YcoreRTCIdentityType_Agent | YcoreRTCIdentityType_Insured | YcoreRTCIdentityType_Policyholder;
            break;
            
            /** 业务员和投保人在一起 */
        case YcoreRecordSceneType_AgentAndPolicyholderAreTogether:
            agent.roleType = YcoreRTCIdentityType_Agent | YcoreRTCIdentityType_Policyholder;
            [self.userList addObject:insured];
            break;
            
            /** 业务员和被保人在一起 */
        case YcoreRecordSceneType_AgentAndInsuredAreTogether:
            agent.roleType = YcoreRTCIdentityType_Agent | YcoreRTCIdentityType_Insured;
            [self.userList addObject:policyholder];
            break;
            
            /** 投保人与被保人在一起（或为同一人） */
        case YcoreRecordSceneType_PolicyholderAndInsuredAreTogether:
            policyholder.roleType = YcoreRTCIdentityType_Policyholder | YcoreRTCIdentityType_Insured;
            [self.userList addObject:policyholder];
            break;
            
            /** 三种均不在一起 */
        case YcoreRecordSceneType_AllNotTogether:
            [self.userList addObject:policyholder];
            [self.userList addObject:insured];
            break;
            
        default:
            break;
    }
}

- (void)onRemoteUserEnterRoom:(NSString *)userId {
    YcoreRTCUserModel *user = [self getUserById:userId];
    user.userId = userId;
    user.isEnterRoom = YES;
}

- (void)onRemoteUserLeaveRoom:(NSString *)userId {
    YcoreRTCUserModel *user = [self getUserById:userId];
    user.isEnterRoom = NO;
}

-(void)onLocation:(CLLocation *)location address:(NSString *)address userId:(NSString *)userId {
    YcoreRTCUserModel *user = [self getUserById:userId];
    user.preview.locationAddress = address;
}

- (void)onUserVideoAvailable:(NSString *)userId available:(BOOL)available view:(UIView * _Nullable)view {
    
    YcoreRTCUserModel *user = [self getUserById:userId];
    [user.faceManager setPixelBufferAvailable:available];
    if (available) {
        if (!user.preview.previewView) {
            YcoreVideoPreviewLayerView *videoView = [[YcoreVideoPreviewLayerView alloc] init];
            if (view) [videoView setRemoteRenderView:view];
            user.preview.previewView = videoView;
            Ycore_WeakSelf(self)
            Ycore_WeakSelf(user)
            user.preview.previewView.zoomBlock = ^(BOOL isBig) {
                if (weakself.zoomBlock) {
                    weakself.zoomBlock(weakuser, isBig);
                }
            };
        }
        
    }
    else {
        if (user.preview.previewView) {
            [user.preview.previewView removeFromSuperview];
            user.preview.previewView = nil;
        }
    }
    
    user.available = available;
    
    [self reloadPreview];
}

- (void)onRenderVideoFrame:(YCOVideoFrame *)frame userId:(NSString *)userId {
    YcoreRTCUserModel *user = [self getUserById:userId];
    if (user) {
        [user.faceManager detectFaceNumWithPixelBuffer:frame.pixelBuffer];
    }
}

- (void)startFaceNumDetect {
    Ycore_WeakSelf(self)
    [self.userList enumerateObjectsUsingBlock:^(YcoreRTCUserModel * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        obj.faceManager.preViewSize = obj.preview.frame.size;
        obj.faceRectsBlock = ^(NSArray<NSString *> * _Nullable faceRects) {
            [weakself updateFaceNum];
        };
        if (obj.isRemote) [obj.faceManager startDetect];
    }];
    
    [self startTimer];
}

- (void)stopFaceNumDetect {
    [self.userList enumerateObjectsUsingBlock:^(YcoreRTCUserModel * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        if (obj.isRemote) [obj.faceManager stopDetect];
    }];
    
    [self stopTimer];
}

- (void)setLocalUserVideoPreviewLayerView:(YcoreVideoPreviewLayerView *)videoPreviewLayerView {
    YcoreRTCUserModel *user = [self getLocalUser];
    user.available = YES;
    
    user.preview.previewView = videoPreviewLayerView;
    Ycore_WeakSelf(self)
    Ycore_WeakSelf(user)
    user.preview.previewView.zoomBlock = ^(BOOL isBig) {
        if (weakself.zoomBlock) {
            weakself.zoomBlock(weakuser, isBig);
        }
    };
    
    [self reloadPreview];
}

- (YcoreRTCUserModel *)getUserById:(NSString *)userId {
    
    YcoreRTCIdentityType clientType = YcoreRTCIdentityType_None;
    if ([userId containsString:Ycore_RTC_Identity_Policyholder]) {
        clientType = YcoreRTCIdentityType_Policyholder;
    }
    else if ([userId containsString:Ycore_RTC_Identity_Insured]) {
        clientType = YcoreRTCIdentityType_Insured;
    }
    else if ([userId containsString:Ycore_RTC_Identity_Agent]) {
        clientType = YcoreRTCIdentityType_Agent;
    }
    
    return [self getUserByClientType:clientType];
}

- (YcoreRTCUserModel *)getUserByClientType:(YcoreRTCIdentityType)clientType {
    __block YcoreRTCUserModel *user = nil;
    [self.userList enumerateObjectsUsingBlock:^(YcoreRTCUserModel * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        if (obj.clientType == clientType) {
            user = obj;
            *stop = YES;
        }
    }];
    return user;
}

- (YcoreRTCUserModel *)getUserContainRoleType:(YcoreRTCIdentityType)roleType {
    __block YcoreRTCUserModel *user = nil;
    [self.userList enumerateObjectsUsingBlock:^(YcoreRTCUserModel * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        if (obj.roleType & roleType) {
            user = obj;
            *stop = YES;
        }
    }];
    return user;
}

- (YcoreRTCUserModel *)getLocalUser {
    __block YcoreRTCUserModel *user = nil;
    [self.userList enumerateObjectsUsingBlock:^(YcoreRTCUserModel * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        if (!obj.isRemote) {
            user = obj;
            *stop = YES;
        }
    }];
    return user;
}

#pragma mark — Private
- (void)startTimer {
    Ycore_WeakSelf(self)
    double inval = 1.0;
    if (self.updateFaceNumReusltInterval > 0) {
        inval = self.updateFaceNumReusltInterval;
    }
    _timer = dispatch_source_create(DISPATCH_SOURCE_TYPE_TIMER, 0, 0, dispatch_get_main_queue());
    dispatch_time_t start = dispatch_time(DISPATCH_TIME_NOW, inval * NSEC_PER_SEC);
    dispatch_source_set_timer(_timer, start, inval * NSEC_PER_SEC, 0 * NSEC_PER_SEC);
    dispatch_source_set_event_handler(_timer, ^{
        [weakself updateFaceNum];
    });
    dispatch_resume(_timer);
}

- (void)stopTimer {
    if (_timer) {
        dispatch_source_cancel(_timer);
        _timer = nil;
    }
}

- (void)updateFaceNum {
    __block NSInteger localFaceNumber = 0;
    __block NSInteger rtcLocalFaceNumber = 0;
    __block NSInteger rtcDistalFaceNumber = 0;
    [self.userList enumerateObjectsUsingBlock:^(YcoreRTCUserModel * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        NSInteger faceNum = obj.preview.faceRects.count;
        switch (obj.clientType) {
            case YcoreRTCIdentityType_Agent:
                localFaceNumber = faceNum;
                break;
            case YcoreRTCIdentityType_Policyholder:
                rtcLocalFaceNumber = faceNum;
                break;
            case YcoreRTCIdentityType_Insured:
                rtcDistalFaceNumber = faceNum;
                break;
                
            default:
                break;
        }
    }];
    
    if (self.faceNumResultBlock) self.faceNumResultBlock(localFaceNumber, rtcLocalFaceNumber, rtcDistalFaceNumber);
}

- (void)reloadPreview {
    if (self.shouldReloadPreViewBlock) self.shouldReloadPreViewBlock();
}

#pragma mark - 懒加载
-(NSMutableArray *)userList
{
    if (!_userList) {
        _userList = [NSMutableArray array];
    }
    return _userList;
}

@end
