//
//  YcoreOpenUrlManager.h
//  YcoreRecordSDK
//
//  Created by glw on 2022/12/5.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface YcoreOpenUrlManager : NSObject

+ (instancetype)sharedInstance;

/**
 解析唤起app的内容
 @param url 内容
 */
-(BOOL)handleOpenURL:(NSURL *)url;

@end

NS_ASSUME_NONNULL_END
