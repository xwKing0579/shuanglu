//
//  YcoreTencentRTCManager.h
//  YcoreCapture
//
//  Created by glw on 2020/8/19.
//  Copyright © 2020 yuancore. All rights reserved.
//

#import "YCOBaseRTCManager.h"

NS_ASSUME_NONNULL_BEGIN

@interface YCOTencentRTCManager : YCOBaseRTCManager

@property (nonatomic,copy) NSString *userId;///用户id
@property (nonatomic,copy) NSString *roomId;///通话房间号
@property (nonatomic,copy) NSString *sdkAppId;///被保人手机号
@property (nonatomic,copy) NSString *userSig;///分销人员分公司

@end

NS_ASSUME_NONNULL_END
