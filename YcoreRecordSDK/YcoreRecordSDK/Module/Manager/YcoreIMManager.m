//
//  YcoreIMManager.m
//  YcoreHzKit
//
//  Created by glw on 2021/6/2.
//  Copyright © 2021 Denny. All rights reserved.
//

#import "YcoreIMManager.h"
#import "YcoreRecordSDKDef.h"
#import "NSObject+YcAdd.h"
#import "NSDictionary+YcoreAdd.h"
#import <ImSDK/ImSDK.h>

#import "YcLogTool.h"

@interface YcoreIMManager ()<V2TIMSDKListener, V2TIMSimpleMsgListener>

@property (nonatomic,copy) YcoreIMBlock completion;
@property (nonatomic,copy) NSString *userId;

@end
@implementation YcoreIMManager

#pragma mark — Public
- (void)configIMWithSDKAppID:(NSString *)SDKAppID userId:(NSString *)userId suerSig:(NSString *)userSig completion:(nonnull YcoreIMBlock)completion {
    self.userId = userId;
    self.completion = completion;
    // 2. 初始化 config 对象
    V2TIMSDKConfig *config = [[V2TIMSDKConfig alloc] init];
    // 3. 指定 log 输出级别，详情请参考 [SDKConfig](#SDKAppID)。
    config.logLevel = V2TIM_LOG_INFO;
    // 4. 初始化 SDK 并设置 V2TIMSDKListener 的监听对象。
    // initSDK 后 SDK 会自动连接网络，网络连接状态可以在 V2TIMSDKListener 回调里面监听。
    [[V2TIMManager sharedInstance] initSDK:[SDKAppID intValue] config:config listener:self];
    [[V2TIMManager sharedInstance] addSimpleMsgListener:self];
    [[V2TIMManager sharedInstance] login:userId userSig:userSig succ:^{
        [self handlerCompletionWithError:nil];
    } fail:^(int code, NSString *desc) {
        NSError *error = [[self class] errorWithCode:code localizedDescription:desc];
        [self handlerCompletionWithError:error];
    }];
}

- (void)exitIM {
    [[V2TIMManager sharedInstance] unInitSDK];
}

- (void)sendMessage:(YcoreIMSendMessage *)message completion:(nonnull YcoreIMBlock)completion {
    
    if ([message isKindOfClass:[YcoreIMLocationMessage class]]) {
        YcoreIMLocationMessage *locationMessage = (YcoreIMLocationMessage *)message;
        [locationMessage.data setObject:Ycore_SafeString(self.userId) forKey:@"userId"];
    }
    
    NSMutableDictionary *dic = [NSMutableDictionary dictionaryWithDictionary:[message yy_modelToJSONObject]];
    [dic removeObjectForKey:@"toUserId"];
    
    NSString *text = [dic yc_jsonString];
    switch (message.type) {
        case YcoreIMMessageType_card_show:
        case YcoreIMMessageType_image_asr_start:
            text = [text stringByReplacingOccurrencesOfString:@"\\" withString:@""];
            break;
            
        default:
            break;
    }
    NSLog(@"发送消息：message = %@ toUserId = %@", text, message.toUserId);
    [[V2TIMManager sharedInstance] sendC2CTextMessage:text to:message.toUserId succ:^{
        NSLog(@"发送消息成功：message = %@, toUserId = %@", text, message.toUserId);
        YcLogInfo(@"发送消息成功：message = %@, toUserId = %@", text, message.toUserId);
        
        if (completion) {
            dispatch_async(dispatch_get_main_queue(), ^{
                completion(nil);
            });
        }
    } fail:^(int code, NSString *desc) {
        NSLog(@"发送消息失败：message = %@, error = %@, code = %d, toUserId = %@", text, desc, code, message.toUserId);
        YcLogInfo(@"发送消息失败：message = %@, error = %@, code = %d, toUserId = %@", text, desc, code, message.toUserId);
        NSError *error = [NSError errorWithDomain:NSStringFromClass([self class]) code:code userInfo:@{NSLocalizedDescriptionKey : Ycore_SafeString(desc)}];
        if (completion) {
            dispatch_async(dispatch_get_main_queue(), ^{
                completion(error);
            });
        }
    }];
}

