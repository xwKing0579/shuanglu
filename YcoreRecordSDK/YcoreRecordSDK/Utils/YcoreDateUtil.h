//
//  YcoreDateUtil.h
//  YcoreRecordSDK
//
//  Created by glw on 2020/12/22.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/** 时间转换格式 */
typedef NS_ENUM(NSInteger, YcoreDateFormatterType) {
    
    /** yyyy-MM-dd HH:mm:ss */
    YcoreDateFormatterTypeDefault = 0,
    
    /** yyyy-MM-dd HH:mm */
    YcoreDateFormatterTypeValue1,
    
    /** MM-dd HH:mm */
    YcoreDateFormatterTypeValue2,
    
    /** yyyy-MM-dd */
    YcoreDateFormatterTypeValue3,
    
    /** yyyy-MM */
    YcoreDateFormatterTypeValue4,
    
    /** yyyy年MM月dd日 HH:mm */
    YcoreDateFormatterTypeValue5,
    
    /** MM月dd日 HH:mm */
    YcoreDateFormatterTypeValue6,
    /** yyyy-MM-dd HH:mm:ss SSS */
    YcoreDateFormatterTypeValue7,
    
    /** 可以继续拓展 */
};

@interface YcoreDateUtil : NSObject

/**
 根据第一帧的时间戳，计算当前时间的音视频帧数据时间戳。此方法适用于时间体系稳定且连续（比如本地采集的时间体系），或者以此体系为标准的体系（比如录屏时，以视频的时间戳为标准，计算音频的时间戳）
 
 @param firstFrameTimestamp 第一帧的时间戳(单位：s)
 
 @param firFrameDate   第一帧的时间
 
 @return 返回当前时间在视频时间体系中的时间戳
 */
+(Float64)getTimestampWithFirstFrameTimestamp:(Float64)firstFrameTimestamp firstFrameDate:(NSDate *)firFrameDate;

+ (instancetype)sharedInstance;

/**
 根据字符串,返回date
 @param string 时间字符串
 @param type    时间格式
 */
-(NSDate *)dateFromString:(NSString *)string formatter:(YcoreDateFormatterType)type;

/**
 根据时间戳，返回date
 @param timeStamp 时间戳(单位：毫秒)
 @param type    时间格式
 */
-(NSDate *)dateFromTimeStamp:(NSTimeInterval)timeStamp formatter:(YcoreDateFormatterType)type;


/**
 根据date，返回字符串
 @param date 时间戳
 @param type    返回字符串格式
 */
-(NSString *)stringFromDate:(NSDate *)date formatter:(YcoreDateFormatterType)type;

/**
 * 根据时间戳，返回现在与当时的时间描述
 * @param timeStamp 时间戳
 */
-(NSString *)timeDescriptionFromTimeStamp:(NSTimeInterval)timeStamp;

/**
 根据时间戳，返回字符串
 @param timeStamp 时间戳(单位：毫秒)
 @param type    时间格式
 */
-(NSString *)stringFromTimeStamp:(NSTimeInterval)timeStamp formatter:(YcoreDateFormatterType)type;

/**
 根据时间，返回时间戳(单位：毫秒)
 @param date 时间
 */
-(NSTimeInterval)timeStampFromDate:(NSDate *)date;

/**
 根据时间字符串，返回时间戳(单位：毫秒)
 @param string 时间字符串
 */
-(NSTimeInterval)timeStampFromString:(NSString *)string formatter:(YcoreDateFormatterType)type;

@end

NS_ASSUME_NONNULL_END
