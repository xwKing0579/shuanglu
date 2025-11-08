//
//  YcoreTipDAO.m
//  YcoreVideoCapture
//
//  Created by 苟欣 on 2017/12/27.
//  Copyright © 2017年 苟欣. All rights reserved.
//

#import "YcoreTipDAO.h"
#import <WCDB/WCDB.h>
#import "YcoreTipBean+WCTTableCoding.h"
#import "YcoreConfiguration+URL.h"
@implementation YcoreTipDAO

/** 获取和某个保单关联的所有话术 */
+(NSArray *)getAllTipWithTransactionId:(NSString *)transactionId {
    WCTTable *table = [YcoreTipDAO getTable];
    NSArray *result = [table getObjectsWhere:YcoreTipBean.transactionId == transactionId];
    if(result == nil){
        return [[NSArray alloc] init];
    }
    return result;
}

/** 获取和某个文件关联的所有话术 */
+(NSArray *)getAllTipWithFileId:(NSString *)fileId {
    WCTTable *table = [YcoreTipDAO getTable];
    NSArray *result = [table getObjectsWhere:YcoreTipBean.fileId == fileId];
    if(result == nil){
        return [[NSArray alloc] init];
    }
    return result;
}

+ (void)insertTip:(YcoreTipBean *)tip {
    WCTTable *table = [YcoreTipDAO getTable];
    [table insertOrReplaceObject:tip];
}

/** 插入一组话术 */
+(void)insertTips:(NSArray<YcoreTipBean *> *)tips {
    WCTTable *table = [YcoreTipDAO getTable];
    [table insertObjects:tips];
}

/** 移除和某个保单关联的所有话术 */
+(void)deleteAllTipWithTransactionId:(NSString *)transactionId {
    WCTTable *table = [YcoreTipDAO getTable];
    [table deleteObjectsWhere:YcoreTipBean.transactionId == transactionId];
}

/** 移除和某个文件关联的所有话术 */
+(void)deleteAllTipWithFilesId:(NSString *)fileId {
    WCTTable *table = [YcoreTipDAO getTable];
    [table deleteObjectsWhere:YcoreTipBean.fileId == fileId];
}

+ (void)deleteAllTips {
    WCTTable *table = [YcoreTipDAO getTable];
    [table deleteAllObjects];
}

+(WCTTable *)getTable {
    NSString *documentDir = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES)[0];
    NSString *dbPath = [NSString stringWithFormat:@"%@/db/%@",documentDir,[YcoreConfiguration sharedInstance].baseDBName];
    WCTDatabase *dataBase = [[WCTDatabase alloc] initWithPath:dbPath];
    [dataBase createTableAndIndexesOfName:NSStringFromClass([YcoreTipBean class]) withClass:[YcoreTipBean class]];
    WCTTable * table = [dataBase getTableOfName:NSStringFromClass([YcoreTipBean class]) withClass:[YcoreTipBean class]];
    return table;
}

@end
