//
//  YcoreTransactionDAO.h
//  YcoreVideoCapture
//
//  Created by 苟欣 on 2017/12/26.
//  Copyright © 2017年 苟欣. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "YcoreTransactionBean.h"
@interface YcoreTransactionDAO : NSObject

/** 通过业务单id，获取对应业务单对象 */
+(YcoreTransactionBean *)getTransactionById:(NSString *)transactionId;
/** 通过保单号，获取对应业务单对象 */
+(YcoreTransactionBean *)getTransactionByBusinessKey:(NSString *)businessKey userName:(NSString *)usrName;
/** 获取已上传(所有的)的业务单 */
+(NSArray <YcoreTransactionBean *> *)getUploadedTransactionsByUserName:(NSString *)usrName;
/** 获取上传中(所有)的业务单 */
+(NSArray <YcoreTransactionBean *> *)getUploadingTransactionsByUserName:(NSString *)usrName;
/** 获取提交中(所有)的业务单 */
+(NSArray <YcoreTransactionBean *> *)getCommitingTransactionsByUserName:(NSString *)usrName;

/** 获取未上传(所有的)的业务单 */
+(NSArray <YcoreTransactionBean *> *)getNotUploadTransactionsByUserName:(NSString *)usrName;

/** 获取未上传(不包含驳回单、终止单)的业务单 */
+(NSArray <YcoreTransactionBean *> *)getNotUploadNotContainRejectOrTerminationTransactionsByUserName:(NSString *)usrName;
/** 获取上传中(不包含驳回单)的业务单 */
+(NSArray <YcoreTransactionBean *> *)getUploadingNotContainRejectTransactionsByUserName:(NSString *)usrName;
/** 获取已上传（不包含驳回单）的业务单 */
+(NSArray <YcoreTransactionBean *> *)getUploadedNotContainRejectTransactionsByUserName:(NSString *)usrName;
/** 获取已终止的业务单 */
+(NSArray <YcoreTransactionBean *> *)getTerminationNotContainRejectTransactionsByUserName:(NSString *)usrName;

/** 获取所有的保单 */
+(NSArray *)getAllTransactionByUserName:(NSString *)usrName;
/** 获取所有的驳回单 */
+(NSArray *)getAllRejectTransactionByUserName:(NSString *)usrName;
/** 获取未上传的驳回业务单 */
+(NSArray <YcoreTransactionBean *> *)getNotUploadRejectTransactionsByUserName:(NSString *)usrName;
/** 获取未上传的微投业务单 */
+(NSArray <YcoreTransactionBean *> *)getNotUploadWechatTransactionsByUserName:(NSString *)usrName;


/** 插入或者更新 */
+(void)insertOrReplaceTransaction:(YcoreTransactionBean *)transaction;
+(void)insertOrReplaceTransactions:(NSArray<YcoreTransactionBean *> *)transactions;
/** 删除某个业务单 */
+(void)deleteTransaction:(YcoreTransactionBean *)transaction;

/** 清空数据库 */
+ (void)deleteAllTransactions;

/** 通过业务单id，获取对应InsuranceNo */
+(NSString *)getInsuranceNo:(NSString *)transactionId;
@end
