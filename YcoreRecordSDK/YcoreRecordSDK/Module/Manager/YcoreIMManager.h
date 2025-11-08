//
//  YcoreIMManager.h
//  YcoreHzKit
//
//  Created by glw on 2021/6/2.
//  Copyright © 2021 Denny. All rights reserved.
//

#import <Foundation/Foundation.h>

///model
#import "YcoreBaseModel.h"

NS_ASSUME_NONNULL_BEGIN

@class YcoreIMMessage;
@class YcoreIMSendMessage;
@class YcoreIMReceiveMessage;
@class YcoreIMASRMessage;
@class YcoreIMASREndMessage;
@class YcoreIMSignMessage;
@class YcoreIMSignEndMessage;
@class YcoreIMSnapshotMessage;
@class YcoreIMSnapshotEndMessage;
@class YcoreIMClauseReadingMessage;
@class YcoreIMClauseReadingTurnPageMessage;
@class YcoreIMClauseReadingEndMessage;
@class YcoreIMCardShowMessage;
@class YcoreIMCardShowEndMessage;
@class YcoreIMSpeechShowMessage;
@class YcoreIMPushScreenMessage;
@class YcoreIMPushScreenEndMessage;
@class YcoreIMLocalClauseReadingTurnPageMessage;
@class YcoreIMLocationMessage;
@class YcoreIMImageAndASRMessage;
@class YcoreIMImageAndASREndMessage;
@class YcoreIMImageReceiveLocationMessage;

/** 消息类型 */
typedef NS_ENUM(NSUInteger, YcoreIMMessageType) {
    YcoreIMMessageType_default = 0,
    /** 语音识别开始 */
    YcoreIMMessageType_asr_start = 1,
    /** 语音识别结束 */
    YcoreIMMessageType_asr_end = 2,
    /** 签名 */
    YcoreIMMessageType_sign = 3,
    /** 签名完成 */
    YcoreIMMessageType_sign_end = 4,
    /** 签名取消 */
    YcoreIMMessageType_sign_cancel = 24,
    /** 截图 */
    YcoreIMMessageType_snapshot = 5,
    /** 截图完成 */
    YcoreIMMessageType_snapshot_end = 6,
    /** 阅读条款 */
    YcoreIMMessageType_clause_reading = 7,
    /** 阅读条款-翻页（由远端发送） */
    YcoreIMMessageType_clause_reading_turn_page = 8,
    /** 阅读条款-完成 */
    YcoreIMMessageType_clause_reading_end = 9,
    /** 证件展示 */
    YcoreIMMessageType_card_show = 10,
    /** 证件展示结束 */
    YcoreIMMessageType_card_show_end = 11,
    /** 话术展示 */
    YcoreIMMessageType_speech_show = 12,
    /** 推屏 */
    YcoreIMMessageType_push_screen = 13,
    /** 推屏结束 */
    YcoreIMMessageType_push_screen_end = 14,
    /** 阅读条款-翻页（由本地发送） */
    YcoreIMMessageType_clause_reading_turn_page_local = 15,
    /** 定位 */
    YcoreIMMessageType_location = 16,
    /** 图片展示并语音识别 */
    YcoreIMMessageType_image_asr_start = 17,
    /** 图片展示并语音识别-结束 */
    YcoreIMMessageType_image_asr_end = 18,
    /** 抄录 */
    YcoreIMMessageType_AuthorizationAndDeclaration_start = 19,
    /** 抄录完成 */
    YcoreIMMessageType_AuthorizationAndDeclaration_end = 20,
    /** 远端语音识别 */
    YcoreIMMessageType_asr_remote = 21,
};

typedef void(^YcoreIMBlock)(NSError  * _Nullable error);
typedef void(^YcoreIMReceiveMessageBlock)(YcoreIMReceiveMessage  * _Nullable message);

@interface YcoreIMManager : NSObject

/** 接收到消息的回调 */
@property (nonatomic,copy)YcoreIMReceiveMessageBlock receiveMessageBlock;

