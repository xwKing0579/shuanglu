//
//  YcoreCmsService.h
//  YcHttpTool
//
//  Created by 苟欣 on 2018/1/2.
//  Copyright © 2018年 苟欣. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "YcoreUploadObject.h"

typedef void(^YcoreCmsTokenProviderCompleteBlock)(NSString *cmsToken,NSError *err);

@protocol YcoreCmsTokenProviderProtocol <NSObject>

-(void)getCmsTokenWithComleteBlock:(YcoreCmsTokenProviderCompleteBlock)completeBlock;

@end

/** 基类 */
@interface YcoreCmsService : NSObject
/** 所有相关的service都需要鉴权 */
@property(nonatomic,copy)NSString *cmsToken;
@property (nonatomic,strong)id <YcoreCmsTokenProviderProtocol>cmsTokenProvider;

/** 需要上传的对象 */
@property(nonatomic,strong)YcoreUploadObject *uploadObject;


-(instancetype)initWithUploadObject:(YcoreUploadObject *)uploadObject;

@end
