//
//  YcoreCmsService.m
//  YcHttpTool
//
//  Created by 苟欣 on 2018/1/2.
//  Copyright © 2018年 苟欣. All rights reserved.
//

#import "YcoreCmsService.h"

@implementation YcoreCmsService

-(instancetype)initWithUploadObject:(YcoreUploadObject *)uploadObject {
    self = [super init];
    if(self != nil){
        _uploadObject = uploadObject;
    }
    return self;
}


@end
