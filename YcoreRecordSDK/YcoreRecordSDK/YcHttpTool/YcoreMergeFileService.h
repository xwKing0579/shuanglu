//
//  YcoreMergeFileService.h
//  YcHttpTool
//
//  Created by 苟欣 on 2018/1/2.
//  Copyright © 2018年 苟欣. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "YcoreCmsService.h"

@protocol YcoreMergeFileServiceDelegate <NSObject>
/** merge请求成功 */
-(void)sendMergeRequestSuccess;
/** merge请求失败 */
-(void)sendMergeRequestFailedWithMsg:(NSString *)msg;
/** merge时发现profile不存在 */
-(void)sendMergeRequestFailedWithProfileNotExist;

@end


/** 提交merge请求 */
@interface YcoreMergeFileService : YcoreCmsService

@property(nonatomic,weak)id <YcoreMergeFileServiceDelegate> delegate;

/** 告诉服务器，开始合并文件 */
-(void)sendMergeRequest;

@end