#pragma mark — V2TIMSDKListener
// 5. 监听 V2TIMSDKListener 回调
- (void)onConnecting {
    // 正在连接到腾讯云服务器
}
- (void)onConnectSuccess {
    // 已经成功连接到腾讯云服务器
    [self handlerCompletionWithError:nil];
}
- (void)onConnectFailed:(int)code err:(NSString*)err {
    // 连接腾讯云服务器失败
    NSError *error = [[self class] errorWithCode:code localizedDescription:err];
    [self handlerCompletionWithError:error];
}

/// 收到 C2C 文本消息
- (void)onRecvC2CTextMessage:(NSString *)msgID  sender:(V2TIMUserInfo *)info text:(NSString *)text {
    NSLog(@"----收到消息：%@", text);
    YcLogInfo(@"----收到消息：%@, fromUserId == %@", text, info.userID);
    YcoreIMReceiveMessage *tmp = [YcoreIMReceiveMessage yy_modelWithJSON:text];
    Class cls = nil;
    switch (tmp.type) {
            /** 语音识别完成 */
        case YcoreIMMessageType_asr_end:
            cls = [YcoreIMASREndMessage class];
            break;
            /** 签名完成 */
        case YcoreIMMessageType_sign_end:
            cls = [YcoreIMSignEndMessage class];
            break;
            
            /** 截屏完成 */
        case YcoreIMMessageType_snapshot_end:
            cls = [YcoreIMSnapshotEndMessage class];
            break;
            
            /** 阅读条款-翻页 */
        case YcoreIMMessageType_clause_reading_turn_page:
            cls = [YcoreIMClauseReadingTurnPageMessage class];
            break;
            
            /** 阅读条款完成 */
        case YcoreIMMessageType_clause_reading_end:
            cls = [YcoreIMClauseReadingEndMessage class];
            break;
            
            /** 证件展示完成 */
        case YcoreIMMessageType_card_show_end:
            cls = [YcoreIMCardShowEndMessage class];
            break;
            
            /** 定位 */
        case YcoreIMMessageType_location:
            cls = [YcoreIMImageReceiveLocationMessage class];
            break;
            
            /** 远端语音识别 */
        case YcoreIMMessageType_asr_remote:
            cls = [YcoreIMImageReceiveASRMessage class];
            break;
            /** 抄录完成 */
        case YcoreIMMessageType_AuthorizationAndDeclaration_end:
            cls = [YcoreIMImageAuthorizationAndDeclarationEndMessage class];
            break;
            /** 签字、抄录取消 */
        case YcoreIMMessageType_sign_cancel:
            cls = [YcoreIMSignCancelMessage class];
            break;
            
        default:
            break;
    }
    
    YcoreIMReceiveMessage *message = [cls yy_modelWithJSON:text];
    if (![message isKindOfClass:[YcoreIMReceiveMessage class]]) {
        return;
    }
    message.fromUserId = info.userID;
    if ([message isKindOfClass:[YcoreIMReceiveMessage class]] && self.receiveMessageBlock) {
        self.receiveMessageBlock(message);
    }
}

#pragma mark — Private
- (void)handlerCompletionWithError:(NSError *)error {
    dispatch_async(dispatch_get_main_queue(), ^{
        if (self.completion) self.completion(error);
    });
}

@end

#pragma mark —---------------------------------------------- 消息模型
@implementation YcoreIMMessage
@end

#pragma mark —---------------------------------------------- 发送消息模型
@implementation YcoreIMSendMessage

/*黑名单中的属性不会参与字典转模型*/
+(nullable NSArray<NSString *> *)modelPropertyBlacklist
{
    return @[
        @"toUserId",
    ];
}

- (instancetype)init {
    self = [super init];
    if (self) {
        _data = [NSMutableDictionary dictionary];
    }
    return self;
}

- (void)setGroupInfo:(NSString *)groupInfo {
    [self.data setObject:Ycore_SafeString(groupInfo) forKey:@"groupInfo"];
}

