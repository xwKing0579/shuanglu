//
//  YcoreNetPingManager.h
//  YcoreRecordSDK
//
//  Created by glw on 2022/8/6.
//

#import <Foundation/Foundation.h>

#import "YCOCommonEnum.h"

NS_ASSUME_NONNULL_BEGIN

@interface YcoreNetPingManager : NSObject

/** 是否证件检测 */
@property (nonatomic,assign) BOOL isPing;

/** 检测结果回调 */
@property (nonatomic,copy) void(^stateDidChangedBlock)(YcoreNetPingState state, double ping);

/** 开启检测 */
- (void)startPing;

/** 关闭检测 */
- (void)stopPing;

@end

NS_ASSUME_NONNULL_END
