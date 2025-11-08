//
//  YcoreNetDateManager.m
//  YcoreVideoCapture
//
//  Created by glw on 2020/12/10.
//  Copyright © 2020 兰维杰. All rights reserved.
//

#import "YcoreNetDateManager.h"
#import "YcoreDateUtil.h"
#import "NetAssociation.h"
#import "YcLogTool.h"

@interface YcoreNetDateManager ()<NetAssociationDelegate>

@property (nonatomic,strong) NetAssociation *association;
@property (nonatomic,strong) dispatch_source_t timer;
@property (nonatomic,assign) double interval;

@end

@implementation YcoreNetDateManager

#pragma mark — Public
- (void)getNetDate {
    self.association = [[NetAssociation alloc] initWithServerName:[NetAssociation ipAddrFromName:@"time.apple.com"]];
    self.association.delegate = self;
    self.interval = self.association.offset;
    [self.association sendTimeQuery];
    [self startTimer];
}

-(void)stopUpdateNetDate {
    [self stopTimer];
}


#pragma mark — Private

- (void)startTimer {
    if (!self.timer) {
        self.timer = dispatch_source_create(DISPATCH_SOURCE_TYPE_TIMER, 0, 0, dispatch_get_main_queue());
        dispatch_source_set_timer(self.timer, DISPATCH_TIME_NOW, 1.0f * NSEC_PER_SEC, 0.0f * NSEC_PER_SEC);
        dispatch_source_set_event_handler(self.timer, ^{
//            YcLogInfo(@"YcoreNetDateManager updateNetDateBlock offset == %f", self.association.offset);
//            NSLog(@"offset == %f", self.association.offset);
            if (self.updateNetDateBlock) {
                NSDate *netDate = [NSDate date];
                if (self.interval != self.association.offset) {
                    netDate = [netDate dateByAddingTimeInterval:-self.association.offset];
                    self.interval = self.association.offset;
                }
                else if (self.interval != INFINITY) {
                    netDate = [netDate dateByAddingTimeInterval:-self.interval];
                }
                self.updateNetDateBlock([[YcoreDateUtil sharedInstance] stringFromDate:netDate formatter:YcoreDateFormatterTypeDefault]);
            }
        });
        dispatch_resume(self.timer);
    }
}

- (void)stopTimer {
    if (self.timer) {
        dispatch_source_cancel(self.timer);
        self.timer = nil;
    }
}

#pragma mark — NetAssociationDelegate
- (void)reportFromDelegate {
    
}

@end
