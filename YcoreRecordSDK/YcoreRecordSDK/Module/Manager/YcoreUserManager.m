//
//  YcoreUserManager.m
//  YcoreRecordSDK
//
//  Created by glw on 2020/12/29.
//

#import "YcoreUserManager.h"

///model
#import "YcoreLoginInfoModel.h"

///manager
#import "YcoreCacheUtil.h"
#import "YCOHttpManager.h"

@interface YcoreUserManager ()

@property (nonatomic,strong) YcoreLoginInfoModel *userInfo;

@end

@implementation YcoreUserManager

/// 单例对象
+ (instancetype)sharedInstance {
    static YcoreUserManager *_sharedSingleton = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        //不能再使用alloc方法
        //因为已经重写了allocWithZone方法，所以这里要调用父类的分配空间的方法
        _sharedSingleton = [[super allocWithZone:NULL] init];
        ///加载缓存的用户信息
        [_sharedSingleton loadCacheInfo];
    });
    return _sharedSingleton;
}

// 防止外部调用alloc 或者 new
+ (instancetype)allocWithZone:(struct _NSZone *)zone {
    return [YcoreUserManager sharedInstance];
}

// 防止外部调用copy
- (id)copyWithZone:(nullable NSZone *)zone {
    return [YcoreUserManager sharedInstance];
}

// 防止外部调用mutableCopy
- (id)mutableCopyWithZone:(nullable NSZone *)zone {
    return [YcoreUserManager sharedInstance];
}

#pragma mark —---------------------------------------------- Public

#pragma mark --------------------  CMS配置参数
- (NSString *)videoFrameSize {
    return Ycore_SafeString(self.userInfo.config.frameSize);
}

- (NSInteger)uploadLimit {
    return self.userInfo.config.uploadLimit;
}

- (NSString *)cmsUrl {
    return Ycore_SafeString(self.userInfo.config.cmsLocation.ipAddr);
}

- (NSString *)photoBucket {
    return Ycore_SafeString(self.userInfo.config.cmsLocation.photoBucket);
}

- (NSString *)videoBucket {
    return Ycore_SafeString(self.userInfo.config.cmsLocation.videoBucket);
}

- (NSString *)vcsCommitUrl {
    return Ycore_SafeString(self.userInfo.config.cmsLocation.vcsCommitUrl);
}

- (NSString *)accKey {
    return Ycore_SafeString(self.userInfo.config.cmsLocation.accKey);
}

- (NSString *)secret {
    return Ycore_SafeString(self.userInfo.config.cmsLocation.secret);
}

- (NSString *)cmsLocationJsonStr {
    NSString *str = @"";
    if (self.userInfo.config.cmsLocation) {
        str = [self.userInfo.config.cmsLocation yy_modelToJSONString];
    }
    return str;
}

- (NSInteger)photoLimitCount {
    return self.userInfo.config.photoLimitCount;
}

- (BOOL)encrypt {
    return self.userInfo.config.encrypt;
}

- (BOOL)allowRtc {
    return self.userInfo.config.allowRtc;
}

#pragma mark --------------------  第三方云服务配置参数
- (NSString *)appId {
    return self.userInfo.config.cloud.appId;
}

- (NSString *)appKey {
    return self.userInfo.config.cloud.appKey;
}

- (NSString *)secretId {
    return self.userInfo.config.cloud.secretId;
}

- (NSString *)secretKey {
    return self.userInfo.config.cloud.secretKey;
}

#pragma mark -------------------- 视频质量配置参数
- (NSInteger)keyFrameValue {
    return self.userInfo.config.keyFrameValue;
}

- (CGFloat)rateValue {
    return self.userInfo.config.rateValue;
}

- (YcoreVideoQualityGradeType)videoQualityGradeType {
    return self.userInfo.config.videoQualityGradeType;
}

#pragma mark -------------------- 用户参数
- (BOOL)isLogin {
    return Ycore_ValidString(self.userInfo.vcsToken);
}

- (NSString *)Id{
    return self.userInfo.Id;
}

- (NSString *)account {
    return self.userInfo.account;
}

- (NSString *)token {
    return self.userInfo.vcsToken;
}

- (NSString *)co {
    return self.userInfo.orgId;
}

- (NSString *)agentCode {
    return self.userInfo.account;
}

- (NSString *)agentName {
    return self.userInfo.username;
}

- (NSString *)channelId {
    return self.userInfo.channelId;
}

- (NSString *)channelName {
    return self.userInfo.channelName;
}

- (NSString *)orgId {
    return self.userInfo.orgId;
}

- (NSString *)orgName {
    return self.userInfo.orgName;
}

