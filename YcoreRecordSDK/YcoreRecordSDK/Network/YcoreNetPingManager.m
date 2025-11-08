//
//  YcoreNetPingManager.m
//  YcoreRecordSDK
//
//  Created by glw on 2022/8/6.
//

#import "YcoreNetPingManager.h"

#import "YcoreRecordSDKDef.h"

#import "STDPingServices.h"



@interface YcoreNetPingManager ()

@property (nonatomic,strong) STDPingServices *pingService;

@property (nonatomic,assign) YcoreNetPingState state;

@end

@implementation YcoreNetPingManager

#pragma mark — Public

- (void)startPing {
    [self.pingService startPing];
    self.isPing = YES;
}

- (void)stopPing {
    [self.pingService cancel];
    self.isPing = NO;
}


#pragma mark — Private

- (instancetype)init {
    self = [super init];
    if (self) {
        
        [self configPingService];
        
    }
    
    return self;
}

- (void)configPingService {
    Ycore_WeakSelf(self)
    
    _pingService = [STDPingServices startPingAddress:@"www.baidu.com" callbackHandler:^(STDPingItem *pingItem, NSArray *pingItems) {
        
        if (pingItem.status != STDPingStatusFinished) {
            
            double ping = 0;
            
            switch (pingItem.status) {
                case STDPingStatusDidStart:
                    //开始
                    break;
                case STDPingStatusDidReceivePacket:
                    ping = pingItem.timeMilliseconds;
//                    NSLog(@"ping == %lf", pingItem.timeMilliseconds);
                    break;
                case STDPingStatusDidTimeout:
                    ping = 301;//400的时候都是不可用
//                    NSLog(@"timeout");
                    break;
                case STDPingStatusDidFailToSendPacket:
                    ping = 301;
//                    NSLog(@"faild");
                    break;
                case STDPingStatusDidReceiveUnexpectedPacket:
                    ping = 301;
//                    NSLog(@"unexpected");
                    break;
                case STDPingStatusError:
                    ping = 401;
//                    NSLog(@"error");
                    break;
                default:
                    break;
            }
            
            [weakself didChangePing:ping];
        }
    }];
    
    _pingService.maximumPingTimes = NSIntegerMax;
}

- (void)didChangePing:(double)ping {
    
    if (ping>0&&ping<=50) {
//        NSLog(@"网络良好");
        self.state = YcoreNetPingState_Good;

    }else if (ping<100){
//        NSLog(@"网络一般");
        self.state = YcoreNetPingState_Good;

    }else if (ping<300){
//        NSLog(@"网络缓慢");
        self.state = YcoreNetPingState_Bad;

    }else if (ping<400){
//        NSLog(@"当前网络请求超时");
        self.state = YcoreNetPingState_Bad;
    }else {
//        NSLog(@"当前网络不可用");
        self.state = YcoreNetPingState_Unreachable;
    }
    
    if (self.stateDidChangedBlock) self.stateDidChangedBlock(self.state, ping);
}

@end
