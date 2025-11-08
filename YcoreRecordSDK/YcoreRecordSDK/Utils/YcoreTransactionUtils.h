//
//  YcoreTransactionUtils.h
//  YcoreVideoCapture
//
//  Created by 苟欣 on 2018/12/2.
//  Copyright © 2018 苟欣. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN
///工具
@interface YcoreTransactionUtils : NSObject

+(NSDictionary *)getTransactionNumberInfoFromParamStr:(NSString *)paramStr;

+(NSDictionary *)getTransactionNumberInfoFromParamJsonArray:(NSArray *)paramJsonArray;



@end

NS_ASSUME_NONNULL_END
