//
//  YcoreVcsResponseObject.m
//  YcHttpTool
//
//  Created by 苟欣 on 2017/12/19.
//  Copyright © 2017年 苟欣. All rights reserved.
//

#import "YcoreVcsResponseObject.h"

@implementation YcoreVcsResponseObject


+(YcoreVcsResponseObject *)createFromResponseObject:(id)responseObject {
//    NSError *error;
//    NSDictionary *dic = [NSJSONSerialization JSONObjectWithData:responseObject options:NSJSONReadingAllowFragments error:&error];
//    if(error == nil){
//        CMSResponseObject *cmsResponseObj = [[CMSResponseObject alloc] init];
//        cmsResponseObj.code = [dic[@"code"] intValue];
//        cmsResponseObj.message = dic[@"message"];
//        id contentValue = dic[@"content"];
//        if(contentValue == nil || [contentValue isKindOfClass:[NSNull class]]){
//            cmsResponseObj.content = [[NSDictionary alloc] init];
//        }else{
//            if([contentValue isKindOfClass:[NSDictionary class]]){
//                cmsResponseObj.content = contentValue;
//            }else if([contentValue isKindOfClass:[NSString class]]){
//                NSString *contentStr = contentValue;
//                NSData *data = [contentStr dataUsingEncoding:NSUTF8StringEncoding];
//                NSError *error1;
//                NSDictionary *dic = [NSJSONSerialization JSONObjectWithData:data options:NSJSONReadingAllowFragments error:&error1];
//                if(error1 != nil){
//                    cmsResponseObj.content = [[NSDictionary alloc] init];
//                }else{
//                    cmsResponseObj.content = dic;
//                }
//            }else{
//                cmsResponseObj.content = [[NSDictionary alloc] init];
//            }
//        }
//        return cmsResponseObj;
//    }else{
//        return nil;
//    }
    return nil;
}


@end
