//
//  YcoreBasicConfigModel.h
//  YcoreCommonModel
//
//  Created by 苟欣 on 2018/1/6.
//  Copyright © 2018年 苟欣. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "YcoreCmsLocationModel.h"
@interface YcoreBasicConfigModel : NSObject

@property(nonatomic,copy)NSString *frameSize;
@property(nonatomic,assign)BOOL encrypt;
@property(nonatomic,strong)YcoreCmsLocationModel *cmsLocation;
@property(nonatomic,assign)NSInteger photoLimitCount;
/** 是否允许远程通话;YES:允许；NO:不允许*/
@property (nonatomic,assign) BOOL allowRtc;

@end
