//
//  MonitorFlow.m
//  MonitorFlow
//
//  Created by Yes-Cui on 16/10/27.
//  Copyright © 2016年 Yes-Cui. All rights reserved.
//

#import "YcoreMonitorFlow.h"
#import "YcoreReachability.h"
#import <sys/sysctl.h>
#import <mach/mach.h>
#include <sys/param.h>
#include <sys/mount.h>
#include <ifaddrs.h>
#include <sys/socket.h>
#include <net/if.h>

@implementation YcoreMonitorData

@end

@interface YcoreMonitorFlow ()

@property (nonatomic,strong) NSTimer *timer;

@property (assign, nonatomic) float tempWWANReceived;
@property (assign, nonatomic) float tempWWANSend;
@property (assign, nonatomic) float tempWifiReceived;
@property (assign, nonatomic) float tempWifiSend;


@end

@implementation YcoreMonitorFlow

- (void)startMonitor {
    [self currentFlow];
    self.timer = [NSTimer timerWithTimeInterval:1.0 target:self selector:@selector(refreshFlow) userInfo:nil repeats:YES];
    [[NSRunLoop currentRunLoop] addTimer:self.timer forMode:NSRunLoopCommonModes];
}

- (void)stopMonitor{
    [self.timer invalidate];
}

- (void)refreshFlow{
    YcoreReachability *reachability = [YcoreReachability reachabilityWithHostName:@"www.baidu.com"];//Yes-Cui
    YcoreMonitorData *monitor = [self getMonitorDataDetail];
    switch (reachability.currentReachabilityStatus) {
        case ReachableViaWiFi:
        {
            float wifiSend = monitor.wifiSend - self.tempWifiSend;
            NSLog(@"wifi上传速度：%@",[NSString stringWithFormat:@"%.0f KB/s",wifiSend]);
            if (self.velocityBlock) {
                self.velocityBlock([NSString stringWithFormat:@"%.0f KB/s",wifiSend]);
            }
        }
            break;
        case ReachableViaWWAN:
        {
            float wwanSend = monitor.wwanSend - self.tempWWANSend;
            NSLog(@"wwan上传速度：%@",[NSString stringWithFormat:@"%.0f KB/s",wwanSend]);
            if (self.velocityBlock) {
                self.velocityBlock([NSString stringWithFormat:@"%.0f KB/s",wwanSend]);
            }
        }
            break;
        default:
        {
            if (self.velocityBlock) {
                self.velocityBlock(@"0 KB/s");
            }

        }
            break;
    }

    [self currentFlow];
}


//赋值当前流量
- (void)currentFlow{
    YcoreMonitorData *monitor = [self getMonitorDataDetail];
    self.tempWifiSend = monitor.wifiSend;
    self.tempWifiReceived = monitor.wifiReceived;
    self.tempWWANSend = monitor.wwanSend;
    self.tempWWANReceived = monitor.wwanReceived;
}


//上传、下载总额流量
- (YcoreMonitorData *)getMonitorDataDetail
{
    BOOL success;
    struct ifaddrs *addrs;
    struct ifaddrs *cursor;
    struct if_data *networkStatisc;
    long tempWiFiSend = 0;
    long tempWiFiReceived = 0;
    long tempWWANSend = 0;
    long tempWWANReceived = 0;
    NSString *dataName;
    success = getifaddrs(&addrs) == 0;
    if (success)
    {
        cursor = addrs;
        while (cursor != NULL)
        {
            dataName = [NSString stringWithFormat:@"%s",cursor->ifa_name];

            if (cursor->ifa_addr->sa_family == AF_LINK)
            {
                if ([dataName hasPrefix:@"en"])
                {
                    networkStatisc = (struct if_data *) cursor->ifa_data;
                    tempWiFiSend += networkStatisc->ifi_obytes;
                    tempWiFiReceived += networkStatisc->ifi_ibytes;
                }
                if ([dataName hasPrefix:@"pdp_ip"])
                {
                    networkStatisc = (struct if_data *) cursor->ifa_data;
                    tempWWANSend += networkStatisc->ifi_obytes;
                    tempWWANReceived += networkStatisc->ifi_ibytes;
                }
            }
            cursor = cursor->ifa_next;
        }
        freeifaddrs(addrs);
    }
    YcoreMonitorData *monitorData = [YcoreMonitorData new];
    monitorData.wifiSend = tempWiFiSend/1024;
    monitorData.wifiReceived = tempWiFiReceived/1024;
    monitorData.wwanSend = tempWWANSend/1024;
    monitorData.wwanReceived = tempWWANReceived/1024;
    return monitorData;
}

@end
