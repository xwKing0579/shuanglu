//
//  YcoreRecordViewController.h
//  YcoreRecordSDK
//
//  Created by glw on 2020/12/23.
//

#import "YcoreBaseViewController.h"

///model
#import "YcoreTipModel.h"

NS_ASSUME_NONNULL_BEGIN

@interface YcoreRecordViewController : YcoreBaseViewController

/** 是否为远程录制。YES：是；NO：不是，即本地录制。 */
@property (nonatomic,assign) BOOL isRTC;
/** 是否校验并显示网络时间 */
@property (nonatomic,assign) BOOL needNetDate;
/** 是否定位 */
@property (nonatomic,assign) BOOL needLocation;
/** 要求的定位地址（比如：上海市，尽量带上行政分级：省、市、县。needLocation为YES时，此值才会生效。） */
@property (nonatomic,copy) NSString *requiredLocationAddress;
/** 远程录制通话房间号 */
@property (nonatomic,copy) NSString *roomId;
/** （如果不是远程录制，此值可以忽略） */
@property (nonatomic,copy) NSString *sdkAppId;
/** TRTC签名如果不是远程录制，此值可以忽略） */
@property (nonatomic,copy) NSString *userSig;
/** TRTC进入房间的userId如果不是远程录制，此值可以忽略） */
@property (nonatomic,copy) NSString *userId;
/** 话术json字符串 */
@property (nonatomic,copy) NSString *tipJsonString;
/** 保单号 */
@property (nonatomic,copy) NSString *transactionId;

/** 起始时长 */
@property (nonatomic,assign) NSInteger startDuration;

/** 返回后回调。 */
@property (nonatomic,copy) void(^backBlock)(void);


@end

NS_ASSUME_NONNULL_END
