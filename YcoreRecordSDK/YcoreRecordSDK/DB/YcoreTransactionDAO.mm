//
//  YcoreTransactionDAO.m
//  YcoreVideoCapture
//
//  Created by 苟欣 on 2017/12/26.
//  Copyright © 2017年 苟欣. All rights reserved.
//

#import "YcoreTransactionDAO.h"
#import <WCDB/WCDB.h>
#import "YcoreTransactionBean+WCTTableCoding.h"
#import "YcoreConfiguration.h"
#import "NSArray+YcoreAdd.h"

@implementation YcoreTransactionDAO


/** 通过业务单id，获取对应业务单对象 */
+(YcoreTransactionBean *)getTransactionById:(NSString *)transactionId {
    WCTTable *table = [YcoreTransactionDAO getTable];
    YcoreTransactionBean * result = [table getOneObjectWhere:YcoreTransactionBean.transactionId == transactionId];
    return result;
}

/** 通过业务单id，获取对应InsuranceNo */
+(NSString *)getInsuranceNo:(NSString *)transactionId {
    YcoreTransactionBean *bean = [YcoreTransactionDAO getTransactionById:transactionId];
    NSArray *transactionMetas = [NSArray yc_arrayWithJsonString:bean.transactionMeta];
    NSString *insuranceNo = @"";
    for(NSDictionary *dic in transactionMetas) {
        if ([[dic valueForKey:@"key"] isEqualToString:@"insuranceNo"]) {
            insuranceNo = [dic valueForKey:@"value"];
        }
    }
    return insuranceNo;
}

+ (YcoreTransactionBean *)getTransactionByBusinessKey:(NSString *)businessKey userName:(NSString *)usrName {
    WCTTable *table = [YcoreTransactionDAO getTable];
    NSArray <YcoreTransactionBean *> *result = [table getObjectsWhere:YcoreTransactionBean.businessKey == businessKey && YcoreTransactionBean.account == usrName
                                                              orderBy:YcoreTransactionBean.createTime.order(WCTOrderedDescending)];
    return result.firstObject;
}

/** 获取已上传(所有的)的业务单 */
+(NSArray <YcoreTransactionBean *> *)getUploadedTransactionsByUserName:(NSString *)usrName{
    WCTTable *table = [YcoreTransactionDAO getTable];
    NSArray <YcoreTransactionBean *> *result = [table getObjectsWhere:YcoreTransactionBean.account == usrName && YcoreTransactionBean.uploadState == YcoreUploadStateUploaded
                                                              orderBy:YcoreTransactionBean.createTime.order(WCTOrderedDescending)];
    return result;
}

/** 获取已终止的业务单 */
+(NSArray <YcoreTransactionBean *> *)getTerminationNotContainRejectTransactionsByUserName:(NSString *)usrName {
    WCTTable *table = [YcoreTransactionDAO getTable];
    NSArray <YcoreTransactionBean *> *result = [table getObjectsWhere:YcoreTransactionBean.account == usrName && YcoreTransactionBean.transactionState == YcoreTransactionStateTermination
                                                              orderBy:YcoreTransactionBean.createTime.order(WCTOrderedDescending)];
    return result;
}

/** 获取上传中(所有)的业务单 */
+(NSArray <YcoreTransactionBean *> *)getUploadingTransactionsByUserName:(NSString *)usrName{
    WCTTable *table = [YcoreTransactionDAO getTable];
    NSArray <YcoreTransactionBean *> *result = [table getObjectsWhere:YcoreTransactionBean.account == usrName && (YcoreTransactionBean.uploadState == YcoreUploadStateInUploading || YcoreTransactionBean.uploadState == YcoreUploadStateWaitingUpload || YcoreTransactionBean.uploadState == YcoreUploadStateInMerging)
                                                              orderBy:YcoreTransactionBean.createTime.order(WCTOrderedDescending)];
    return result;
}

/** 获取提交中(所有)的业务单 */
+(NSArray <YcoreTransactionBean *> *)getCommitingTransactionsByUserName:(NSString *)usrName{
    WCTTable *table = [YcoreTransactionDAO getTable];
    NSArray <YcoreTransactionBean *> *result = [table getObjectsWhere:YcoreTransactionBean.account == usrName && YcoreTransactionBean.uploadState == YcoreUploadStateCommiting
                                                              orderBy:YcoreTransactionBean.createTime.order(WCTOrderedDescending)];
    return result;
}

/** 获取未上传(所有)的业务单 */
+(NSArray <YcoreTransactionBean *> *)getNotUploadTransactionsByUserName:(NSString *)usrName {
    WCTTable *table = [YcoreTransactionDAO getTable];
    NSArray <YcoreTransactionBean *> *result = [table getObjectsWhere:YcoreTransactionBean.account == usrName && YcoreTransactionBean.uploadState != YcoreUploadStateUploaded && YcoreTransactionBean.uploadState != YcoreUploadStateNull
                                                              orderBy:YcoreTransactionBean.createTime.order(WCTOrderedDescending)];
    return result;
}