@dynamic onlyUploadInWifi;
- (void)setOnlyUploadInWifi:(BOOL)onlyUploadInWifi {
    self.userInfo.onlyUploadInWifi = @(onlyUploadInWifi);
    [self saveCacheInfo];
}
- (BOOL)onlyUploadInWifi {
    if (self.userInfo.onlyUploadInWifi) {
        return [self.userInfo.onlyUploadInWifi boolValue];
    }
    return NO;
}

@dynamic ttsSpeed;
- (void)setTtsSpeed:(YcoreTTSSSpeedType)ttsSpeed {
    self.userInfo.ttsSpeed = @(ttsSpeed);
    [self saveCacheInfo];
}
- (YcoreTTSSSpeedType)ttsSpeed {
    if (self.userInfo.ttsSpeed) {
        return [self.userInfo.ttsSpeed integerValue];
    }
    return YcoreTTSSSpeedType_Normal;///默认语速
}

@dynamic ttsVoiceRole;
- (void)setTtsVoiceRole:(YcoreTTSSVoiceType)ttsVoiceRole {
    self.userInfo.ttsVoiceRole = @(ttsVoiceRole);
    [self saveCacheInfo];
}
- (YcoreTTSSVoiceType)ttsVoiceRole {
    if (self.userInfo.ttsVoiceRole) {
        return [self.userInfo.ttsVoiceRole integerValue];
    }
    return YcoreTTSSVoiceType_Default;///默认语音角色
}

@dynamic languageType;
- (void)setLanguageType:(YcoreASRLanguageType)languageType {
    self.userInfo.languageType = @(languageType);
    [self saveCacheInfo];
}
- (YcoreASRLanguageType)languageType {
    if (self.userInfo.languageType) {
        return [self.userInfo.languageType integerValue];
    }
    return YcoreASRLanguageType_Mandarin;
}

- (void)setBaseUrl:(NSString *)baseUrl {
    if (Ycore_ValidString(baseUrl)) {
        _baseUrl = baseUrl;
        [[NSUserDefaults standardUserDefaults] setObject:baseUrl forKey:YcoreBaseUrlCacheKey];
    }
}


- (void)saveOrUpdateLoginInfo:(NSDictionary *)info {
    YcoreLoginInfoModel *model = [YcoreLoginInfoModel yy_modelWithDictionary:info];
    if (model) {
        self.userInfo = model;
        [self saveCacheInfo];
        [self getConfigSetting];
    }
}

- (void)deleteLoginInfo {
    self.userInfo = nil;
    [[NSUserDefaults standardUserDefaults] removeObjectForKey:YcoreUserInfoCacheKey];
}

- (void)getConfigWithCompletion:(void (^)(NSError * _Nullable))completion {
    Ycore_WeakSelf(self)
    [[YCOHttpManager sharedInstance] getConfigWithSuccess:^(NSDictionary * _Nonnull responseObject) {
        weakself.userInfo.config = [ycoreConfigModel yy_modelWithJSON:responseObject[@"content"]];
        [weakself saveCacheInfo];
        if (completion) completion(nil);
    } failure:completion];
}

- (NSString *)getAccountOfLastLogined {
    return [[NSUserDefaults standardUserDefaults] objectForKey:YcoreAccountKey];
}

#pragma mark — Private
/** 加载用户缓存信息 */
- (void)loadCacheInfo {
    NSString *jsonString = [[NSUserDefaults standardUserDefaults] objectForKey:YcoreUserInfoCacheKey];
    YcoreLoginInfoModel *model = [YcoreLoginInfoModel yy_modelWithJSON:jsonString];
    if (model) {
        self.userInfo = model;
        [self getConfigSetting];
    }
    
    _baseUrl = [[NSUserDefaults standardUserDefaults] objectForKey:YcoreBaseUrlCacheKey];
}

- (void)saveCacheInfo {
    if (self.userInfo) {
        NSString *jsonString = [self.userInfo yy_modelToJSONString];
        if (Ycore_ValidString(jsonString)) {
            [[NSUserDefaults standardUserDefaults] setObject:jsonString forKey:YcoreUserInfoCacheKey];
        }
        
        NSString *account = self.userInfo.account;
        if (Ycore_ValidString(account))
            [[NSUserDefaults standardUserDefaults] setObject:account forKey:YcoreAccountKey];
    }
}

- (void)getConfigSetting {
    if (self.isLogin && self.userInfo.config == nil) {
        Ycore_WeakSelf(self)
        [self getConfigWithCompletion:^(NSError * _Nullable error) {
            if (error) {
                dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                    [weakself getConfigSetting];
                });
            }
        }];
    }
}

@end