- (void)configIMWithSDKAppID:(NSString *)SDKAppID userId:(NSString *)userId suerSig:(NSString *)userSig completion:(nonnull YcoreIMBlock)completion;

- (void)exitIM;

- (void)sendMessage:(YcoreIMSendMessage *)message completion:(YcoreIMBlock)completion;

@end

#pragma mark —---------------------------------------------- 消息模型
/** 改对象不直接使用，一般使用其子类 */
@interface YcoreIMMessage : YcoreBaseModel

/** 消息类型 */
@property (nonatomic,assign) NSInteger type;

/** 消息类型描述 */
@property (nonatomic,copy) NSString *typeDesc;

@end

#pragma mark —---------------------------------------------- 发送消息模型
/** 此模型的所有属性值（包括从父类继承的），只需考虑赋值 */
@interface YcoreIMSendMessage : YcoreIMMessage

/** 消息内容 */
@property (nonatomic,strong) NSMutableDictionary *data;

/** 接收消息的用户id */
@property (nonatomic,copy) NSString *toUserId;

/** 消息发送或接收时对应话术的唯一表示 */
- (void)setGroupInfo:(NSString *)groupInfo;

- (NSString *)groupInfo;

@end

#pragma mark -------------------- 语音识别开始
@interface YcoreIMASRMessage : YcoreIMSendMessage

/** 设置语音识别的关键字 */
- (void)setSpeechText:(NSString *)speechText;

/** 设置语音识别的否定关键字 */
- (void)setNotSpeechText:(NSString *)notSpeechText;

@end

#pragma mark -------------------- 语音识别结束
@interface YcoreIMASREndMessage : YcoreIMSendMessage

/** 设置语音识别结果 */
- (void)setSpeechResult:(BOOL)speechResult;

@end

#pragma mark -------------------- 签名
@interface YcoreIMSignMessage : YcoreIMSendMessage

/** 二级话术字段，用于标识返回结果归属 */
- (void)setGroupInfo:(NSString *)groupInfo;

/** 设置签字提示内容 */
- (void)setText:(NSString *)text;

/** 设置同屏互动H5地址 */
- (void)setUrl:(NSString *)url;

/** 设置电话号码 */
- (void)setphoneNumber:(NSString *)phoneNumber;

/** 设置保单号 */
- (void)setInsuranceNo:(NSString *)insuranceNo;

/** 设置是否是个贷 */
- (void)setIsGedai:(NSString *)isGedai;
@end

#pragma mark -------------------- 截图
@interface YcoreIMSnapshotMessage : YcoreIMSendMessage

/** 设置识别类型 */
- (void)setActionType:(NSInteger)actionType;

/** 设置识别身份证的正反面 */
- (void)setIsFront:(BOOL)isFront;

@end

#pragma mark -------------------- 阅读条款
@interface YcoreIMClauseReadingMessage : YcoreIMSendMessage

/** 设置同屏互动H5地址 */
- (void)setUrl:(NSString *)url;

/** 设置文件图片地址 */
- (void)setImagePaths:(NSArray *)imagePaths;

/** 设置放开关闭功能的倒计时 */
- (void)setCutdown:(NSInteger)cutdown;

@end

#pragma mark -------------------- 证件展示
@interface YcoreIMCardShowMessage : YcoreIMSendMessage

/** 设置证件图片地址 */
- (void)setCardPath:(NSString *)cardPath;

@end

#pragma mark -------------------- 话术展示
@interface YcoreIMSpeechShowMessage : YcoreIMSendMessage

/** 设置业务标题 */
- (void)setBusinessTitle:(NSString *)businessTitle;

/** 设置业务标题 */
- (void)setSpeechTitle:(NSString *)speechTitle;

/** 设置业务标题 */
- (void)setSpeechContent:(NSString *)speechContent;

/** 是否刷新重置远端UI */
- (void)setShouldReset:(BOOL)shouldReset;

@end

#pragma mark -------------------- 推屏
@interface YcoreIMPushScreenMessage : YcoreIMSendMessage
@end

