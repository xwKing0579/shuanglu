//
//  YcoreUploadFileChunkService.m
//  YcHttpTool
//
//  Created by 苟欣 on 2018/1/2.
//  Copyright © 2018年 苟欣. All rights reserved.
//

#import "YcoreUploadFileChunkService.h"
#import "YcoreCmsConst.h"
#import "YcoreHttpManager.h"
#import "YcoreCmsResponseObject.h"
#import "YcLogTool.h"
#import "YcoreEncryptUtil.h"
#import "ThrottledUploadProtocol.h"
@interface YcoreUploadFileChunkService ()<NSURLSessionDelegate>
/** 请求重试次数 */
@property(nonatomic,assign)NSInteger retryTimes;
@end

@implementation YcoreUploadFileChunkService

-(instancetype)initWithUploadObject:(YcoreUploadObject *)uploadObject {
    self = [super initWithUploadObject:uploadObject];
    if(self != nil){
        _retryTimes = RequestMaxRetyTime;
    }
    return self;
}


-(void)uploadBlockAtIndex:(NSInteger)index withBlockSize:(int64_t)blockSize {
    __weak typeof(self) weakSelf = self;
    dispatch_async(dispatch_get_global_queue(0, 0), ^{
        weakSelf.retryTimes -= 1;
        YcLogInfo(@"uploadBlockAtIndex:begin:index=%ld,blocksize=%lld",(long)index,blockSize);
        /***  拿到对应block的data **/
        NSFileManager *fileManager = [NSFileManager defaultManager];
        if(![fileManager fileExistsAtPath:self.uploadObject.filePath]){
            YcLogError(@"uploadBlockAtIndex:failed:文件不存在,index=%ld,blocksize=%lld,filePath=%@",(long)index,blockSize, weakSelf.uploadObject.filePath);
            [weakSelf failedWithMsg:@"要上传的文件不存在"];
            return ;
        }
        NSFileHandle *readHandle = [NSFileHandle fileHandleForReadingAtPath:self.uploadObject.filePath];
        if (readHandle == nil){
            YcLogError(@"uploadBlockAtIndex:failed:读取文件失败,index=%ld,blocksize=%lld,filePath=%@",(long)index,blockSize,weakSelf.uploadObject.filePath);
            [weakSelf failedWithMsg:@"读取文件失败"];
            return;
        }
        [readHandle seekToFileOffset:(int64_t)index * blockSize];
        NSData *blockData = [readHandle readDataOfLength:(NSUInteger)blockSize];
        [readHandle closeFile];//读完后关闭文件
        if(blockData == nil){
            YcLogError(@"uploadBlockAtIndex:failed:要上传的文件块不存在,index=%ld,blocksize=%lld,filePath=%@",(long)index,blockSize,weakSelf.uploadObject.filePath);
            [weakSelf failedWithMsg:@"要上传的文件块不存在"];
            return;
        }
        
        NSString *localChunkMd5 = [YcoreEncryptUtil dataMD5String:blockData];
        /***  构建request **/
        NSString *uploadId = [[NSUserDefaults standardUserDefaults] stringForKey:self.uploadObject.objectId];
        NSString *urlStr = [NSString stringWithFormat:@"%@/rbu/%@/%@?index=%ld&uploadId=%@",self.uploadObject.baseUrl,self.uploadObject.bucketName,self.uploadObject.objectId,(long)index,uploadId];
        NSMutableURLRequest *request = [YcoreHttpManager createMultipartRequestWith:urlStr
                                                                         parameters:@{@"index":[NSString stringWithFormat:@"%ld",(long)index],@"uploadId":uploadId}
                                                                         fileHolder:[[YcoreMultiPartFileHolder alloc] initWithName:@"file" fileName:self.uploadObject.objectId contentType:@"application/octet-stream" fileData:blockData]
                                                                            headers:@{CmsHeader_TokenKey:self.cmsToken,CmsHeader_ContentMD5Key:localChunkMd5}];
        NSURLSession *session = [NSURLSession sessionWithConfiguration:[NSURLSessionConfiguration defaultSessionConfiguration] delegate:self delegateQueue:nil];;
        [NSURLProtocol registerClass:[ThrottledUploadProtocol class]];
        NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:request completionHandler:^(NSData * _Nullable data, NSURLResponse * _Nullable response, NSError * _Nullable error) {
            if (error != nil) {
                NSString *errMsg = [NSString stringWithFormat:@"上传失败(chunk):%@",error.localizedDescription];
                YcLogError(@"uploadBlockAtIndex:failed:%@,filePath=%@",error.localizedDescription,weakSelf.uploadObject.filePath);
                [weakSelf failedWithMsg: errMsg];
            }else{
                YcoreCmsResponseObject *cmsResponse = [YcoreCmsResponseObject createFromResponseObject:data];
                if(cmsResponse != nil){
                    if(cmsResponse.code == YcoreCmsResponseCodeSuccess){
                        if(cmsResponse.content != nil){
                            id md5Object = [cmsResponse.content objectForKey:CmsContent_BlockMD5Key];
                            if(md5Object != nil && [md5Object isKindOfClass:[NSString class]]){
                                NSString *serverChunkMd5 = (NSString *)md5Object;
                                if(![serverChunkMd5 isEqualToString:localChunkMd5]){
                                    YcLogInfo(@"uploadBlockAtIndex:failed:文件上传失败(md5不同),index=%ld,filePath=%@",(long)index,weakSelf.uploadObject.filePath);
                                    [weakSelf failedWithMsg:@"文件上传失败(md5不同)，请左滑重传"];
                                }else{
                                    YcLogInfo(@"uploadBlockAtIndex:success:index=%ld,filePath=%@",(long)index,weakSelf.uploadObject.filePath);
                                    weakSelf.retryTimes = RequestMaxRetyTime;
                                    [weakSelf.delegate uploadFileBlockSuccessAtIndex:index];
                                }
                            }else{
                                YcLogError(@"uploadBlockAtIndex:failed:分块上传失败(MD5-key不存在),filePath=%@",weakSelf.uploadObject.filePath);
                                [weakSelf failedWithMsg:@"分块上传失败(MD5-key不存在),请左滑重传"];
                            }
                        }else{
                            YcLogError(@"uploadBlockAtIndex:failed:分块上传失败(content为空),filePath=%@",weakSelf.uploadObject.filePath);
                            [weakSelf failedWithMsg:@"分块上传失败(content为空),请左滑重传"];
                        }
                    }else if(cmsResponse.code == YcoreCmsResponseCodeCMSTokenExpire){///上传block时token超时
                        if(weakSelf.retryTimes > 0){
                            YcLogError(@"uploadBlockAtIndex:failed:cmstoken超时,剩余重试次数%ld,filePath=%@",(long)weakSelf.retryTimes,weakSelf.uploadObject.filePath);
                            [weakSelf.cmsTokenProvider getCmsTokenWithComleteBlock:^(NSString *cmsToken, NSError *err) {
                                if(err != nil || cmsToken == nil || [cmsToken isEqualToString:@""]){
                                    YcLogError(@"uploadBlockAtIndex:failed:获取上传Token失败,filePath=%@",weakSelf.uploadObject.filePath);
                                    [weakSelf failedWithMsg:@"请稍后重试,获取上传Token失败"];
                                    return ;
                                }
                                YcLogError(@"uploadBlockAtIndex:failed:获取cmstoken成功,filePath=%@",weakSelf.uploadObject.filePath);
                                [[NSNotificationCenter defaultCenter] postNotificationName:YcoreCmsGetNewCmsTokenNotification object:cmsToken];
                                weakSelf.cmsToken = cmsToken;
                                [weakSelf uploadBlockAtIndex:index withBlockSize:blockSize];
                            }];
                        }else{
                            NSString *errMsg = @"请稍后重试,获取上传Token失败(chunk)";
                            YcLogError(@"uploadBlockAtIndex:failed:获取cmstoken已达到最大重试次数,filePath=%@",weakSelf.uploadObject.filePath);
                            [weakSelf failedWithMsg:errMsg];
                        }
                    }else{
                        NSString *str = [NSString stringWithFormat:@"上传分块失败,错误码%d:%@",cmsResponse.code,cmsResponse.message];
                        YcLogError(@"uploadBlockAtIndex:failed:%@,filePath=%@",str,weakSelf.uploadObject.filePath);
                        [weakSelf failedWithMsg:str];
                    }
                }else{
                    YcLogError(@"uploadBlockAtIndex:failed:返回不是有效的JSON格式,filePath=%@",weakSelf.uploadObject.filePath);
                    [weakSelf failedWithMsg:@"block:返回不是有效的JSON格式"];
                }
            }
        }];
        [dataTask resume];
    });
}


-(void)failedWithMsg:(NSString *)msg {
    [_delegate uploadFileBlockFailedWithMsg:msg];
}

//- (void)URLSession:(NSURLSession *)session task:(NSURLSessionTask *)task didSendBodyData:(int64_t)bytesSent totalBytesSent:(int64_t)totalBytesSent totalBytesExpectedToSend:(int64_t)totalBytesExpectedToSend {
//    static int64_t totalBytesSentPrevious = 0;
//    static NSDate *lastTime = nil;
//
//    if (lastTime == nil) {
//        lastTime = [NSDate date];
//    }
//
//    NSDate *now = [NSDate date];
//    NSTimeInterval interval = [now timeIntervalSinceDate:lastTime];
//
//    if (interval > 1.0) {
//        int64_t bytesPerSecond = (totalBytesSent - totalBytesSentPrevious) / interval;
//        int64_t targetBytesPerSecond = 1 * 1024; // 64KB/s
//        
//        if (bytesPerSecond > targetBytesPerSecond) {
//            [NSThread sleepForTimeInterval:(bytesPerSecond / targetBytesPerSecond) * interval];
//        }
//        
//        lastTime = now;
//        totalBytesSentPrevious = totalBytesSent;
//    }
//}

@end
