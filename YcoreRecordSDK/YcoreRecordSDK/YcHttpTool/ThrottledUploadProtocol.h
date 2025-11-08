//
//  ThrottledUploadProtocol.h
//  YcoreRecordSDK
//
//  Created by Denny on 2024/7/22.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface ThrottledUploadProtocol : NSObject
@property (nonatomic, strong) NSInputStream *inputStream;
@property (nonatomic, strong) NSTimer *timer;
@property (nonatomic, assign) NSInteger bytesSent;
@end

NS_ASSUME_NONNULL_END
