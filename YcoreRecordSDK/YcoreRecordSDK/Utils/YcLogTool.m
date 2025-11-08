//
//  YcLogTool.m
//  YcoreCommonLibs
//
//  Created by 苟欣 on 2017/12/14.
//  Copyright © 2017年 苟欣. All rights reserved.
//

#import "YcLogTool.h"
#import <UIKit/UIKit.h>
//#import <YcHttpTool/YcHttpTool.h>
#import "YcoreDeviceUtil.h"
#import "YcoreConfiguration.h"

#define YcLogDirName @"yclog"
#define YcLogFileNameTimeFormat @"yyyy-MM-dd"
#define YcLogTimeFormat @"yyyy-MM-dd HH:mm:ss SSS"

@interface YcLogTool ()

@property(nonatomic,strong)dispatch_queue_t loggerQueue;
@property (nonatomic,strong) NSDateFormatter *fileNameDateFormatter;
@property(nonatomic,strong)NSDateFormatter *dateFormatter;
@property(nonatomic,strong)NSFileHandle *logFileHandle;
@property (nonatomic,copy) NSString *logDirPath;

@end


@implementation YcLogTool


+(YcLogTool *)logger {
    static YcLogTool *logger = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        logger = [[YcLogTool alloc] init];
    });
    return logger;
}

-(instancetype)init {
    self = [super init];
    if(self != nil){
        _loggerQueue = dispatch_queue_create("com.ycore.loggerQueue", DISPATCH_QUEUE_SERIAL);
        _fileNameDateFormatter = [[NSDateFormatter alloc] init];
        _fileNameDateFormatter.dateFormat = YcLogFileNameTimeFormat;
        
        NSFileManager *fileManager = [NSFileManager defaultManager];
        NSString *documentPath =NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES)[0];
        NSString *logDirPath = [documentPath stringByAppendingPathComponent:YcLogDirName];
        _logDirPath = logDirPath;
        ///目录不存在，创建目录
        if(![fileManager fileExistsAtPath:logDirPath]){
            [fileManager createDirectoryAtPath:logDirPath withIntermediateDirectories:YES attributes:nil error:nil];
        }
        
        // 删除过期日志文件
        [self clearExpiredLogFile];
        
        ///当天的日志文件不存在创建文件
        NSString *logFileName = [_fileNameDateFormatter stringFromDate:[NSDate date]];
        NSString *todayLogFilePath = [NSString stringWithFormat:@"%@/%@.txt",logDirPath,logFileName];
        if(![fileManager fileExistsAtPath:todayLogFilePath]){
            NSString *logBeginStr = [NSString stringWithFormat:@"====== log file created =====\n"];
            [fileManager createFileAtPath:todayLogFilePath contents: [logBeginStr dataUsingEncoding:NSUTF8StringEncoding] attributes:nil];
        }
        //打开文件
        _logFileHandle = [NSFileHandle fileHandleForWritingAtPath:todayLogFilePath];
        [_logFileHandle seekToEndOfFile];
        
        ///添加通知
        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(clearFileHandle) name: UIApplicationWillTerminateNotification object:nil];
        
        /** 调整输出到日志中的dateformate */
        _dateFormatter = [[NSDateFormatter alloc] init];
        _dateFormatter.dateFormat = YcLogTimeFormat;
        
        //写入设备、app信息
        NSString *deviceInfo = [NSString stringWithFormat:@"=== device info === \n model = %@, machineCode = %@, systemVersion = %@, appVersion = %@, avalibleDiskSize = %lfM", [YcoreDeviceUtil getDeviceModel], [YcoreDeviceUtil getMachineCode], [YcoreDeviceUtil getSystemVersion], [YcoreDeviceUtil getAppVersion], [YcoreDeviceUtil getDeviceAvalibleDiskSize]];
        [self log:YcLogLevelInfo message:deviceInfo];
    }
    return self;
}

