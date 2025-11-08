//
//  YcoreNetworkStateView.h
//  YcoreRecordSDK
//
//  Created by glw on 2022/8/8.
//

#import <UIKit/UIKit.h>

#import "YCOCommonEnum.h"

NS_ASSUME_NONNULL_BEGIN

@interface YcoreNetworkStateView : UIImageView

@property (nonatomic,assign) YcoreNetPingState networkState;

@end

NS_ASSUME_NONNULL_END
