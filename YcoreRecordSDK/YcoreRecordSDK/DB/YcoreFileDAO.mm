//
//  YcoreFileDAO.m
//  YcoreVideoCapture
//
//  Created by 苟欣 on 2017/12/26.
//  Copyright © 2017年 苟欣. All rights reserved.
//

#import "YcoreFileDAO.h"
#import <WCDB/WCDB.h>
#import "YcoreFileBean+WCTTableCoding.h"
#import "YcoreConfiguration.h"
@implementation YcoreFileDAO



/** 查询某个业务单的所有文件 */
+(NSArray <YcoreFileBean *> *)getAllFileWithTransactionId:(NSString *)transactionId {
    WCTTable *table = [YcoreFileDAO getTable];
    NSArray <YcoreFileBean *> *result = [table getObjectsWhere: YcoreFileBean.transactionId == transactionId
                                                       orderBy:YcoreFileBean.fileType.order(WCTOrderedDescending)];
    return result;
}

/** 查询某个业务单的某种类型的所有文件 */
+(NSArray <YcoreFileBean *> *)getAllFileWithTransactionId:(NSString *)transactionId andFileType:(YcoreFileType)fileType {
    WCTTable *table = [YcoreFileDAO getTable];
    NSArray <YcoreFileBean *> *result = [table getObjectsWhere: YcoreFileBean.transactionId == transactionId && YcoreFileBean.fileType == fileType orderBy:YcoreFileBean.videoStartTime.order(WCTOrderedAscending)];
    return result;
}

/** 删除某个业务单的所有文件 */
+(void)deleteAllFileWithTransactionId:(NSString *)transactionId {
    WCTTable *table = [YcoreFileDAO getTable];
    NSArray *allFiles = [table getObjectsWhere:YcoreFileBean.transactionId == transactionId];
    NSFileManager *fileManager = [NSFileManager defaultManager];
    NSString *documentPath =NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES)[0];
    for (YcoreFileBean *file in allFiles) {
        NSString *fullPath = [NSString stringWithFormat:@"%@%@",documentPath,file.filePath];
        [fileManager removeItemAtPath:fullPath error:nil];
    }
    [table deleteObjectsWhere: YcoreFileBean.transactionId == transactionId];
}

/** 删除某个业务单的所有某种类型的文件 */
+(void)deleteAllFileWithTransactionId:(NSString *)transactionId andFileType:(YcoreFileType)fileType {
    WCTTable *table = [YcoreFileDAO getTable];
    NSArray *allTypedFiles = [table getObjectsWhere:YcoreFileBean.transactionId == transactionId && YcoreFileBean.fileType == fileType];
    NSFileManager *fileManager = [NSFileManager defaultManager];
    NSString *documentPath =NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES)[0];
    for (YcoreFileBean *file in allTypedFiles) {
        NSString *fullPath = [NSString stringWithFormat:@"%@%@",documentPath,file.filePath];
        [fileManager removeItemAtPath:fullPath error:nil];
    }
    [table deleteObjectsWhere: YcoreFileBean.transactionId == transactionId && YcoreFileBean.fileType == fileType];
}

/** 删除某个文件 */
+(void)deleteFile:(YcoreFileBean *)file {
    WCTTable *table = [YcoreFileDAO getTable];
    [table deleteObjectsWhere:YcoreFileBean.fileId == file.fileId];
}

+ (void)deleteAllFiles {
    WCTTable *table = [YcoreFileDAO getTable];
    [table deleteAllObjects];
}

/** 插入 */
+(void)insertFileWith:(YcoreFileBean *)fileBean {
    WCTTable *table = [YcoreFileDAO getTable];
    [table insertOrReplaceObject:fileBean];
}
/** 插入多个 */
+(void)insertFilesWith:(NSArray <YcoreFileBean *> *)fileBeanArray {
    WCTTable *table = [YcoreFileDAO getTable];
    [table insertOrReplaceObjects:fileBeanArray];
}

/** 更新 */
+(void)updateFileWith:(YcoreFileBean *)fileBean {
    WCTTable *table = [YcoreFileDAO getTable];
    [table insertOrReplaceObject:fileBean];
}

+(WCTTable *)getTable {
    NSString *documentDir = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES)[0];
    NSString *dbPath = [NSString stringWithFormat:@"%@/db/%@",documentDir,[[YcoreConfiguration sharedInstance] baseDBName]];
    WCTDatabase *dataBase = [[WCTDatabase alloc] initWithPath:dbPath];
    [dataBase createTableAndIndexesOfName:NSStringFromClass([YcoreFileBean class]) withClass:[YcoreFileBean class]];
    WCTTable * table = [dataBase getTableOfName:NSStringFromClass([YcoreFileBean class]) withClass:[YcoreFileBean class]];
    return table;
}


@end
