//
//  YcoreGetProfileService.h
//  YcHttpTool
//
//  Created by 苟欣 on 2018/1/2.
//  Copyright © 2018年 苟欣. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "YcoreCmsService.h"

@protocol YcoreGetProfileServiceDelegate <NSObject>
/** 不能继续下去的错误 */
-(void)getProfileFailedWithMsg:(NSString *)msg;
/** profile找不到了，需要重新获取uploadid */
-(void)getProfileFailedWithProfileNotExist;
/** 所有分片都上传成功 */
-(void)getProfileSuccessWithAllBlockFinished;
/** 所有上传了部分分片 */
-(void)getProfileSuccessWithBlockStateList:(NSMutableArray *)blockStateList;
@end


/** 获取profile */
@interface YcoreGetProfileService : YcoreCmsService

@property(nonatomic,weak)id<YcoreGetProfileServiceDelegate> delegate;

-(void)getProfileWithUploadId:(NSString *)uploadId;


@end
