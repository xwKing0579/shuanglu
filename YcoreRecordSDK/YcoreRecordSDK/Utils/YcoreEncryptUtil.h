//
//  YcoreEncryptUtil.h
//  VideoCapture
//
//  Created by 苟欣 on 2017/11/10.
//  Copyright © 2017年 yuancore. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface YcoreEncryptUtil : NSObject
///某个data的md5的base64
+ (NSString *)base64Md5ForData:(NSData *)data ;
///某个文件的md5的base64
+ (NSString *)base64Md5ForFilePath:(NSString *)filePath ;
///某个文件的md5的base64s
+ (NSString *)base64Md5ForFileURL:(NSURL *)fileURL;
///某个data的md5
+ (NSString *)dataMD5String:(NSData *)data;
///某个string的md5
+ (NSString *)strMD5String:(NSString *)str;
///某个file的md5
+ (NSString *)fileMD5String:(NSString *)path;
///对字符串的url编码
+ (NSString *)urlEncodeForStr:(NSString *)str;

///对地址中的参数的url编码
+ (NSString *)urlEncodeParamOfUrl:(NSString *)url;
@end
