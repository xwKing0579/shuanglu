//
//  YcoreVcsResponseObject.h
//  YcHttpTool
//
//  Created by 苟欣 on 2017/12/19.
//  Copyright © 2017年 苟欣. All rights reserved.
//

#import <Foundation/Foundation.h>
///vcs的返回对象
@interface YcoreVcsResponseObject : NSObject

@property (nonatomic,assign)NSInteger code;
@property (nonatomic,copy)NSString *message;
@property (nonatomic,strong)id content;

+(YcoreVcsResponseObject *)createFromResponseObject:(id)responseObject;

@end
