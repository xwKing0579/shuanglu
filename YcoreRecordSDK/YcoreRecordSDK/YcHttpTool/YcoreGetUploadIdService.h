//
//  YcoreGetUploadIdService.h
//  YcHttpTool
//
//  Created by 苟欣 on 2018/1/2.
//  Copyright © 2018年 苟欣. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "YcoreCmsService.h"
#import "YcoreCmsResponseObject.h"
@protocol YcoreGetUploadIdServiceDelegate <NSObject>

-(void)getUploadIdWithResponseCode:(YcoreCmsResponseCode)responseCode andData:(id)data;
-(void)getUploadIdFailedWithMsg:(NSString *)msg;

@end


/** 获取uploadId */
@interface YcoreGetUploadIdService : YcoreCmsService

@property(nonatomic,weak)id<YcoreGetUploadIdServiceDelegate> delegate;

/** 获取uploadId */
-(void)getUploadIdWithFileSize:(int64_t)fileSize andChunkCount:(int)chunkCount;

@end
