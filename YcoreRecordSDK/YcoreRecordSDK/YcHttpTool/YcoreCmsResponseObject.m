//
//  YcoreCmsResponseObject.m
//  YcHttpTool
//
//  Created by 苟欣 on 2018/1/3.
//  Copyright © 2018年 苟欣. All rights reserved.
//

#import "YcoreCmsResponseObject.h"

@implementation YcoreCmsResponseObject

+(YcoreCmsResponseObject *)createFromResponseObject:(id)responseObject {
    NSError *error;
    NSDictionary *dic = [NSJSONSerialization JSONObjectWithData:responseObject options:NSJSONReadingAllowFragments error:&error];
    if(error == nil){
        YcoreCmsResponseObject *cmsResponseObj = [[YcoreCmsResponseObject alloc] init];
        cmsResponseObj.code = [dic[@"code"] intValue];
        id messageObject = dic[@"message"];
        if([messageObject isKindOfClass:[NSString class]]){
            cmsResponseObj.message = (NSString *)messageObject;
        }else{
            cmsResponseObj.message = @"";
        }
        id contentValue = dic[@"content"];
        if(contentValue == nil || [contentValue isKindOfClass:[NSNull class]]){
            cmsResponseObj.content = [[NSDictionary alloc] init];
        }else{
            if([contentValue isKindOfClass:[NSDictionary class]]){
                cmsResponseObj.content = contentValue;
            }else if([contentValue isKindOfClass:[NSString class]]){
                NSString *contentStr = contentValue;
                NSData *data = [contentStr dataUsingEncoding:NSUTF8StringEncoding];
                NSError *error1;
                NSDictionary *dic = [NSJSONSerialization JSONObjectWithData:data options:NSJSONReadingAllowFragments error:&error1];
                if(error1 != nil){
                    cmsResponseObj.content = [[NSDictionary alloc] init];
                }else{
                    cmsResponseObj.content = dic;
                }
            }else{
                cmsResponseObj.content = [[NSDictionary alloc] init];
            }
        }
        return cmsResponseObj;
    }else{
        return nil;
    }
}


@end
