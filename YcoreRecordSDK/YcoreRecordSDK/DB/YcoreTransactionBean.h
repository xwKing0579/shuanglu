//
//  YcoreTransactionBean.h
//  YcoreVideoCapture
//
//  Created by 苟欣 on 2017/12/26.
//  Copyright © 2017年 苟欣. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "YCOCommonEnum.h"

///业务单对象
@interface YcoreTransactionBean : NSObject

@property(nonatomic,strong)NSDate *createTime;//创建时间
@property(nonatomic,strong)NSDate *updateTime;//更新时间
@property(nonatomic,copy)NSString *account;//关联的用户名
@property(nonatomic,copy)NSString *transactionId;//业务单的唯一id，主键
@property(nonatomic,copy)NSString *waitTransactionId;//待办的业务id
@property(nonatomic,copy)NSString *businessKey;//业务主键，(投保单号)
@property(nonatomic,copy)NSString *transactionMeta;//业务单信息
@property(nonatomic,assign)YcoreUploadState uploadState;//上传状态
@property(nonatomic,assign)YcoreRejectType rejectType;//被驳回的类型，根据不同类型有不同的重录流程
@property (nonatomic,assign) double auditTime;///质检时间(针对驳回单)
@property (nonatomic,copy) NSString *auditDetails;///驳回理由
@property(nonatomic,copy)NSString *wechatBusinessKey;//微投单号
@property (nonatomic,assign) YcoreTransactionState transactionState;//业务单状态
@property (nonatomic,copy) NSString *transactionName;//业务单名称（主险名称）
@property (nonatomic,copy) NSString *appntName;//投保人
@property (nonatomic,copy) NSString *insuranceType;///保单创建方式
@property (nonatomic,copy) NSString *businessType;///保单类型
@property (nonatomic,copy) NSString *policyNo;///保单号，保全单（即businessType == bq）才会有此字段。
@property (nonatomic,assign) BOOL isNormalFinishedRecord;///是否正常结束的录制，YES：点击保存视频结束的录制，NO异常保存结束视频的录制。


/** 获取insuranceType对应的枚举值*/
- (YcoreInsuranceType)getInsuranceTypeValue;

/** 获取businessType对应的枚举值*/
- (YcorebusinessType)getBusinessTypeValue;

/** 删除与这个业务单关联的信息 */
-(void)deleteAllRelatedInfo;

/** 获取提交至VCS时的参数 */
- (NSDictionary *)getCommitParam;

/** 保存提交至VCS时所需的参数 */
- (void)saveCommitParam:(NSDictionary *)param;

/** 删除提交至VCS时的参数 */
- (void)deleteCommitParam;

@end