- (NSString *)groupInfo {
    NSString *str = nil;
    if (Ycore_ValidDictionary(self.data)) {
        str = self.data[@"groupInfo"];
    }
    return str;
}

@end

#pragma mark -------------------- 语音识别开始
@implementation YcoreIMASRMessage
- (instancetype)init {
    self = [super init];
    if (self) {
        self.type = YcoreIMMessageType_asr_start;
        self.typeDesc = @"speechRecordStart";
    }
    return self;
}

/** 设置语音识别的关键字 */
- (void)setSpeechText:(NSString *)speechText {
    [self.data setObject:Ycore_SafeString(speechText) forKey:@"speechText"];
}

/** 设置语音识别的否定关键字 */
- (void)setNotSpeechText:(NSString *)notSpeechText {
    [self.data setObject:Ycore_SafeString(notSpeechText) forKey:@"notSpeechText"];
}

@end

#pragma mark -------------------- 语音识别结束
@implementation YcoreIMASREndMessage
- (instancetype)init {
    self = [super init];
    if (self) {
        self.type = YcoreIMMessageType_asr_end;
        self.typeDesc = @"speechRecordEnd";
    }
    return self;
}

- (void)setSpeechResult:(BOOL)speechResult {
    [self.data setObject:speechResult ? @"success" : @"fail" forKey:@"speechResult"];
}

@end

#pragma mark -------------------- 签名
@implementation YcoreIMSignMessage
- (instancetype)init {
    self = [super init];
    if (self) {
        self.type = YcoreIMMessageType_sign;
        self.typeDesc = @"signStart";
    }
    return self;
}

- (void)setGroupInfo:(NSString *)groupInfo {
    [self.data setObject:Ycore_SafeString(groupInfo) forKey:@"groupInfo"];
}

/** 设置签字提示内容 */
- (void)setText:(NSString *)text {
    [self.data setObject:Ycore_SafeString(text) forKey:@"text"];
}

- (void)setUrl:(NSString *)url {
    if (Ycore_ValidString(url)) [self.data setObject:url forKey:@"url"];
}

- (void)setphoneNumber:(NSString *)phoneNumber {
    [self.data setObject:Ycore_SafeString(phoneNumber) forKey:@"phoneNumber"];
}

- (void)setInsuranceNo:(NSString *)insuranceNo {
    [self.data setObject:Ycore_SafeString(insuranceNo) forKey:@"insuranceNo"];
}

- (void)setIsGedai:(NSString *)isGedai {
    [self.data setObject:Ycore_SafeString(isGedai) forKey:@"isGedai"];
}

@end

#pragma mark -------------------- 截图
@implementation YcoreIMSnapshotMessage
- (instancetype)init {
    self = [super init];
    if (self) {
        self.type = YcoreIMMessageType_snapshot;
        self.typeDesc = @"cardShotStart";
    }
    return self;
}

- (void)setActionType:(NSInteger)actionType {
    [self.data setObject:@(actionType) forKey:@"actionType"];
}

- (void)setIsFront:(BOOL)isFront {
    [self.data setObject:@(isFront) forKey:@"isFront"];
}

@end

#pragma mark -------------------- 阅读条款
@implementation YcoreIMClauseReadingMessage
- (instancetype)init {
    self = [super init];
    if (self) {
        self.type = YcoreIMMessageType_clause_reading;
        self.typeDesc = @"clauseReadingStart";
    }
    return self;
}

- (void)setUrl:(NSString *)url {
    if (Ycore_ValidString(url)) [self.data setObject:url forKey:@"url"];
}

/** 设置文件图片地址 */
- (void)setImagePaths:(NSArray *)imagePaths {
    if (Ycore_ValidArray(imagePaths)) {
        [self.data setObject:imagePaths forKey:@"imgPath"];
    }
    else {
        [self.data removeObjectForKey:@"imgPath"];
    }
}

- (void)setCutdown:(NSInteger)cutdown {
    [self.data setObject:@(cutdown) forKey:@"cutdown"];
}

@end

