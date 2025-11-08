//
//  YcoreTransactionBean.m
//  YcoreVideoCapture
//
//  Created by 苟欣 on 2017/12/26.
//  Copyright © 2017年 苟欣. All rights reserved.
//

#import "YcoreTransactionBean.h"
#import <WCDB/WCDB.h>
#import <YYModel/YYModel.h>
#import "YcoreFileDAO.h"
#import "YcoreTipDAO.h"
#import "YcoreStringUtil.h"
#import "YcoreRecordSDKDef.h"
#import "YcLogTool.h"
#import "YcoreTransactionDAO.h"

@implementation YcoreTransactionBean

WCDB_IMPLEMENTATION(YcoreTransactionBean)
WCDB_SYNTHESIZE(YcoreTransactionBean, transactionId)
WCDB_SYNTHESIZE(YcoreTransactionBean, waitTransactionId)
WCDB_SYNTHESIZE(YcoreTransactionBean, businessKey)
WCDB_SYNTHESIZE(YcoreTransactionBean, account)
WCDB_SYNTHESIZE(YcoreTransactionBean, transactionMeta)
WCDB_SYNTHESIZE(YcoreTransactionBean, uploadState)
WCDB_SYNTHESIZE(YcoreTransactionBean, createTime)
WCDB_SYNTHESIZE(YcoreTransactionBean, updateTime)
WCDB_SYNTHESIZE(YcoreTransactionBean, rejectType)
WCDB_SYNTHESIZE(YcoreTransactionBean, auditTime)
WCDB_SYNTHESIZE(YcoreTransactionBean, auditDetails)
WCDB_PRIMARY(YcoreTransactionBean, transactionId)
WCDB_SYNTHESIZE(YcoreTransactionBean, wechatBusinessKey)
WCDB_SYNTHESIZE(YcoreTransactionBean, transactionState)
WCDB_SYNTHESIZE(YcoreTransactionBean, transactionName)
WCDB_SYNTHESIZE(YcoreTransactionBean, appntName)
WCDB_SYNTHESIZE(YcoreTransactionBean, insuranceType)
WCDB_SYNTHESIZE(YcoreTransactionBean, businessType)
WCDB_SYNTHESIZE(YcoreTransactionBean, policyNo)
WCDB_SYNTHESIZE(YcoreTransactionBean, isNormalFinishedRecord)

-(instancetype)init {
    self = [super init];
    if (self) {
        _createTime = [NSDate date];
        _updateTime = self.createTime;
        _transactionId = [YcoreStringUtil uuidStr];
    }
    return self;
}

/** 删除与这个业务单关联的信息 */
-(void)deleteAllRelatedInfo {
    YcLogInfo(@"%@ %@, transaction == %@", NSStringFromClass([self class]), NSStringFromSelector(_cmd), [self yy_modelToJSONString]);
    /** 删除文件 */
    NSArray *allFiles = [YcoreFileDAO getAllFileWithTransactionId:self.transactionId];
    for (YcoreFileBean *file in allFiles) {
        [file clearFileResource];
    }
    
    [self deleteCommitParam];
    [YcoreTipDAO deleteAllTipWithTransactionId:self.transactionId];
    [YcoreFileDAO deleteAllFileWithTransactionId:self.transactionId];
    
    /** 删除续录相关参数 */
    self.isNormalFinishedRecord = NO;
    [YcoreTransactionDAO insertOrReplaceTransaction:self];
}

- (NSDictionary *)getCommitParam {
    return [[NSUserDefaults standardUserDefaults] objectForKey:self.transactionId];
}

- (void)saveCommitParam:param {
    if (Ycore_ValidDictionary(param)) {
        [[NSUserDefaults standardUserDefaults] setObject:param forKey:self.transactionId];
    }
    else {
        [self deleteCommitParam];
    }
}

- (void)deleteCommitParam {
    [[NSUserDefaults standardUserDefaults] removeObjectForKey:self.transactionId];
}

- (YcoreInsuranceType)getInsuranceTypeValue {
    YcoreInsuranceType type = YcoreInsuranceType_Manual;
    if ([self.insuranceType isEqualToString:@"1"]) {
        type = YcoreInsuranceType_Manual;
    }
    else if ([self.insuranceType isEqualToString:@"2"]) {
        type = YcoreInsuranceType_System;
    }
    return type;
}

- (YcorebusinessType)getBusinessTypeValue {
    YcorebusinessType type = YcorebusinessType_New;
    if ([self.businessType isEqualToString:@"new"]) {
        type = YcorebusinessType_New;
    }
    else if ([self.businessType isEqualToString:@"bq"]) {
        type = YcorebusinessType_Bq;
    }
    return type;
}

@end
