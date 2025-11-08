//
//  YcoreShareManager.m
//  YcoreVideoCapture
//
//  Created by 顾龙威 on 2020/6/3.
//  Copyright © 2020 苟欣. All rights reserved.
//

#import "YcoreShareManager.h"
#import <WXApi.h>
#import "YcoreConfiguration.h"
#import "YcoreConfiguration+URL.h"
#import "WXApiManager.h"
#import "YcoreRTCUserManager.h"

@implementation YcoreShareManager

/// 单例对象
+ (instancetype)sharedInstance {
    static YcoreShareManager *_sharedSingleton = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        //不能再使用alloc方法
        //因为已经重写了allocWithZone方法，所以这里要调用父类的分配空间的方法
        _sharedSingleton = [[super allocWithZone:NULL] init];
        ///微信注册
        [WXApi registerApp:[YcoreConfiguration sharedInstance].wxAppId  universalLink:[YcoreConfiguration sharedInstance].wxUniversalLink];
//        if (DEBUG) {
//            [WXApi startLogByLevel:WXLogLevelDetail logBlock:^(NSString * _Nonnull log) {
//                NSLog(@"log === %@", log);
//            }];
//        }
    });
    return _sharedSingleton;
}

// 防止外部调用alloc 或者 new
+ (instancetype)allocWithZone:(struct _NSZone *)zone {
    return [YcoreShareManager sharedInstance];
}

// 防止外部调用copy
- (id)copyWithZone:(nullable NSZone *)zone {
    return [YcoreShareManager sharedInstance];
}

// 防止外部调用mutableCopy
- (id)mutableCopyWithZone:(nullable NSZone *)zone {
    return [YcoreShareManager sharedInstance];
}

- (void)shareWithRoomId:(NSString *)roomId
                toUser:(YcoreRTCIdentityType)userType
{
    
    NSString *identity = [YcoreRTCUserManager roleFromType:userType];
    
    NSString *webpageUrl = [NSString stringWithFormat:@"%@?id=%@", [YcoreConfiguration sharedInstance].rtcSignUrl, roomId];
    NSString *path = [NSString stringWithFormat:@"pages/index/index?id=%@", roomId];
    if (identity) {
        path = [NSString stringWithFormat:@"pages/index/index?id=%@_%@", identity, roomId];
    }
    UIImage *image = [UIImage imageNamed:@"app_icon"];
    NSData *imageData = UIImageJPEGRepresentation(image, 0.1);
    WXMiniProgramObject *object = [WXMiniProgramObject object];
    object.webpageUrl = webpageUrl;
    object.path = path;
    object.userName = [YcoreConfiguration sharedInstance].wxMiniProgramId;
    object.hdImageData = imageData;
    object.miniProgramType = WXMiniProgramTypeRelease;
    
    WXMediaMessage *message = [WXMediaMessage message];
    message.title = [NSString stringWithFormat:@"通话编号：%@", roomId];
    message.thumbData = imageData;//兼容旧版本节点的图片，小于32KB，新版本优先使用WXMiniProgramObject的hdImageData属性
    message.mediaObject = object;
    SendMessageToWXReq *req = [[SendMessageToWXReq alloc] init];
    req.bText = NO;
    req.message = message;
    req.scene = WXSceneSession;  //目前只支持会话
    [WXApi sendReq:req completion:^(BOOL success) {
        
    }];
}

- (BOOL)handleOpenURL:(id)url {
    return [WXApi handleOpenURL:url delegate:[WXApiManager sharedManager]];
}

- (BOOL)handleOpenUniversalLink:(id)userActivity {
    return [WXApi handleOpenUniversalLink:userActivity delegate:[WXApiManager sharedManager]];
}

@end
