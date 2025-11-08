//
//  YcoreCmsLocationModel.h
//  YcoreCommonModel
//
//  Created by 苟欣 on 2018/1/6.
//  Copyright © 2018年 苟欣. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface YcoreCmsLocationModel : NSObject

@property(nonatomic,copy)NSString *cmsLocationId;
@property(nonatomic,copy)NSString *accKey;
@property(nonatomic,copy)NSString *secret;
@property(nonatomic,copy)NSString *ipAddr;
@property(nonatomic,copy)NSString *photoBucket;
@property(nonatomic,copy)NSString *videoBucket;
@property(nonatomic,copy)NSString *vcsCommitUrl;

@end
