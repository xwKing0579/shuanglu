//
//  YcoreNetworkQualityModel.h
//  YcoreRecordSDK
//
//  Created by glw on 2022/8/8.
//

#import <Foundation/Foundation.h>

#import "YCOCommonEnum.h"

NS_ASSUME_NONNULL_BEGIN

@interface YcoreNetworkQualityModel : NSObject

@property (nonatomic,copy) NSString *userId;
@property (nonatomic,assign) YcoreNetPingState state;

@end

NS_ASSUME_NONNULL_END
