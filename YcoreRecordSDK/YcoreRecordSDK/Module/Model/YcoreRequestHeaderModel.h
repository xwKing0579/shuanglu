//
//  YcoreRequestHeaderModel.h
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/20.
//

#import "YcoreBaseModel.h"

NS_ASSUME_NONNULL_BEGIN

/** 请求的header参数模型 */
@interface YcoreRequestHeaderModel : YcoreBaseModel

@property (nonatomic,copy) NSString *requestTime;
@property (nonatomic,copy) NSString *appVersion;
@property (nonatomic,copy) NSString *appIp;
@property (nonatomic,copy) NSString *policyId;
@property (nonatomic,copy) NSString *agentCode;
@property (nonatomic,copy) NSString *loginToken;
@property (nonatomic,copy) NSString *serviceUrl;
@property (nonatomic,copy) NSString *serviceId;
@property (nonatomic,copy) NSString *co;
@property (nonatomic,copy) NSString *deviceId;
@property (nonatomic,copy) NSString *deviceInfo;
@property (nonatomic,copy) NSString *url;

@end

NS_ASSUME_NONNULL_END
