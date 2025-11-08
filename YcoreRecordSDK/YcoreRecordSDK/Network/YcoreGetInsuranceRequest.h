//
//  YcoreGetInsuranceRequest.h
//  YcoreVideoCapture
//
//  Created by glw on 2020/11/4.
//  Copyright © 2020 兰维杰. All rights reserved.
//

#import "YcoreBaseRequest.h"

#import "YcoreUserManager.h"
#import "YcoreNotificationConfig.h"
#import "YcoreRecordSDKDef.h"
#import "YcoreTransactionDAO.h"
#import "YcoreFileDAO.h"
#import "YcoreTipDAO.h"
#import <YYModel.h>
#import "YcoreHttpManager.h"
#import "YcoreStringUtil.h"
#import "YcoreDateUtil.h"
#import <YYModel.h>
#import "YcoreTransactionModel.h"

/** 后台返回的数据分组枚举值 */
typedef NS_ENUM(NSInteger, YcoreGetInsuranceResponseDataType) {
    /** 待办 */
    YcoreGetInsuranceResponseDataTypeWaiting = 0,
    
    /** 已上传 */
    YcoreGetInsuranceResponseDataTypeUploaded,
    
    /** 驳回 */
    YcoreGetInsuranceResponseDataTypeRejected,
    
    /** 终止 */
    YcoreGetInsuranceResponseDataTypeTermination
};

NS_ASSUME_NONNULL_BEGIN

@interface YcoreGetInsuranceRequest : YcoreBaseRequest

-(void)getInsuranceListWithCompletion:(void(^)(NSError * _Nullable error))completion;

/**
 后台返回的保单数据模型转换为本地数据库保单模型
 @param model   后台返回数据模型
 @param dataType   后台返回的保单分组类型
 @return 返回对应的本地数据库保单模型
 */
+ (YcoreTransactionBean *)transactionBeanFromModel:(YcoreTransactionModel *)model
                                          dataType:(YcoreGetInsuranceResponseDataType)dataType;

@end

NS_ASSUME_NONNULL_END
