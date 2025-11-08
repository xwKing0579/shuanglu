//
//  NSDictionary+YcoreAdd.h
//  YcViewLib
//
//  Created by glw on 2020/12/7.
//  Copyright © 2020 苟欣. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface NSDictionary (YcoreAdd)

+(NSDictionary *)yc_dictionaryWithJsonString:(NSString *)jsonString;
-(NSString *)yc_jsonString;

@end

NS_ASSUME_NONNULL_END