#pragma mark -------------------- 证件展示
@implementation YcoreIMCardShowMessage
- (instancetype)init {
    self = [super init];
    if (self) {
        self.type = YcoreIMMessageType_card_show;
        self.typeDesc = @"cardShowStart";
    }
    return self;
}

/** 设置证件图片地址 */
- (void)setCardPath:(NSString *)cardPath {
    [self.data setObject:Ycore_SafeString(cardPath) forKey:@"cardPath"];
}

@end

#pragma mark -------------------- 话术展示
@implementation YcoreIMSpeechShowMessage
- (instancetype)init {
    self = [super init];
    if (self) {
        self.type = YcoreIMMessageType_speech_show;
        self.typeDesc = @"speechShow";
    }
    return self;
}

/** 设置业务标题 */
- (void)setBusinessTitle:(NSString *)businessTitle {
    [self.data setObject:Ycore_SafeString(businessTitle) forKey:@"businessTitle"];
}

/** 设置业务标题 */
- (void)setSpeechTitle:(NSString *)speechTitle {
    [self.data setObject:Ycore_SafeString(speechTitle) forKey:@"speechTitle"];
}

/** 设置业务标题 */
- (void)setSpeechContent:(NSString *)speechContent {
    [self.data setObject:Ycore_SafeString(speechContent) forKey:@"speechContent"];
}

/** 是否刷新重置远端UI */
- (void)setShouldReset:(BOOL)shouldReset {
    [self.data setObject:@(shouldReset) forKey:@"shouldReset"];
}

@end

#pragma mark -------------------- 推屏
@implementation YcoreIMPushScreenMessage
- (instancetype)init {
    self = [super init];
    if (self) {
        self.type = YcoreIMMessageType_push_screen;
        self.typeDesc = @"pushScreenStart";
    }
    return self;
}
@end

#pragma mark -------------------- 推屏结束
@implementation YcoreIMPushScreenEndMessage
- (instancetype)init {
    self = [super init];
    if (self) {
        self.type = YcoreIMMessageType_push_screen_end;
        self.typeDesc = @"pushScreenEnd";
    }
    return self;
}
@end

#pragma mark -------------------- 阅读条款-翻页（由本地发送）
@implementation YcoreIMLocalClauseReadingTurnPageMessage
- (instancetype)init {
    self = [super init];
    if (self) {
        self.type = YcoreIMMessageType_clause_reading_turn_page_local;
        self.typeDesc = @"pdfPageChange";
    }
    return self;
}

- (void)setCurrentPage:(NSInteger)currentPage {
    [self.data setObject:@(currentPage) forKey:@"currentPage"];
}

@end

#pragma mark -------------------- 定位
@implementation YcoreIMLocationMessage
- (instancetype)init {
    self = [super init];
    if (self) {
        self.type = YcoreIMMessageType_location;
        self.typeDesc = @"getRemoteLocation";
    }
    return self;
}

- (void)setAddress:(NSString *)address {
    [self.data setObject:Ycore_SafeString(address) forKey:@"address"];
}

- (NSString *)address {
    NSString *address = nil;
    if (Ycore_ValidDictionary(self.data)) {
        address = self.data[@"address"];
    }
    return address;
}
@end

#pragma mark -------------------- 图片展示并语音识别
@implementation YcoreIMImageAndASRMessage
- (instancetype)init {
    self = [super init];
    if (self) {
        self.type = YcoreIMMessageType_image_asr_start;
        self.typeDesc = @"imgAndSpeechStart";
    }
    return self;
}

- (void)setImageUrl:(NSString *)imageUrl {
    [self.data setObject:Ycore_SafeString(imageUrl) forKey:@"signImg"];
}

@end

#pragma mark -------------------- 图片展示并语音识别-结束
@implementation YcoreIMImageAndASREndMessage
- (instancetype)init {
    self = [super init];
    if (self) {
        self.type = YcoreIMMessageType_image_asr_end;
        self.typeDesc = @"imgAndSpeechEnd";
    }
    return self;
}
@end

