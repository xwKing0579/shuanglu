//
//  YcoreGetMergeStateService.h
//  YcHttpTool
//
//  Created by 苟欣 on 2018/1/2.
//  Copyright © 2018年 苟欣. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "YcoreCmsService.h"

@protocol YcoreGetMergeStateServiceDelegate <NSObject>

/** 合并中回调 */
-(void)mergeWaiting;
/** 合并成功回调 */
-(void)mergeSuccess;
/** 合并失败回调 */
-(void)mergeError:(NSString *)error;
/** 查询合并结果失败回调 */
-(void)getMergeStateFailedWithMsg:(NSString *)msg;

@end

///获取merge的结果
@interface YcoreGetMergeStateService : YcoreCmsService

@property(nonatomic,weak)id <YcoreGetMergeStateServiceDelegate> delegate;

-(void)getMergeState;

@end
