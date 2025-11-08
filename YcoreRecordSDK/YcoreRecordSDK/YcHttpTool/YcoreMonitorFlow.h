//
//  MonitorFlow.h
//  MonitorFlow
//
//  Created by Yes-Cui on 16/10/27.
//  Copyright © 2016年 Yes-Cui. All rights reserved.
//

#import <UIKit/UIKit.h>

typedef void(^NetworkVelocityBlock)(NSString *velocity);

@interface YcoreMonitorData : NSObject

@property (assign, nonatomic) float wwanSend;
@property (assign, nonatomic) float wwanReceived;
@property (assign, nonatomic) float wifiSend;
@property (assign, nonatomic) float wifiReceived;

@end

@interface YcoreMonitorFlow : NSObject

//开始检测
- (void)startMonitor;
//停止检测
- (void)stopMonitor;

@property (nonatomic,copy) NetworkVelocityBlock velocityBlock;

@end

