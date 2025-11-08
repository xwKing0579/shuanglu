//
//  YcoreNetworkStateView.m
//  YcoreRecordSDK
//
//  Created by glw on 2022/8/8.
//

#import "YcoreNetworkStateView.h"

#import "YcoreResourcesBundleUtil.h"

@implementation YcoreNetworkStateView

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.contentMode = UIViewContentModeScaleAspectFit;
    }
    return self;
}

- (void)setNetworkState:(YcoreNetPingState)networkState {
    NSString *imageName = nil;
    switch (networkState) {
        case YcoreNetPingState_Good:
            imageName = @"ycore_network_good";
            break;
        case YcoreNetPingState_Common:
            imageName = @"ycore_network_common";
            break;
        case YcoreNetPingState_Bad:
        case YcoreNetPingState_Unreachable:
            imageName = @"ycore_network_bad";
            break;
        default:
            break;
    }
    
    self.image = [[YcoreResourcesBundleUtil sharedInstance] imageNamed:imageName];
}

@end