/** 获取未上传(不包含驳回单)的业务单 */
+(NSArray <YcoreTransactionBean *> *)getNotUploadNotContainRejectOrTerminationTransactionsByUserName:(NSString *)usrName{
    WCTTable *table = [YcoreTransactionDAO getTable];
    NSArray <YcoreTransactionBean *> *result = [table getObjectsWhere:YcoreTransactionBean.account == usrName && (YcoreTransactionBean.uploadState != YcoreUploadStateUploaded) && YcoreTransactionBean.rejectType == YcoreRejectTypeNull && YcoreTransactionBean.transactionState != YcoreTransactionStateTermination
                                                              orderBy:YcoreTransactionBean.createTime.order(WCTOrderedDescending)];
    return result;
}

/** 获取上传中(不包含驳回单)的业务单 */
+(NSArray <YcoreTransactionBean *> *)getUploadingNotContainRejectTransactionsByUserName:(NSString *)usrName{
    WCTTable *table = [YcoreTransactionDAO getTable];
    NSArray <YcoreTransactionBean *> *result = [table getObjectsWhere:YcoreTransactionBean.account == usrName && (YcoreTransactionBean.uploadState == YcoreUploadStateInUploading || YcoreTransactionBean.uploadState == YcoreUploadStateWaitingUpload) && YcoreTransactionBean.rejectType == YcoreRejectTypeNull
                                                              orderBy:YcoreTransactionBean.createTime.order(WCTOrderedDescending)];
    return result;
}

/** 获取已上传（不包含驳回单）的业务单 */
+(NSArray <YcoreTransactionBean *> *)getUploadedNotContainRejectTransactionsByUserName:(NSString *)usrName{
    WCTTable *table = [YcoreTransactionDAO getTable];
    NSArray <YcoreTransactionBean *> *result = [table getObjectsWhere:YcoreTransactionBean.account == usrName && YcoreTransactionBean.uploadState == YcoreUploadStateUploaded && YcoreTransactionBean.rejectType == YcoreRejectTypeNull
                                                              orderBy:YcoreTransactionBean.createTime.order(WCTOrderedDescending)];
    return result;
}

+(NSArray *)getAllTransactionByUserName:(NSString *)usrName {
    WCTTable *table = [YcoreTransactionDAO getTable];
    NSArray <YcoreTransactionBean *> *result = [table getObjectsWhere:YcoreTransactionBean.account == usrName
                                                              orderBy:YcoreTransactionBean.createTime.order(WCTOrderedDescending)];
    return result;
}

+(NSArray *)getAllRejectTransactionByUserName:(NSString *)usrName {
    WCTTable *table = [YcoreTransactionDAO getTable];
    NSArray <YcoreTransactionBean *> *result = [table getObjectsWhere:YcoreTransactionBean.account == usrName && YcoreTransactionBean.rejectType != YcoreRejectTypeNull
                                                              orderBy:YcoreTransactionBean.createTime.order(WCTOrderedDescending)];
    return result;
}

/** 获取未上传的驳回业务单 */
+(NSArray <YcoreTransactionBean *> *)getNotUploadRejectTransactionsByUserName:(NSString *)usrName{
    WCTTable *table = [YcoreTransactionDAO getTable];
    NSArray <YcoreTransactionBean *> *result = [table getObjectsWhere:YcoreTransactionBean.account == usrName && YcoreTransactionBean.uploadState != YcoreUploadStateUploaded && YcoreTransactionBean.rejectType != YcoreRejectTypeNull
                                                              orderBy:YcoreTransactionBean.createTime.order(WCTOrderedDescending)];
    return result;
}



/** 获取未上传的微投业务单 */
+(NSArray <YcoreTransactionBean *> *)getNotUploadWechatTransactionsByUserName:(NSString *)usrName {
    WCTTable *table = [YcoreTransactionDAO getTable];
    NSArray <YcoreTransactionBean *> *result = [table getObjectsWhere:
                                                YcoreTransactionBean.account == usrName &&
                                                YcoreTransactionBean.uploadState == YcoreUploadStateNotUpload &&
                                                YcoreTransactionBean.wechatBusinessKey != @""
                                                              orderBy:YcoreTransactionBean.createTime.order(WCTOrderedDescending)];
    return result;
}

+(void)insertOrReplaceTransaction:(YcoreTransactionBean *)transaction {
    WCTTable *table = [YcoreTransactionDAO getTable];
    [table insertOrReplaceObject:transaction];
}

+(void)insertOrReplaceTransactions:(NSArray<YcoreTransactionBean *> *)transactions {
    WCTTable *table = [YcoreTransactionDAO getTable];
    [table insertOrReplaceObjects:transactions];
}

/** 删除某个业务单 */
+(void)deleteTransaction:(YcoreTransactionBean *)transaction {
    WCTTable *table = [YcoreTransactionDAO getTable];
    [table deleteObjectsWhere: YcoreTransactionBean.transactionId == transaction.transactionId];
}

+ (void)deleteAllTransactions {
    WCTTable *table = [YcoreTransactionDAO getTable];
    [table deleteAllObjects];
}

+(WCTTable *)getTable {
    NSString *documentDir = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES)[0];
    NSString *dbPath = [NSString stringWithFormat:@"%@/db/%@",documentDir,[[YcoreConfiguration sharedInstance] baseDBName]];
    WCTDatabase *dataBase = [[WCTDatabase alloc] initWithPath:dbPath];
    [dataBase createTableAndIndexesOfName:NSStringFromClass([YcoreTransactionBean class]) withClass:[YcoreTransactionBean class]];
    WCTTable * table = [dataBase getTableOfName:NSStringFromClass([YcoreTransactionBean class]) withClass:[YcoreTransactionBean class]];
    return table;
}

@end
