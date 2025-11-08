//
//  YcoreDetectFaceManager.m
//  YcoreVideoCapture
//
//  Created by glw on 2020/12/7.
//

#import "YcoreDetectFaceManager.h"
#import <Vision/Vision.h>
#import "YcoreRecordSDKDef.h"
#import "UIImage+YcoreAdd.h"

@interface YcoreDetectFaceManager ()

@property (nonatomic,strong) dispatch_queue_t queue;
@property (nonatomic,strong) NSDate *lastDateOfUpdateFaceNum;
@property (nonatomic,strong) NSArray<NSString *> *faceRects;
@property (nonatomic,assign) BOOL isDetectingFace;
@property (nonatomic,assign) BOOL detectable;///是否开启人脸检测
@property (nonatomic,assign) BOOL bufferAvailable;

@end

@implementation YcoreDetectFaceManager

-(instancetype)init {
    self = [super init];
    if (self) {
        
        NSString *label = [NSString stringWithFormat:@"%@", @([[NSDate date] timeIntervalSince1970] * 1000)];
        _queue = dispatch_queue_create([label UTF8String], DISPATCH_QUEUE_SERIAL);
        _detectInterval = [self isOldDevice] ? 2 : 0;
        _bufferAvailable = YES;
        
    }
    return self;
}

- (void)startDetect {
    Ycore_WeakSelf(self)
    dispatch_async(_queue, ^{
        weakself.detectable = YES;
        weakself.faceRects = nil;
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)), weakself.queue, ^{
            if (weakself.faceRects == nil) {
                [weakself updateFace];
            }
        });
    });
}

- (void)stopDetect {
    Ycore_WeakSelf(self)
    dispatch_async(_queue, ^{
        weakself.detectable = NO;
        weakself.isDetectingFace = NO;
    });
}

- (void)setPixelBufferAvailable:(BOOL)bufferAvailable {
    self.bufferAvailable = bufferAvailable;
}

- (void)detectFaceNumWithPixelBuffer:(CVPixelBufferRef)pixelBuffer {
    __weak typeof(self) weakself = self;
    CVPixelBufferRetain(pixelBuffer);
    dispatch_async(_queue, ^{
//        NSLog(@"人脸检测 ------- 开始");
        ///如果正在识别，或者识别间隔<设置的间隔，不执行识别
        if (!weakself.detectable || weakself.isDetectingFace || (weakself.lastDateOfUpdateFaceNum && fabs([weakself.lastDateOfUpdateFaceNum timeIntervalSinceNow]) < weakself.detectInterval)) {
//            NSLog(@"人脸检测 ------- 停止1");
            CVPixelBufferRelease(pixelBuffer);
            return;
        }
        
        ///如果视频帧不可用，设置人脸信息为空，并执行刷新方法。
        if (!weakself.bufferAvailable) {
            CVPixelBufferRelease(pixelBuffer);
            weakself.faceRects = nil;
            [weakself updateFace];
//            NSLog(@"人脸检测 ------- 停止2");
            return;
        }
        
        weakself.isDetectingFace = YES;
        
        [weakself beginDetectFaceNumWithPixelBuffer:pixelBuffer completion:^(BOOL result, NSArray *faceRects) {
            
//            NSLog(@"人脸检测 ------- 结果 %ld", faceRects.count);
            
            if (!result || !weakself.detectable || !weakself.bufferAvailable) {
                weakself.isDetectingFace = NO;
                CVPixelBufferRelease(pixelBuffer);
                return;
            }
            
            ///人脸捕捉
            if (result && faceRects.count > 0) {
                UIImage *faceImage = [UIImage imageFromPixelBuffer:pixelBuffer];
                if (weakself.faceCaptureBlock) weakself.faceCaptureBlock(faceImage);
            }
            
            NSMutableArray *frames = [NSMutableArray array];
            if (Ycore_ValidArray(faceRects)) {
                [faceRects enumerateObjectsUsingBlock:^(VNFaceObservation *  _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
                    CGRect frame = [weakself converRect:obj.boundingBox size:self.preViewSize isFront:NO];
                    [frames addObject:NSStringFromCGRect(frame)];
                }];
            }
            
            weakself.isDetectingFace = NO;
            if (frames.count > 0) {
                weakself.faceRects = [frames copy];
            }
            else {
                weakself.faceRects = nil;
            }
            weakself.lastDateOfUpdateFaceNum = [NSDate date];
            [weakself updateFace];
            
            CVPixelBufferRelease(pixelBuffer);
        }];
    });
}

/**
 单次检测某一帧的人脸
 @param pixelBuffer 图片帧
 @param completion  结果回调
 */
- (void)beginDetectFaceNumWithPixelBuffer:(CVPixelBufferRef)pixelBuffer completion:(void(^)(BOOL result, NSArray *faceRects))completion {
    
    Ycore_WeakSelf(self)
    if (@available(iOS 11.0, *)) {
        CVPixelBufferRetain(pixelBuffer);
        dispatch_async(dispatch_get_global_queue(0, 0), ^{
            VNImageRequestHandler *handler = [[VNImageRequestHandler alloc] initWithCVPixelBuffer:pixelBuffer options:@{}];
            VNDetectFaceRectanglesRequest *request = [[VNDetectFaceRectanglesRequest alloc] initWithCompletionHandler:^(VNRequest * _Nonnull request, NSError * _Nullable error) {
                CVPixelBufferRelease(pixelBuffer);
                dispatch_async(weakself.queue, ^{
                    if (completion) {
                        completion(error ? NO : YES, request.results);
                    }
                });
                
            }];

            [handler performRequests:@[request] error:nil];
        });
    }
    else {
        if (completion) completion(NO, nil);
    }
}

#pragma mark — Private
/** 更新本地人脸描边 */
- (void)updateFace {
    Ycore_WeakSelf(self)
    dispatch_async(_queue, ^{
        NSArray *faceRects = [weakself.faceRects copy];
        dispatch_async(dispatch_get_main_queue(), ^{
            if (weakself.faceRectsBlock) {
                weakself.faceRectsBlock(faceRects);
            }
        });
    });
}


/**
 转换人脸坐标
 @param boundingBox 识别到的人脸比值坐标
 @param size    预览图的大小(或识别内容的大小)
 @param isFront 是否为前置摄像头; YES：是前置摄像头；NO：后置摄像头；
 @return    返回人脸在识别图片（或预览图）中的真实frame
 */
- (CGRect)converRect:(CGRect)boundingBox
                size:(CGSize)size
             isFront:(BOOL)isFront {
    CGFloat w = boundingBox.size.width * size.width;
    CGFloat h = boundingBox.size.height * size.height;
    CGFloat x = boundingBox.origin.x * size.width;
    CGFloat y = boundingBox.origin.y * size.height;
    CGRect rect = CGRectMake(x, y, w, h);
    if (isFront) {
        rect.origin.x = size.width - x - w;
    }
    
        return rect;
}

/** 当前设备是否属于老旧设备 */
- (BOOL)isOldDevice {
    BOOL isOld = NO;
    
    NSString *machineCode = [YcoreDeviceUtil getMachineCode];
    
    //iPad (6th generation)和iPhone 8以前的设备，由于性能较差，为避免人脸检测造成内存过高的问题，检测间隔调长一些。
    if ([machineCode compare:@"iPad7,5"] == NSOrderedDescending || [machineCode compare:@"iPhone10,1"] == NSOrderedDescending)
        isOld = YES;
    
    return isOld;
}
@end