#pragma mark -------------------- 推屏结束
@interface YcoreIMPushScreenEndMessage : YcoreIMSendMessage
@end

#pragma mark -------------------- 阅读条款-翻页（由本地发送）
@interface YcoreIMLocalClauseReadingTurnPageMessage : YcoreIMSendMessage

- (void)setCurrentPage:(NSInteger)currentPage;

@end

#pragma mark -------------------- 定位
@interface YcoreIMLocationMessage : YcoreIMSendMessage

/** 发送定位消息时，定位信息 */
- (void)setAddress:(NSString *)address;

/** 接收消息的定位信息 */
- (NSString *)address;

@end

#pragma mark -------------------- 图片展示并语音识别
@interface YcoreIMImageAndASRMessage : YcoreIMASRMessage

/** 图片地址 */
- (void)setImageUrl:(NSString *)imageUrl;

@end

#pragma mark -------------------- 图片展示并语音识别-结束
@interface YcoreIMImageAndASREndMessage : YcoreIMASREndMessage
@end


#pragma mark -------------------- 抄录
@interface YcoreIMAuthorizationAndDeclarationMessage : YcoreIMSendMessage

- (void)setUrl:(NSString *)url;

@end


#pragma mark —---------------------------------------------- 接收消息模型
/** 此模型的所有属性值（包括从父类继承的），只需考虑读取 */
@interface YcoreIMReceiveMessage : YcoreIMMessage

/** 消息内容 */
@property (nonatomic,strong) NSDictionary *data;

/** 接收消息的用户id */
@property (nonatomic,copy) NSString *fromUserId;

/** 消息发送或接收时对应话术的唯一表示 */
- (NSString *)groupInfo;

/** 接收消息的data中message是否为success */
- (BOOL)isSuccess;

@end

#pragma mark -------------------- 签名完成
/** 该类一般作消息接收 */
@interface YcoreIMSignEndMessage : YcoreIMReceiveMessage

/** 签名图片地址 */
- (NSString *)signImageUrl;

- (NSString *)signId;

- (NSString *)groupInfo;

@end

#pragma mark -------------------- 签名取消
/** 该类一般作消息接收 */
@interface YcoreIMSignCancelMessage : YcoreIMReceiveMessage

@end

#pragma mark -------------------- 截图完成
/** 该类一般作消息接收 */
@interface YcoreIMSnapshotEndMessage : YcoreIMReceiveMessage

/** 截图图片地址 */
- (NSString *)snapshotImageUrl;

/** 身份证识别姓名结果 */
- (NSString *)name;

/** 身份证识别身份证号结果 */
- (NSString *)idNumber;

/** 身份证识别签发机关结果 */
- (NSString *)issuedOrganization;

/** 身份证识别签发日期结果 */
- (NSString *)issuedAt;

/** 身份证识别失效日期结果 */
- (NSString *)expiredAt;

/** 印章识别结果 */
- (NSString *)sealContent;

@end

#pragma mark -------------------- 阅读条款-翻页
@interface YcoreIMClauseReadingTurnPageMessage : YcoreIMReceiveMessage

- (NSInteger)currentPage;

@end

#pragma mark -------------------- 阅读条款完成
@interface YcoreIMClauseReadingEndMessage : YcoreIMReceiveMessage
@end

#pragma mark -------------------- 证件展示结束
/** 该类一般作消息接收 */
@interface YcoreIMCardShowEndMessage : YcoreIMReceiveMessage
@end

#pragma mark -------------------- 接收定位消息
@interface YcoreIMImageReceiveLocationMessage : YcoreIMReceiveMessage
- (NSString *)address;
@end

#pragma mark -------------------- 远端语音识别消息
@interface YcoreIMImageReceiveASRMessage : YcoreIMReceiveMessage

- (BOOL)isASR;

/** 识别结果 */
- (NSString *)keyword;

@end

#pragma mark -------------------- 接收抄录完成消息
@interface YcoreIMImageAuthorizationAndDeclarationEndMessage : YcoreIMReceiveMessage
@end

NS_ASSUME_NONNULL_END
