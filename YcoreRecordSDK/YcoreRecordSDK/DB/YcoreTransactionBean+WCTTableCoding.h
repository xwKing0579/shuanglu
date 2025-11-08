//
//  YcoreTransactionBean+WCTTableCoding.h
//  YcoreRecordSDK
//
//  Created by glw on 2020/12/22.
//

#import "YcoreTransactionBean.h"
#import <WCDB/WCDB.h>

@interface YcoreTransactionBean (WCTTableCoding) <WCTTableCoding>

WCDB_PROPERTY(transactionId)
WCDB_PROPERTY(waitTransactionId)
WCDB_PROPERTY(businessKey)
WCDB_PROPERTY(account)
WCDB_PROPERTY(transactionMeta)
WCDB_PROPERTY(uploadState)
WCDB_PROPERTY(createTime)
WCDB_PROPERTY(updateTime)
WCDB_PROPERTY(rejectType)
WCDB_PROPERTY(auditTime)
WCDB_PROPERTY(auditDetails)
WCDB_PROPERTY(wechatBusinessKey)
WCDB_PROPERTY(transactionState)
WCDB_PROPERTY(transactionName)
WCDB_PROPERTY(appntName)
WCDB_PROPERTY(insuranceType)
WCDB_PROPERTY(businessType)
WCDB_PROPERTY(policyNo)
WCDB_PROPERTY(isNormalFinishedRecord)
@end