- (NSArray *)getAllLogFilePaths {
    NSArray *subpaths = [[NSFileManager defaultManager] subpathsAtPath:self.logDirPath];
    
    NSMutableArray *tmp = [NSMutableArray arrayWithArray:subpaths];
    if (tmp.count == 0) return nil;
    for (NSInteger i = 0; i < tmp.count - 1; i++) {
        
        for (NSInteger j = 0; j < tmp.count - 1 - i; j++) {
            NSString *path = tmp[j];
            NSDate *date = [_fileNameDateFormatter dateFromString:path.stringByDeletingPathExtension];
            
            NSString *path1 = tmp[j + 1];
            NSDate *date1 = [_fileNameDateFormatter dateFromString:path1.stringByDeletingPathExtension];
            if ([date1 compare:date] == NSOrderedDescending) {
                [tmp exchangeObjectAtIndex:j withObjectAtIndex:j + 1];
            }
        }
        
    }
    
    NSMutableArray *arr = [NSMutableArray array];
    for (NSString *path in tmp) {
        [arr addObject:[self.logDirPath stringByAppendingPathComponent:path]];
    }
    return [arr copy];
}


-(void)sendLogInfoToServer:(NSString *)serverUrl with:(NSString *)logInfo {
    //    NSString *dateStr = [_dateFormatter stringFromDate:[NSDate date]];
    //    NSDictionary *param = @{@"appVersion":@"1.2.1",
    //                            @"company":@"taikang",
    //                            @"date":dateStr,
    //                            @"messages":logInfo,
    //                            @"phoneType":@"iOS"
    //                            };
    //
    //    NSString *url = [NSString stringWithFormat:@"%@/ycorelog/app/master/log",serverUrl];
    //    NSMutableURLRequest *request = [YcHttpTool createHttpRequestWith:url
    //                               method:HTTPMethodPost
    //                           parameters:param
    //                             encoding:ParameterEncodingJSONBody
    //                              headers:nil];
    //    [YcHttpTool sendRequestWith:request successBlock:^(NSData *data) {
    //
    //    } failedBlock:^(NSError *error) {
    //
    //    } ];
}

-(void)sendLogFileToServer:(NSString *)serverUrl {
    
}

-(void)log:(YcLogLevel)logLevel message:(NSString *)msg {
    
    if ([YcoreConfiguration sharedInstance].isDebug)
        NSLog(@"%@", msg);
    
    if ([YcoreDeviceUtil getDeviceAvalibleDiskSize] < 1)
        return;
    
    __weak typeof(self) weakSelf = self;
    dispatch_async(_loggerQueue, ^{
        NSString *timeStr = [weakSelf.dateFormatter stringFromDate:[NSDate date]];
        NSString *finalStr = nil;
        switch (logLevel) {
            case YcLogLevelInfo:
                finalStr = [NSString stringWithFormat:@"[Info][%@]%@\n",timeStr,msg];
                break;
            case YcLogLevelDebug:
                finalStr = [NSString stringWithFormat:@"[DEBUG][%@]%@\n",timeStr,msg];
                break;
            case YcLogLevelError:
                finalStr = [NSString stringWithFormat:@"[Error][%@]%@\n",timeStr,msg];
                break;
            case YcLogLevelWarning:
                finalStr = [NSString stringWithFormat:@"[Warning][%@]%@\n",timeStr,msg];
                break;
        }
        [weakSelf.logFileHandle writeData:[finalStr dataUsingEncoding:NSUTF8StringEncoding]];
    });
}

-(void)clearFileHandle {
    [self.logFileHandle closeFile];
}

- (void)clearExpiredLogFile {
    // 过期时长
    NSTimeInterval interval = 60 * 24 * 3600;
    
    NSArray *files = [self getAllLogFilePaths];
    
    [files enumerateObjectsUsingBlock:^(NSString * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        NSString *fileName = obj.lastPathComponent;
        fileName = [fileName stringByDeletingPathExtension];
        NSDate *fileDate = [self.fileNameDateFormatter dateFromString:fileName];
        if (!fileDate || [[NSDate date] timeIntervalSinceDate:fileDate] > interval)
            [[NSFileManager defaultManager] removeItemAtPath:obj error:nil];
    }];
}

- (void)clearAllLogFile {
    
    NSArray *files = [self getAllLogFilePaths];
    
    [files enumerateObjectsUsingBlock:^(NSString * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        [[NSFileManager defaultManager] removeItemAtPath:obj error:nil];
    }];
}

@end

