//
//  YcoreFileDAO.h
//  YcoreVideoCapture
//
//  Created by 苟欣 on 2017/12/26.
//  Copyright © 2017年 苟欣. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "YcoreFileBean.h"
///文件表的dao
@interface YcoreFileDAO : NSObject

/** 查询某个业务单的所有文件 */
+(NSArray <YcoreFileBean *> *)getAllFileWithTransactionId:(NSString *)transactionId;
/** 查询某个业务单的某种类型的所有文件 */
+(NSArray <YcoreFileBean *> *)getAllFileWithTransactionId:(NSString *)transactionId andFileType:(YcoreFileType)fileType;
/** 删除某个业务单的所有文件 */
+(void)deleteAllFileWithTransactionId:(NSString *)transactionId;
/** 删除某个业务单的所有某种类型的文件 */
+(void)deleteAllFileWithTransactionId:(NSString *)transactionId andFileType:(YcoreFileType)fileType;
/** 删除某个文件 */
+(void)deleteFile:(YcoreFileBean *)file;
/** 删除算有文件 */
+ (void)deleteAllFiles;
/** 插入 */
+(void)insertFileWith:(YcoreFileBean *)fileBean;
/** 插入多个 */
+(void)insertFilesWith:(NSArray <YcoreFileBean *> *)fileBeanArray;
/** 更新 */
+(void)updateFileWith:(YcoreFileBean *)fileBean;
@end
