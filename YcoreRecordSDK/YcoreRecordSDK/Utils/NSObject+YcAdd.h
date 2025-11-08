//
//  NSObject+YcAdd.h
//  YcoreVideoCapture
//
//  Created by glw on 2020/11/4.
//  Copyright © 2020 兰维杰. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface NSObject (YcAdd)

+(NSError *)errorWithCode:(NSInteger)code;
+(NSError *)errorWithLocalizedDescription:(NSString * _Nullable)localizedDescription;
+(NSError *)errorWithCode:(NSInteger)code localizedDescription:(NSString * _Nullable)localizedDescription;
+(NSError *)errorWithCode:(NSInteger)code userInfo:(NSDictionary * _Nullable)userInfo;

@end

NS_ASSUME_NONNULL_END
