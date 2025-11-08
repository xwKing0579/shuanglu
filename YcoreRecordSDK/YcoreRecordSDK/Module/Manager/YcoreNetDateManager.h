//
//  YcoreNetDateManager.h
//  YcoreVideoCapture
//
//  Created by glw on 2020/12/10.
//  Copyright © 2020 兰维杰. All rights reserved.
//

#import <Foundation/Foundation.h>

#import "YCOBaseError.h"

NS_ASSUME_NONNULL_BEGIN

@interface YcoreNetDateManager : NSObject

@property (nonatomic,copy) void(^updateNetDateBlock)(NSString * netDateString);

- (void)getNetDate;

- (void)stopUpdateNetDate;

@end

NS_ASSUME_NONNULL_END
