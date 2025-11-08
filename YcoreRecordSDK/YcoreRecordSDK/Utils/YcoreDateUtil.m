//
//  YcoreDateUtil.m
//  YcoreRecordSDK
//
//  Created by glw on 2020/12/22.
//

#import "YcoreDateUtil.h"

@interface YcoreDateUtil ()

@property (nonatomic,strong) NSDateFormatter *dateFormatter;

@property (nonatomic,assign) YcoreDateFormatterType type;

@end

@implementation YcoreDateUtil

+(Float64)getTimestampWithFirstFrameTimestamp:(Float64)firstFrameTimestamp firstFrameDate:(nonnull NSDate *)firFrameDate
{
    Float64 timestamp = firstFrameTimestamp;
    if (firFrameDate) {
        NSTimeInterval interval = [[NSDate date] timeIntervalSinceDate:firFrameDate];
        timestamp += interval;
    }
    return timestamp;
}

/// 单例对象
+ (instancetype)sharedInstance {
    static YcoreDateUtil *_sharedSingleton = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        //不能再使用alloc方法
        //因为已经重写了allocWithZone方法，所以这里要调用父类的分配空间的方法
        _sharedSingleton = [[super allocWithZone:NULL] init];
    });
    return _sharedSingleton;
}

// 防止外部调用alloc 或者 new
+ (instancetype)allocWithZone:(struct _NSZone *)zone {
    return [YcoreDateUtil sharedInstance];
}

// 防止外部调用copy
- (id)copyWithZone:(nullable NSZone *)zone {
    return [YcoreDateUtil sharedInstance];
}

// 防止外部调用mutableCopy
- (id)mutableCopyWithZone:(nullable NSZone *)zone {
    return [YcoreDateUtil sharedInstance];
}

#pragma mark — Setter
-(void)setType:(YcoreDateFormatterType)type
{
    if (_type == type) {
        return;
    }
    
    _type = type;
    
    switch (type) {
        case YcoreDateFormatterTypeDefault:
            [self.dateFormatter setDateFormat:@"yyyy-MM-dd HH:mm:ss"];
            break;
        case YcoreDateFormatterTypeValue1:
            [self.dateFormatter setDateFormat:@"yyyy-MM-dd HH:mm"];
            break;
        case YcoreDateFormatterTypeValue2:
            [self.dateFormatter setDateFormat:@"MM-dd HH:mm"];
            break;
        case YcoreDateFormatterTypeValue3:
            [self.dateFormatter setDateFormat:@"yyyy-MM-dd"];
            break;
        case YcoreDateFormatterTypeValue4:
            [self.dateFormatter setDateFormat:@"yyyy-MM"];
            break;
        case YcoreDateFormatterTypeValue5:
            [self.dateFormatter setDateFormat:@"yyyy年MM月dd日 HH:mm"];
            break;
        case YcoreDateFormatterTypeValue6:
            [self.dateFormatter setDateFormat:@"MM月dd日 HH:mm"];
            break;
        case YcoreDateFormatterTypeValue7:
            [self.dateFormatter setDateFormat:@"yyyy-MM-dd HH:mm:ss SSS"];
            break;
            
        default:
            break;
    }
}

#pragma mark — Getter
-(NSDateFormatter *)dateFormatter
{
    if (!_dateFormatter) {
        _dateFormatter = [[NSDateFormatter alloc] init];
        [_dateFormatter setTimeZone:[NSTimeZone localTimeZone]];
        [_dateFormatter setDateFormat:@"yyyy-MM-dd HH:mm:ss"];
    }
    return _dateFormatter;
}


#pragma mark — Public
-(NSDate *)dateFromString:(NSString *)string formatter:(YcoreDateFormatterType)type
{
    {
        self.type = type;
        return [self.dateFormatter dateFromString:string];
    }
}

-(NSDate *)dateFromTimeStamp:(NSTimeInterval)timeStamp formatter:(YcoreDateFormatterType)type
{
    NSDate *date = [NSDate dateWithTimeIntervalSince1970:timeStamp/1000.0];
    NSString *string = [self stringFromDate:date formatter:type];
    return [self dateFromString:string formatter:type];
}

-(NSString *)stringFromDate:(NSDate *)date formatter:(YcoreDateFormatterType)type
{
    self.type = type;
    return [self.dateFormatter stringFromDate:date];
}

- (NSString *)stringFromTimeStamp:(NSTimeInterval)timeStamp formatter:(YcoreDateFormatterType)type
{
    NSDate *date = [NSDate dateWithTimeIntervalSince1970:timeStamp/1000.0];
    return [self stringFromDate:date formatter:type];
}

-(NSString *)timeDescriptionFromTimeStamp:(NSTimeInterval)timeStamp
{
    NSDate *createDate = [NSDate dateWithTimeIntervalSince1970:timeStamp/1000.0];
    NSTimeInterval timeInterval = [[NSDate date] timeIntervalSinceDate:createDate];
    
    NSString *string = nil;
    if (timeInterval < 60) {
        string = @"刚刚";
    }
    else if (timeInterval / 60 < 60)
    {
        string = [NSString stringWithFormat:@"%lf分钟前", timeInterval / 60];
    }
    else if (timeInterval / 3600 > 1)
    {
        string = @"1小时前";
    }
    else if (timeInterval / 3600 < 24)
    {
        //显示hh:mm
        string = [[self stringFromDate:createDate formatter:YcoreDateFormatterTypeDefault] componentsSeparatedByString:@" "].lastObject;
    }
    else
    {
        string = [self stringFromDate:createDate formatter:YcoreDateFormatterTypeValue1];
    }
    return string;
}

-(NSTimeInterval)timeStampFromDate:(NSDate *)date
{
    NSTimeInterval timeStamp = 0;
    if ([date isKindOfClass:[NSDate class]]) {
        timeStamp = [date timeIntervalSince1970];
    }
    return timeStamp * 1000;
}

- (NSTimeInterval)timeStampFromString:(NSString *)string formatter:(YcoreDateFormatterType)type
{
    NSDate *date = [self dateFromString:string formatter:type];
    return [self timeStampFromDate:date];
}

@end
