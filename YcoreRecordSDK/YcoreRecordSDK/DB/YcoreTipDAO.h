//
//  YcoreTipDAO.h
//  YcoreVideoCapture
//
//  Created by 苟欣 on 2017/12/27.
//  Copyright © 2017年 苟欣. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "YcoreTipBean.h"
@interface YcoreTipDAO : NSObject

/** 获取和某个保单的所有话术 */
+(NSArray *)getAllTipWithTransactionId:(NSString *)transactionId;
/** 获取和某个文件关联的所有话术 */
+(NSArray *)getAllTipWithFileId:(NSString *)fileId;

/** 插入或更新话术 */
+(void)insertTip:(YcoreTipBean *)tip;
/** 插入一组话术 */
+(void)insertTips:(NSArray<YcoreTipBean *> *)tips;

/** 移除和某个保单关联的所有话术 */
+(void)deleteAllTipWithTransactionId:(NSString *)transactionId;
/** 移除和某个文件关联的所有话术 */
+(void)deleteAllTipWithFilesId:(NSString *)fileId;
/** 移除所有话术 */
+ (void)deleteAllTips;


@end
