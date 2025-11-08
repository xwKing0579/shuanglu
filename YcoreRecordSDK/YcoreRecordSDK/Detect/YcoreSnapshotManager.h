//
//  YcoreSnapshotManager.h
//  YcoreVideoCapture
//
//  Created by 顾龙威 on 2020/4/29.
//  Copyright © 2020 兰维杰. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "YcoreRecordSDKDef.h"
#import <AVFoundation/AVFoundation.h>

NS_ASSUME_NONNULL_BEGIN

typedef void(^YcoreSnapshotBlock)(UIImage *image);

@interface YcoreSnapshotManager : NSObject

-(void)startSnapshot;
-(void)endSnapshot;

-(BOOL)snapshotEnable;

-(void)snapshotWithCVPixelBuffer:(CVPixelBufferRef)buffer completion:(YcoreSnapshotBlock)completion;

@end

NS_ASSUME_NONNULL_END
