//
//  YcoreShareManager.h
//  YcoreVideoCapture
//
//  Created by 顾龙威 on 2020/6/3.
//  Copyright © 2020 苟欣. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <YcoreRecordSDK/YCOCommonEnum.h>

NS_ASSUME_NONNULL_BEGIN

@interface YcoreShareManager : NSObject

+ (instancetype)sharedInstance;

- (void)shareWithRoomId:(NSString *)roomId
                toUser:(YcoreRTCIdentityType)userType;


- (BOOL)handleOpenURL:url;

- (BOOL)handleOpenUniversalLink:userActivity;


//[WXApi handleOpenURL:url delegate:[WXApiManager sharedManager]]

@end

NS_ASSUME_NONNULL_END
