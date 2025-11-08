//
//  YcoreSnapshotManager.m
//  YcoreVideoCapture
//
//  Created by 顾龙威 on 2020/4/29.
//  Copyright © 2020 兰维杰. All rights reserved.
//

#import "YcoreSnapshotManager.h"
#import "UIImage+YcoreAdd.h"

@interface YcoreSnapshotManager ()

@property (nonatomic,assign) BOOL snapshot;
@property (nonatomic,strong) dispatch_queue_t snapshotQueue;

@end

@implementation YcoreSnapshotManager

-(instancetype)init
{
    self = [super init];
    if (self) {
        _snapshotQueue = dispatch_queue_create("com.YcoreCapture.snapshot", DISPATCH_QUEUE_SERIAL);
    }
    return self;
}

-(void)startSnapshot
{
    Ycore_WeakSelf(self)
    dispatch_barrier_async(_snapshotQueue, ^{
        weakself.snapshot = YES;
    });
}

-(void)endSnapshot
{
    Ycore_WeakSelf(self)
    dispatch_barrier_async(_snapshotQueue, ^{
        weakself.snapshot = NO;
    });
}

-(BOOL)snapshotEnable
{
    __block BOOL snapshotEnable = NO;
    Ycore_WeakSelf(self)
    dispatch_sync(_snapshotQueue, ^{
        snapshotEnable = weakself.snapshot;
    });
    return snapshotEnable;
}

-(void)snapshotWithCVPixelBuffer:(CVPixelBufferRef)buffer completion:(YcoreSnapshotBlock)completion
{
    if (buffer) {
        CVPixelBufferRetain(buffer);
        Ycore_WeakSelf(self)
        dispatch_async(_snapshotQueue, ^{
            if (completion && weakself.snapshot) {
                weakself.snapshot = NO;
                completion([UIImage imageFromPixelBuffer:buffer]);
            }
            CVPixelBufferRelease(buffer);
        });
    }
}

@end