#pragma mark -------------------- 抄录
@implementation YcoreIMAuthorizationAndDeclarationMessage
- (instancetype)init {
    self = [super init];
    if (self) {
        self.type = YcoreIMMessageType_AuthorizationAndDeclaration_start;
        self.typeDesc = @"authorizationAndDeclarationStart";
    }
    return self;
}

- (void)setUrl:(NSString *)url {
    [self.data setObject:Ycore_SafeString(url) forKey:@"url"];
}

@end

#pragma mark —---------------------------------------------- 接收消息模型
@implementation YcoreIMReceiveMessage

- (NSString *)groupInfo {
    NSString *str = nil;
    if (Ycore_ValidDictionary(self.data)) {
        str = self.data[@"groupInfo"];
    }
    return str;
}

- (BOOL)isSuccess {
    BOOL isSuccess = NO;
    if (Ycore_ValidDictionary(self.data)) {
        NSString *message = self.data[@"message"];
        if (Ycore_ValidString(message)) isSuccess = [message isEqualToString:@"success"];
    }
    return isSuccess;
}

@end

#pragma mark -------------------- 签名完成
@implementation YcoreIMSignEndMessage
- (instancetype)init {
    self = [super init];
    if (self) {
        self.type = YcoreIMMessageType_sign_end;
        self.typeDesc = @"signEnd";
    }
    return self;
}

/** 签名图片地址 */
- (NSString *)signImageUrl {
    NSString *url = nil;
    if (Ycore_ValidDictionary(self.data)) {
        url = [self.data objectForKey:@"url"];
    }
    return url;
}

- (NSString *)signId {
    NSString *Id = nil;
    if (Ycore_ValidDictionary(self.data)) {
        Id = [self.data objectForKey:@"fileId"];
    }
    return Id;
}

- (NSString *)groupInfo {
    NSString *info = nil;
    if (Ycore_ValidDictionary(self.data)) {
        info = self.data[@"groupInfo"];
    }
    return info;
}

@end

#pragma mark -------------------- 签名取消
@implementation YcoreIMSignCancelMessage
- (instancetype)init {
    self = [super init];
    if (self) {
        self.type = YcoreIMMessageType_sign_cancel;
        self.typeDesc = @"signCancel";
    }
    return self;
}

@end

#pragma mark -------------------- 截图完成
/** 该类一般作消息接收 */
@implementation YcoreIMSnapshotEndMessage
- (instancetype)init {
    self = [super init];
    if (self) {
        self.type = YcoreIMMessageType_snapshot_end;
        self.typeDesc = @"cardShotEnd";
    }
    return self;
}

/** 截图图片地址 */
- (NSString *)snapshotImageUrl {
    NSString *url = nil;
    if (Ycore_ValidDictionary(self.data)) {
        url = [self.data objectForKey:@"url"];
    }
    return url;
}

- (NSString *)name {
    NSString *name = nil;
    if (Ycore_ValidDictionary(self.data)) {
        NSDictionary *info = self.data[@"info"];
        if (Ycore_ValidDictionary(info)) {
            name = [info objectForKey:@"name"];
        }
    }
    return name;
}

- (NSString *)idNumber {
    NSString *idNumber = nil;
    if (Ycore_ValidDictionary(self.data)) {
        NSDictionary *info = self.data[@"info"];
        if (Ycore_ValidDictionary(info)) {
            idNumber = [info objectForKey:@"idNumber"];
        }
    }
    return idNumber;
}

- (NSString *)issuedOrganization {
    NSString *issuedOrganization = nil;
    if (Ycore_ValidDictionary(self.data)) {
        NSDictionary *info = self.data[@"info"];
        if (Ycore_ValidDictionary(info)) {
            issuedOrganization = [info objectForKey:@"issuedOrganization"];
        }
    }
    return issuedOrganization;
}

- (NSString *)issuedAt {
    NSString *issuedAt = nil;
    if (Ycore_ValidDictionary(self.data)) {
        NSDictionary *info = self.data[@"info"];
        if (Ycore_ValidDictionary(info)) {
            issuedAt = [info objectForKey:@"issuedAt"];
        }
    }
    return issuedAt;
}

