//
//  YcoreEncryptUtil.m
//  VideoCapture
//
//  Created by 苟欣 on 2017/11/10.
//  Copyright © 2017年 yuancore. All rights reserved.
//

#import "YcoreEncryptUtil.h"
#import <CommonCrypto/CommonDigest.h>

#import "NSDictionary+YcoreAdd.h"

int32_t const CHUNK_SIZE = 8 * 1024;
@implementation YcoreEncryptUtil

+ (NSString *)base64Md5ForData:(NSData *)data {
    uint8_t * bytes = (uint8_t *)[[self dataMD5:data] bytes];
    return [self base64ForData:bytes length:CC_MD5_DIGEST_LENGTH];
}

+ (NSString *)base64Md5ForFilePath:(NSString *)filePath {
    uint8_t * bytes = (uint8_t *)[[self fileMD5:filePath] bytes];
    return [self base64ForData:bytes length:CC_MD5_DIGEST_LENGTH];
}

+ (NSString *)base64Md5ForFileURL:(NSURL *)fileURL {
    return [self base64Md5ForFilePath:[fileURL path]];
}

+ (NSData *)dataMD5:(NSData *)data {
    if(data == nil) {
        return nil;
    }
    CC_MD5_CTX md5;
    CC_MD5_Init(&md5);
    for (int i = 0; i < data.length; i += CHUNK_SIZE) {
        NSData *subdata = nil;
        if (i <= ((long)data.length - CHUNK_SIZE)) {
            subdata = [data subdataWithRange:NSMakeRange(i, CHUNK_SIZE)];
            CC_MD5_Update(&md5, [subdata bytes], (CC_LONG)[subdata length]);
        } else {
            subdata = [data subdataWithRange:NSMakeRange(i, data.length - i)];
            CC_MD5_Update(&md5, [subdata bytes], (CC_LONG)[subdata length]);
        }
    }
    unsigned char digestResult[CC_MD5_DIGEST_LENGTH * sizeof(unsigned char)];
    CC_MD5_Final(digestResult, &md5);
    return [NSData dataWithBytes:(const void *)digestResult length:CC_MD5_DIGEST_LENGTH * sizeof(unsigned char)];
}

///某个string的md5
+ (NSString *)strMD5String:(NSString *)str {
    if(str == nil){ return @""; }
    NSData *data = [str dataUsingEncoding:NSUTF8StringEncoding];
    return [self dataMD5String:data];
}

+ (NSData *)fileMD5:(NSString*)path {
    NSFileHandle *handle = [NSFileHandle fileHandleForReadingAtPath:path];
    if(handle == nil) {
        return nil;
    }
    CC_MD5_CTX md5;
    CC_MD5_Init(&md5);
    BOOL done = NO;
    while(!done) {
        @autoreleasepool {
            NSData* fileData = [handle readDataOfLength: CHUNK_SIZE];
            CC_MD5_Update(&md5, [fileData bytes], (CC_LONG)[fileData length]);
            if([fileData length] == 0) {
                done = YES;
            }
        }
    }
    unsigned char digestResult[CC_MD5_DIGEST_LENGTH * sizeof(unsigned char)];
    CC_MD5_Final(digestResult, &md5);
    return [NSData dataWithBytes:(const void *)digestResult length:CC_MD5_DIGEST_LENGTH * sizeof(unsigned char)];
}

+ (NSString *)convertMd5Bytes2String:(unsigned char *)md5Bytes {
    return [[NSString stringWithFormat:
             @"%02X%02X%02X%02X%02X%02X%02X%02X%02X%02X%02X%02X%02X%02X%02X%02X",
             md5Bytes[0], md5Bytes[1], md5Bytes[2], md5Bytes[3],
             md5Bytes[4], md5Bytes[5], md5Bytes[6], md5Bytes[7],
             md5Bytes[8], md5Bytes[9], md5Bytes[10], md5Bytes[11],
             md5Bytes[12], md5Bytes[13], md5Bytes[14], md5Bytes[15]
             ] lowercaseString];
}

+ (NSString *)dataMD5String:(NSData *)data {
    unsigned char * md5Bytes = (unsigned char *)[[self dataMD5:data] bytes];
    return [self convertMd5Bytes2String:md5Bytes];
}

+ (NSString *)fileMD5String:(NSString *)path {
    unsigned char * md5Bytes = (unsigned char *)[[self fileMD5:path] bytes];
    if (md5Bytes == NULL) {
        return @"";
    }
    return [self convertMd5Bytes2String:md5Bytes];
}

+ (NSString*)base64ForData:(uint8_t *)input length:(int32_t)length {
    if (input == nil) {
        return nil;
    }
    NSData * data = [NSData dataWithBytes:input length:length];
    return [data base64EncodedStringWithOptions:0];
}

///对字符串的url编码
+ (NSString *)urlEncodeForStr:(NSString *)str {
    NSString *charactersToEscape = @"?!@#$^&%*+,:;='\"`<>()[]{}/\\| ";
    NSCharacterSet *allowedCharacters = [[NSCharacterSet characterSetWithCharactersInString:charactersToEscape] invertedSet];
    return [str stringByAddingPercentEncodingWithAllowedCharacters:allowedCharacters];
}


+ (NSString *)urlEncodeParamOfUrl:(NSString *)url {
    
    if (![url isKindOfClass:[NSString class]])
        return url;
    
    NSArray *arr = [url componentsSeparatedByString:@"?"];
    if (arr.count != 2)
        return url;
    
    NSString *host = arr.firstObject;
    NSString *paramStr = arr.lastObject;
    NSArray *paramArr = [paramStr componentsSeparatedByString:@"&"];
    NSMutableArray *urlEncodeParamArr = [NSMutableArray array];
    [paramArr enumerateObjectsUsingBlock:^(NSString *  _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        NSArray *arr = [obj componentsSeparatedByString:@"="];
        if (arr.count != 2) {
            [urlEncodeParamArr addObject:obj];
        }
        else {
            NSString *key = arr.firstObject;
            NSString *value = arr.lastObject;
            [urlEncodeParamArr addObject:[NSString stringWithFormat:@"%@=%@", key, [self urlEncodeForStr:value]]];
        }
    }];
    
    return [NSString stringWithFormat:@"%@?%@", host, [urlEncodeParamArr componentsJoinedByString:@"&"]];
}
@end
