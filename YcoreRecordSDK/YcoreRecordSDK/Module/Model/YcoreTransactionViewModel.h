//
//  YcoreTransactionViewModel.h
//  YcoreVideoCapture
//
//  Created by 苟欣 on 2018/1/5.
//  Copyright © 2018年 苟欣. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#import "YcoreTransactionBean.h"
#import "YCOCommonEnum.h"






@interface YcoreTransactionViewModel : NSObject

-(instancetype)initWithViewModelType:(YcoreTransactionViewModelType)type;

-(void)loadAllTransactions;

#pragma mark - 获取
/**获取所有业务单的数目*/
-(NSInteger)getAllTransactionCount;
/** 获取某个index的transaction */
-(YcoreTransactionBean *)getTransactionAtIndex:(NSInteger)index;
/** 获取某个transactionid的index */
-(NSInteger)getTransactionIndexWithId:(NSString *)transactionId;
#pragma mark - 信息处理
/** 从业务单中获取投保单号 */
-(NSString *)getInsuranceNoAtIndex:( NSInteger)index;
/** 从业务单中获取文件大小 */
-(NSString *)getVideoSizeAtIndex:(NSInteger)index ;
/** 从业务单中获取文件大小 */
-(NSString *)getCreateDateAtIndex:( NSInteger)index;
/** 从业务单中获取文件大小 */
-(UIImage *)getVideoImageAtIndex:(NSInteger)index;
/** 从业务单中获取上传进度 */
-(float)getUploadProgressAtIndex:(NSInteger)index;
/** 从业务单中获取最后更改时间 */
-(NSString *)getTransactionLastUpdateTimeAtIndex:(NSInteger)index;
//检查YcoreTransactionBean是否可传
-(YcoreTransactionCheckResult)getWhetherCanUpload:(YcoreTransactionBean*)transaction;
#pragma mark - 上传相关
-(YcoreTransactionCheckResult)getWhetherCanUploadAtIndex:(NSInteger)index;
@end
