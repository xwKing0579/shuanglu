//
//  NSArray+YcoreAdd.h
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/7.
//

#import <Foundation/Foundation.h>
#import <Masonry/Masonry.h>

NS_ASSUME_NONNULL_BEGIN

@interface NSArray (YcoreAdd)

- (void)yc_distributeViewsAlongAxis:(MASAxisType)axisType withFixedSpacing:(CGFloat)fixedSpacing leadSpacing:(CGFloat)leadSpacing tailSpacing:(CGFloat)tailSpacing;

+(NSArray *)yc_arrayWithJsonString:(NSString *)jsonString;
-(NSString *)yc_jsonString;

@end

NS_ASSUME_NONNULL_END
