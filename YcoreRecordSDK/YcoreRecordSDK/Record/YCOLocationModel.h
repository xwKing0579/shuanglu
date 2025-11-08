//
//  YcoreLocationModel.h
//  DualRecord
//
//  Created by glw on 2020/9/8.
//

#import <Foundation/Foundation.h>
#import "YcoreRTCUserManager.h"

NS_ASSUME_NONNULL_BEGIN

@interface YCOLocationModel : NSObject

@property (nonatomic,assign) YcoreRTCIdentityType type;

///定位的经度
@property (nonatomic,copy) NSString *longitude;

///定位的纬度
@property (nonatomic,copy) NSString *latitude;

///地位的地理位置
@property (nonatomic,copy) NSString *address;

-(NSDictionary *)modelToDictionary;

@end

NS_ASSUME_NONNULL_END
