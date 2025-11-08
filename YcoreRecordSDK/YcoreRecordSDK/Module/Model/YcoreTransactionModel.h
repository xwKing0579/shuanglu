//
//  YcoreTransactionModel.h
//  YcoreVideoCapture
//
//  Created by 顾龙威 on 2020/4/8.
//  Copyright © 2020 兰维杰. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface YcoreTransactionModel : NSObject

@property (nonatomic,copy) NSString *riskName;///险种
@property (nonatomic,copy) NSString *makeTime;///创建时间
@property (nonatomic,copy) NSString *riskParam;
@property (nonatomic,copy) NSString *insuranceNo;///投保单号
@property (nonatomic,copy) NSString *policyNo;///保单号，保全单（即businessType == bq）才会有此字段。
@property (nonatomic,copy) NSString *appntName;///投保人
@property (nonatomic,copy) NSString *state;///保单状态
@property (nonatomic,copy) NSString *rejectType;
@property (nonatomic,copy) NSString *insuranceType;/// 1-手工单  2-系统单
@property (nonatomic,copy) NSString *businessType;/// new-新单  bq-保全

@end

NS_ASSUME_NONNULL_END
