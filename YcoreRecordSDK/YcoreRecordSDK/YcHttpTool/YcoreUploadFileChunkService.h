//
//  YcoreUploadFileChunkService.h
//  YcHttpTool
//
//  Created by 苟欣 on 2018/1/2.
//  Copyright © 2018年 苟欣. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "YcoreCmsService.h"

@protocol YcoreUploadFileChunkServiceDelegate <NSObject>

/** 上传分片成功 */
-(void)uploadFileBlockSuccessAtIndex:(NSInteger)index;
/** 传分片失败 */
-(void)uploadFileBlockFailedWithMsg:(NSString *)msg;

@end


/** 上传某个分片 */
@interface YcoreUploadFileChunkService : YcoreCmsService

@property(nonatomic,weak)id <YcoreUploadFileChunkServiceDelegate> delegate;
///上传某个index处的
-(void)uploadBlockAtIndex:(NSInteger)index withBlockSize:(int64_t)blockSize;

@end
