//
//  YcoreIdCardCaemeraLogic.m
//  YcoreRecordSDK
//
//  Created by glw on 2022/11/29.
//

#import "YcoreIdCardCaemeraLogic.h"

#import "YcoreRecordSDKDef.h"

#import "UIImage+YcoreAdd.h"

#import "YCOHttpManager.h"

@interface YcoreIdCardCaemeraLogic ()

@property (nonatomic,strong) dispatch_queue_t queue;
@property (nonatomic,assign) BOOL isDetecting;
@property (nonatomic,assign) BOOL detectable;///是否开启检测
@property (nonatomic,assign) NSTimeInterval detectInterval;
@property (nonatomic,strong) NSDate *lastDate;// 最近一次检测时间

@property (nonatomic,assign) BOOL isFront;
@property (nonatomic,copy) YcoreIdCardCameraSuccess success;
@property (nonatomic,copy) YcoreIdCardCameraFailure failure;

@end

@implementation YcoreIdCardCaemeraLogic

-(instancetype)init {
    self = [super init];
    if (self) {
        _queue = dispatch_queue_create("YcoreIdCardCaemeraLogic", DISPATCH_QUEUE_SERIAL);
        _isDetecting = NO;
        _detectInterval = 1;
    }
    return self;
}


- (void)startDetectWithIsFront:(BOOL)isFront success:(YcoreIdCardCameraSuccess)success failure:(YcoreIdCardCameraFailure)failure {
    Ycore_WeakSelf(self)
    dispatch_async(_queue, ^{
        if (weakself.isDetecting) return;
        
        weakself.isFront = isFront;
        weakself.success = success;
        weakself.failure = failure;
        weakself.detectable = YES;
        
    });
}

- (void)stopDetect {
    Ycore_WeakSelf(self)
    dispatch_async(_queue, ^{
        weakself.detectable = NO;
    });
}

- (void)updateIsDetecting:(BOOL)isDetecting {
    if (self.queue) {
        Ycore_WeakSelf(self)
        dispatch_async(self.queue, ^{
            weakself.isDetecting = isDetecting;
        });
    }
}

- (void)detectIdCardWithPixelBuffer:(CVPixelBufferRef)pixelBuffer {
    __weak typeof(self) weakself = self;
    CVPixelBufferRetain(pixelBuffer);
    dispatch_async(_queue, ^{
        
        ///如果正在识别，或者识别间隔<设置的间隔，不执行识别
        if (!weakself.detectable || weakself.isDetecting || (weakself.lastDate && fabs([weakself.lastDate timeIntervalSinceNow]) < weakself.detectInterval)) {
            CVPixelBufferRelease(pixelBuffer);
            return;
        }
        
        weakself.isDetecting = YES;
        weakself.lastDate = [NSDate date];
        
        UIImage *image = [UIImage imageFromPixelBuffer:pixelBuffer];
        CVPixelBufferRelease(pixelBuffer);
        
        [weakself detectIdCardWithImage:image isFront:weakself.isFront];
        
    });
}


- (void)detectIdCardWithImage:(UIImage *)image isFront:(BOOL)isFront {
    Ycore_WeakSelf(self)
    [[YCOHttpManager sharedInstance] cutOutIdCardImageWithImage:image isFront:isFront success:^(NSString * _Nonnull imgBase64Str) {
        if (!weakself) return;
        
        [weakself updateIsDetecting:NO];
        
        [weakself stopDetect];
        
        if (weakself.success) weakself.success(imgBase64Str);
        
    } failure:^(YCOBaseError * _Nonnull error) {
        
        [weakself updateIsDetecting:NO];
        
        if (weakself.failure) weakself.failure(error);
    }];
}

@end