- (NSString *)expiredAt {
    NSString *expiredAt = nil;
    if (Ycore_ValidDictionary(self.data)) {
        NSDictionary *info = self.data[@"info"];
        if (Ycore_ValidDictionary(info)) {
            expiredAt = [info objectForKey:@"expiredAt"];
        }
    }
    return expiredAt;
}

- (NSString *)sealContent {
    NSString *sealContent = nil;
    if (Ycore_ValidDictionary(self.data)) {
        NSDictionary *info = self.data[@"info"];
        if (Ycore_ValidDictionary(info)) {
            sealContent = [info objectForKey:@"sealContent"];
        }
    }
    return sealContent;
}

@end

#pragma mark -------------------- 阅读条款-翻页
@implementation YcoreIMClauseReadingTurnPageMessage
- (instancetype)init {
    self = [super init];
    if (self) {
        self.type = YcoreIMMessageType_clause_reading_turn_page;
        self.typeDesc = @"clauseReading";
    }
    return self;
}

- (NSInteger)currentPage {
    NSInteger pageNo = -1;
    if (Ycore_ValidDictionary(self.data)) {
        pageNo = [self.data[@"currentPage"] integerValue];
    }
    return pageNo;
}

@end

#pragma mark -------------------- 阅读条款完成
/** 该类一般作消息接收 */
@implementation YcoreIMClauseReadingEndMessage
- (instancetype)init {
    self = [super init];
    if (self) {
        self.type = YcoreIMMessageType_clause_reading_end;
        self.typeDesc = @"clauseReadingEnd";
    }
    return self;
}
@end

#pragma mark -------------------- 证件展示结束
/** 该类一般作消息接收 */
@implementation YcoreIMCardShowEndMessage
- (instancetype)init {
    self = [super init];
    if (self) {
        self.type = YcoreIMMessageType_card_show_end;
        self.typeDesc = @"cardShowEnd";
    }
    return self;
}

@end

#pragma mark -------------------- 接收定位消息
@implementation YcoreIMImageReceiveLocationMessage
- (instancetype)init {
    self = [super init];
    if (self) {
        self.type = YcoreIMMessageType_location;
        self.typeDesc = @"getRemoteLocation";
    }
    return self;
}

- (NSString *)address {
    NSString *address = nil;
    if (Ycore_ValidDictionary(self.data)) {
        address = self.data[@"address"];
    }
    return address;
}
@end


#pragma mark -------------------- 远端语音识别开始消息
@implementation YcoreIMImageReceiveASRMessage
- (instancetype)init {
    self = [super init];
    if (self) {
        self.type = YcoreIMMessageType_asr_remote;
        self.typeDesc = @"remotespeechRecordEnd";
    }
    return self;
}

- (BOOL)isASR {
    NSString *speechResult = nil;
    if (Ycore_ValidDictionary(self.data)) {
        speechResult= self.data[@"speechResult"];
    }
    return [speechResult isEqualToString:@"start"];
}

- (BOOL)isSuccess {
    BOOL isSuccess = NO;
    if (Ycore_ValidDictionary(self.data)) {
        NSString *message = self.data[@"speechResult"];
        if (Ycore_ValidString(message)) isSuccess = [message isEqualToString:@"success"];
    }
    return isSuccess;
}

- (NSString *)keyword {
    NSString *keyword = nil;
    if (Ycore_ValidDictionary(self.data)) {
        keyword= self.data[@"keyword"];
    }
    return keyword;
}

@end

#pragma mark -------------------- 接收抄录完成消息
@implementation YcoreIMImageAuthorizationAndDeclarationEndMessage
- (instancetype)init {
    self = [super init];
    if (self) {
        self.type = YcoreIMMessageType_AuthorizationAndDeclaration_end;
        self.typeDesc = @"authorizationAndDeclarationEnd";
    }
    return self;
}

- (BOOL)isSuccess {
    BOOL isSuccess = NO;
    if (Ycore_ValidDictionary(self.data)) {
        NSString *message = self.data[@"gapFillResult"];
        if (Ycore_ValidString(message)) isSuccess = [message isEqualToString:@"success"];
    }
    return isSuccess;
}

@end

