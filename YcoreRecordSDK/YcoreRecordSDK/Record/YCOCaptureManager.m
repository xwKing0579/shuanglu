//
//  YcoreCaptureManager.m
//  YcoreCapture
//
//  Created by glw on 2020/7/21.
//  Copyright © 2020 yuancore. All rights reserved.
//

#import "YCOCaptureManager.h"
#import "YcoreAuthorizationUtil.h"
#import "YCOAVWriter.h"
#import "YCOAudioCapturor.h"
#import "YcoreDeviceUtil.h"

#import "YcLogTool.h"

@interface YCOCaptureManager ()<AVCaptureVideoDataOutputSampleBufferDelegate,AVCaptureAudioDataOutputSampleBufferDelegate, AVCaptureMetadataOutputObjectsDelegate, YcoreAudioCapturorDelegate>

@property(nonatomic,strong)AVCaptureSession *captureSession;//捕获的session
@property (nonatomic,strong) UIView *previewView;
@property(nonatomic,strong)AVCaptureVideoPreviewLayer *videoPreviewLayer;//预览的layer
@property(nonatomic,strong)dispatch_queue_t sampleOutQueue;
@property(nonatomic,strong)dispatch_queue_t sessionQueue;

/** video相关  */
@property (nonatomic,assign) BOOL isCaptureVideo;
@property(nonatomic,strong)AVCaptureVideoDataOutput *videoOutput;//视频的输出
@property(nonatomic,strong)AVCaptureDeviceInput *videoInput;///视频的输入
@property(nonatomic,strong)AVCaptureDevice *videoDevice;//摄像头
@property (nonatomic,assign) AVCaptureVideoOrientation videoOrientation;

/** audio相关 */
@property (nonatomic,assign) BOOL isCaptureAudio;
//@property(nonatomic,strong)AVCaptureAudioDataOutput *audioOutput;//音频的输出
//@property(nonatomic,strong)AVCaptureDeviceInput *audioInput;///音频的输入
//@property(nonatomic,strong)AVCaptureDevice *audioDevice;//麦克风

/** metadata相关 */
@property(nonatomic,strong)AVCaptureMetadataOutput *metadataOutput;

/** 人脸检测 */
@property (nonatomic,assign) BOOL isFaceLocation;///是否开启人脸检测

@end

@implementation YCOCaptureManager
{
    BOOL _isAddObserve;
}

-(instancetype)initWithPreviewView:(UIView *)previewView
{
    self = [super init];
    if (self) {
        self.previewView = previewView;
        self.videoOrientation = [self videoOrientationFromCurrentDeviceOrientation];
        dispatch_queue_attr_t attr = dispatch_queue_attr_make_with_qos_class(DISPATCH_QUEUE_SERIAL, QOS_CLASS_USER_INTERACTIVE, -1);

        self.sessionQueue = dispatch_queue_create("com.ycoreRecordSDK.YcoreCaptureManager.captureSession", attr);
    }
    return self;
}

- (void)setupVideoCapture {
    dispatch_async(self.sessionQueue, ^{
        [self yc_setupVideoCapture];
    });
}

-(void)startCaptureVideo
{
    dispatch_async(self.sessionQueue, ^{
        [self yc_startCaptureVideo];
    });
}

-(void)stopCaptureVideo
{
    dispatch_async(self.sessionQueue, ^{
        [self yc_stopCaptureVideo];
    });
}

- (void)setupAudioCapture {
    dispatch_async(self.sessionQueue, ^{
        [self yc_setupAudioCapture];
    });
}

- (void)startCaptureAudio
{
    dispatch_async(self.sessionQueue, ^{
        [self yc_startCaptureAudio];
    });
}

-(void)stopCaptureAudio
{
    dispatch_async(self.sessionQueue, ^{
        [self yc_stopCaptureAudio];
    });
}

-(void)switchCamera
{
    dispatch_async(self.sessionQueue, ^{
        [self yc_switchCamera];
    });
}
- (BOOL)isPositionFront {
    return self.videoInput.device.position == AVCaptureDevicePositionFront;
}

-(void)stopCapture
{
    [self stopCaptureAudio];
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_HIGH, 0), ^{
        [self->_videoPreviewLayer removeFromSuperlayer];
        for (AVCaptureInput * input in self.captureSession.inputs) {
            [self.captureSession removeInput:input];
        }
        
        for (AVCaptureOutput * output in self.captureSession.outputs) {
            [self.captureSession removeOutput:output];
        }
        [self.captureSession stopRunning];
        self.captureSession = nil;
        self->_videoPreviewLayer = nil;
        
    });
}

- (void)startFaceLocation {
    _isFaceLocation = YES;
}

- (void)stopFaceLocation {
    _isFaceLocation = NO;
}

#pragma mark — Private
/** 检测相机与麦克风的授权 */
-(void)checkAuthorization
{
    __weak typeof(self) weakself = self;
    [YcoreAuthorizationUtil handleAudioAndVideoAuthorizationWithCompletion:^(YcoreAuthorizationStatus status) {
        if (status == YcoreAuthorizationStatus_Yes) {
            dispatch_async(self.sessionQueue, ^{
                [weakself yc_setupVideoCapture];
                [weakself yc_setupAudioCapture];
            });
            if (weakself.completion) {
                weakself.completion(nil);
            }
        }
        else {
            [weakself performAuthorizationUnavaialable];
        }
    }];
}

- (void)yc_setupVideoCapture {
    YcLogInfo(@"YCOCaptureManager yc_setupVideoCapture");
    _isCaptureVideo = NO;
    _sampleOutQueue = dispatch_queue_create("com.ycoreRecordSDK.YcoreCaptureManager.sampleBuffer", DISPATCH_QUEUE_SERIAL);
    _captureSession = [[AVCaptureSession alloc] init];
//    if ([_captureSession canSetSessionPreset:AVCaptureSessionPreset1280x720]) {
//        _captureSession.sessionPreset = AVCaptureSessionPreset1280x720;
//    }
//    else if ([_captureSession canSetSessionPreset:AVCaptureSessionPreset640x480])
//    {
//        _captureSession.sessionPreset = AVCaptureSessionPreset640x480;
//    }
    _captureSession.sessionPreset = AVCaptureSessionPreset640x480;
    AVCaptureDevicePosition position = self.isDefaultFront ? AVCaptureDevicePositionFront : AVCaptureDevicePositionBack;
    
    AVCaptureDeviceDiscoverySession *devicesIOS10 = [AVCaptureDeviceDiscoverySession  discoverySessionWithDeviceTypes:@[AVCaptureDeviceTypeBuiltInWideAngleCamera] mediaType:AVMediaTypeVideo position:position];
    NSArray *cameras = devicesIOS10.devices;
    for (AVCaptureDevice *camera in cameras) {
        if ([camera position] == position)
        {
            _videoDevice = camera;
            break;
        }
    }
    
    YcLogInfo(@"position = %ld, videoDevice == %@", _videoDevice.position, _videoDevice);
    if (!_videoDevice) {
        NSString *msg = [NSString stringWithFormat:@"未找到可用的%@摄像头", self.isDefaultFront ? @"前置" : @"后置"];
        NSError *error = [NSError errorWithDomain:@"setupVideoCapture" code:0 userInfo:@{NSLocalizedDescriptionKey : msg}];
        [self performCaptureFail:YcoreBaseErrorType_Null systemError:error];
        YcLogError(@"YCOCaptureManager yc_setupVideoCapture：%@", msg);
        return;
    }
    
    ///帧率
    CMTime frameDuration = CMTimeMake(1, 30);
    BOOL frameRateSupported = NO;
    NSError *error = nil;
    
    for (AVFrameRateRange *range in [_videoDevice.activeFormat videoSupportedFrameRateRanges]) {
        if (CMTIME_COMPARE_INLINE(frameDuration, >=, range.minFrameDuration) &&
            CMTIME_COMPARE_INLINE(frameDuration, <=, range.maxFrameDuration)) {
            frameRateSupported = YES;
        }
    }
    
    if (frameRateSupported && [_videoDevice lockForConfiguration:&error]) {
        [_videoDevice setActiveVideoMaxFrameDuration:frameDuration];
        [_videoDevice setActiveVideoMinFrameDuration:frameDuration];
        [_videoDevice unlockForConfiguration];
    }
    
    NSError *err = nil;
    _videoInput  = [[AVCaptureDeviceInput alloc] initWithDevice:_videoDevice error:&err];
    _videoOutput = [[AVCaptureVideoDataOutput alloc] init];
    _videoOutput.alwaysDiscardsLateVideoFrames = YES;
        
    if([_captureSession canAddOutput:_videoOutput]){
        [_captureSession addOutput:_videoOutput];
    }
    
    //设置视频流格式为BGRA格式
    [_videoOutput setVideoSettings:@{(id)kCVPixelBufferPixelFormatTypeKey : [NSNumber numberWithInt:kCVPixelFormatType_32BGRA]}];
    [_videoOutput setSampleBufferDelegate:self queue:_sampleOutQueue];
    
    /** 设置metadata */
    _metadataOutput = [[AVCaptureMetadataOutput alloc] init];
    if([_captureSession canAddOutput:_metadataOutput]){
        [_captureSession addOutput:_metadataOutput];
    }
    [_metadataOutput setMetadataObjectsDelegate:self queue:dispatch_get_main_queue()];
    
//    /** 设置audio */
//    _audioDevice = [AVCaptureDevice defaultDeviceWithMediaType:AVMediaTypeAudio];
//    _audioInput  = [[AVCaptureDeviceInput alloc] initWithDevice:_audioDevice error:&err];
//    _audioOutput = [[AVCaptureAudioDataOutput alloc] init];
//
//    if([_captureSession canAddOutput:_audioOutput]){
//        [_captureSession addOutput:_audioOutput];
//    }
//    [_audioOutput setSampleBufferDelegate:self queue:_sampleOutQueue];
    
    /** 设置预览 */
    _videoPreviewLayer = [[AVCaptureVideoPreviewLayer alloc] initWithSession:_captureSession];
    [_captureSession beginConfiguration];
    AVCaptureConnection *connection = [_videoOutput connectionWithMediaType:AVMediaTypeVideo];
    connection.videoOrientation = self.videoOrientation;
    [_captureSession commitConfiguration];
    
    if (self.previewView) {
        dispatch_async(dispatch_get_main_queue(), ^{
            self->_videoPreviewLayer.frame = self.previewView.bounds;
            [self.previewView.layer insertSublayer:self->_videoPreviewLayer atIndex:0];
        });
        [self addObserves];
    }
    _videoPreviewLayer.videoGravity = AVLayerVideoGravityResizeAspect;
    _videoPreviewLayer.connection.videoOrientation = self.videoOrientation;
    
    [self.captureSession startRunning];
}

- (void)yc_startCaptureVideo
{
    [_captureSession beginConfiguration];
    if ([_captureSession.inputs containsObject:_videoInput]) {
        _isCaptureVideo = YES;
    }
    else if([_captureSession canAddInput:_videoInput]){
        [_captureSession addInput:_videoInput];
        _videoPreviewLayer.connection.videoOrientation = self.videoOrientation;
        _isCaptureVideo = YES;
        _metadataOutput.metadataObjectTypes = _metadataOutput.availableMetadataObjectTypes;
        
    }
    [_captureSession commitConfiguration];
}

-(void)yc_stopCaptureVideo
{
    [_captureSession beginConfiguration];
    
    if ([_captureSession.inputs containsObject:_videoInput]) {
        [_captureSession removeInput:_videoInput];
    }
    _isCaptureVideo = NO;
    
    [_captureSession commitConfiguration];
}

- (void)yc_setupAudioCapture {
    _isCaptureAudio = NO;
}

- (void)yc_startCaptureAudio
{
//    if (DEBUG) {
//        return;
//    }
    if (!_isCaptureAudio) {
        
        if ([YcoreDeviceUtil isHeadPhone]) {
            [self performCaptureFail:YcoreBaseErrorType_Capture_Audio_HeadPhone systemError:nil];
            return;
        }
        
        _isCaptureAudio = YES;
        [YCOAudioCapturor sharedInstance].delegate = self;
        [[YCOAudioCapturor sharedInstance] start:48000 nChannels:1 nSampleLen:1920];
    }
//    if ([_captureSession.inputs containsObject:_audioInput]) {
//        _isCaptureAudio = YES;
//    }
//    else if([_captureSession canAddInput:_audioInput]){
//        [_captureSession addInput:_audioInput];
//        _isCaptureAudio = YES;
//    }
}

-(void)yc_stopCaptureAudio
{
    if (_isCaptureAudio) {
        _isCaptureAudio = NO;
        [[YCOAudioCapturor sharedInstance] stop];
    }
}

-(void)yc_switchCamera
{
    if (!_isCaptureVideo) {
    }
    // 1. 获取当前摄像头
    AVCaptureDevicePosition position = self.videoInput.device.position;
    YcLogInfo(@"%@ %@, current position == %ld", NSStringFromClass([self class]), NSStringFromSelector(_cmd), position);
    
    //2. 获取当前需要展示的摄像头
    if (position == AVCaptureDevicePositionBack) {
        position = AVCaptureDevicePositionFront;
    }else{
        position = AVCaptureDevicePositionBack;
    }
    
    // 3. 根据当前摄像头创建新的device
    AVCaptureDevice *device = nil;
    AVCaptureDeviceDiscoverySession *devicesIOS10 = [AVCaptureDeviceDiscoverySession  discoverySessionWithDeviceTypes:@[AVCaptureDeviceTypeBuiltInWideAngleCamera] mediaType:AVMediaTypeVideo position:position];
    NSArray *cameras = devicesIOS10.devices;
    for (AVCaptureDevice *camera in cameras) {
        if ([camera position] == position) {
            device = camera;
        }
    }
    
    if (!device) {
        NSString *msg = [NSString stringWithFormat:@"未找到可用的%@摄像头", (position == AVCaptureDevicePositionFront) ? @"前置" : @"后置"];
        NSError *error = [NSError errorWithDomain:@"setupVideoCapture" code:0 userInfo:@{NSLocalizedDescriptionKey : msg}];
        [self performCaptureFail:YcoreBaseErrorType_Null systemError:error];
        YcLogError(@"YCOCaptureManager yc_switchCamera：%@", msg);
        return;
    }
    
    // 4. 根据新的device创建input
    NSError * error = nil;
    AVCaptureDeviceInput *newInput = [AVCaptureDeviceInput deviceInputWithDevice:device error:&error];
    if (error != nil){
        NSLog(@"AVCaptureDeviceInput error is %@", error);
    }
    
    //5. 在session中切换input
    [self.captureSession beginConfiguration];
    [self.captureSession removeInput:self.videoInput];
    if([self.captureSession canAddInput:newInput]){
        [self.captureSession addInput:newInput];
        self.videoInput = newInput;
    }
    AVCaptureConnection *connection = [_videoOutput connectionWithMediaType:AVMediaTypeVideo];
    connection.videoOrientation = self.videoOrientation;
//    connection.automaticallyAdjustsVideoMirroring = NO;
//    connection.videoMirrored = NO;
//    if ([connection isVideoMirroringSupported])
//    {
//        [connection setVideoMirrored:YES];
//    }
    [self.captureSession commitConfiguration];
    
    if (_isFaceLocation)
        [self performDetectFaceWithRects:[NSArray array]];
}

- (AVCaptureVideoOrientation) videoOrientationFromCurrentDeviceOrientation {
    switch ([UIApplication sharedApplication].statusBarOrientation) {
        case UIInterfaceOrientationPortrait: {
            return AVCaptureVideoOrientationPortrait;
        }
        case UIInterfaceOrientationLandscapeLeft: {
            return AVCaptureVideoOrientationLandscapeLeft;
        }
        case UIInterfaceOrientationLandscapeRight: {
            return AVCaptureVideoOrientationLandscapeRight;
        }
        case UIInterfaceOrientationPortraitUpsideDown: {
            return AVCaptureVideoOrientationPortraitUpsideDown;
        }
        case UIInterfaceOrientationUnknown: {
            return AVCaptureVideoOrientationPortrait;
        }
    }
}

-(void)addObserves
{
    _isAddObserve = YES;
    ///监听previewView的bounds改变，调整videoPreviewLayer的大小
    [self.previewView addObserver:self forKeyPath:@"frame" options:NSKeyValueObservingOptionNew context:nil];
}

-(void)removeObserves
{
    if (self.previewView && _isAddObserve) [self.previewView removeObserver:self forKeyPath:@"frame" context:nil];
    _isAddObserve = NO;
}

-(void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary<NSKeyValueChangeKey,id> *)change context:(void *)context
{
    if ([keyPath isEqualToString:@"frame"]) {
        self.videoPreviewLayer.frame = self.previewView.bounds;
    }
}

/** 更新当前视频帧的光线亮度值 */
- (void)calculateBrightnessValueWithBuffer:(CMSampleBufferRef)sampleBuffer {
    if (self.brightnessBlock) {
        YcLogInfo(@"YCOCaptureManager calculateBrightnessValueWithBuffer: brightnessBlock = %@", self.brightnessBlock);
        CFRetain(sampleBuffer);
        CFDictionaryRef metadataDict = CMCopyDictionaryOfAttachments(NULL,sampleBuffer, kCMAttachmentMode_ShouldPropagate);
        NSDictionary *metadata = [[NSMutableDictionary alloc] initWithDictionary:(__bridge NSDictionary*)metadataDict];
        CFRelease(metadataDict);
        NSDictionary *exifMetadata = [[metadata objectForKey:(NSString *)kCGImagePropertyExifDictionary] mutableCopy];
        CGFloat brightnessValue = [[exifMetadata objectForKey:(NSString *)kCGImagePropertyExifBrightnessValue] floatValue];
        CFRelease(sampleBuffer);
        self.brightnessBlock(brightnessValue);
    }
}


#pragma mark — bufferDelegate
-(void)captureOutput:(AVCaptureOutput *)output didOutputSampleBuffer:(CMSampleBufferRef)sampleBuffer fromConnection:(AVCaptureConnection *)connection
{
    ///视频
    if([output isKindOfClass:[AVCaptureVideoDataOutput class]])
    {
        [self performOutputVideoSampleBuffer:sampleBuffer];
        [self calculateBrightnessValueWithBuffer:sampleBuffer];
    }
//    else
//    {
//        [self performOutputAudioSampleBuffer:sampleBuffer];
//    }
}

- (void)onAudioCaptureFail:(NSError *)error {
    [self performCaptureFail:YcoreBaseErrorType_Capture_Audio_Error systemError:error];
}

- (void)onAudioCapturePcm:(NSData *)pcmData sampleRate:(int)sampleRate channels:(int)channels ts:(uint32_t)timestampMs volume:(double)volume
{
    YCOAudioFrame *frame = [[YCOAudioFrame alloc] init];
    frame.data = pcmData;
    frame.sampleRate = sampleRate;
    frame.channels = channels;
    frame.timestamp = timestampMs;
    frame.volume = volume;
    [self performOutputAudioFrame:frame];
}

- (void)captureOutput:(AVCaptureOutput *)output didOutputMetadataObjects:(NSArray<__kindof AVMetadataObject *> *)metadataObjects
       fromConnection:(AVCaptureConnection *)connection {
    if (!_isFaceLocation) {
        return;
    }
    
    @autoreleasepool {
        /// 人脸检测
        NSMutableArray *faceRects = [NSMutableArray array];
        for (AVMetadataObject *metaObj in metadataObjects) {
            if([metaObj isKindOfClass:[AVMetadataFaceObject class]]){
                AVMetadataObject *faceObj = [_videoPreviewLayer transformedMetadataObjectForMetadataObject:metaObj];
                NSString *rectStr = NSStringFromCGRect(faceObj.bounds);
                [faceRects addObject:rectStr];
            }
        }
        
        [self performDetectFaceWithRects:faceRects];
    }
}

#pragma mark — 回调处理
-(void)performAuthorizationUnavaialable
{
    YcoreBaseErrorType type = YcoreBaseErrorType_Authorization_Camera_Unavailable;
    if (![YcoreAuthorizationUtil isAvailableVideo]) {
        type = YcoreBaseErrorType_Authorization_Camera_Unavailable;
    }
    else if (![YcoreAuthorizationUtil isAvailableAudio]) {
        type = YcoreBaseErrorType_Authorization_Microphone_Unavailable;
    }
    YCOBaseError *bError = [[YCOBaseError alloc] initWithErrorType:type];
    
    if (self.completion) self.completion(bError);
    
    if (self.delegate && [self.delegate conformsToProtocol:@protocol(YcoreCaptureManagerDelegate)] && [self.delegate respondsToSelector:@selector(ycoreCaptureAuthorizationError:)]) {
        [self.delegate ycoreCaptureAuthorizationError:bError];
    }
}

-(void)performCaptureFail:(YcoreBaseErrorType)errorType systemError:(NSError *)error
{
    YCOBaseError *bError = [[YCOBaseError alloc] initWithErrorType:errorType systermError:error];
    
    if (self.completion) self.completion(bError);
    
    if (self.delegate && [self.delegate conformsToProtocol:@protocol(YcoreCaptureManagerDelegate)] && [self.delegate respondsToSelector:@selector(ycoreCaptureFail:)]) {
        [self.delegate ycoreCaptureFail:bError];
    }
}

-(void)performOutputVideoSampleBuffer:(CMSampleBufferRef)sampleBuffer
{
    if (self.delegate && [self.delegate conformsToProtocol:@protocol(YcoreCaptureManagerDelegate)] && [self.delegate respondsToSelector:@selector(ycoreCaptureDidOutputVideoSampleBuffer:)]) {
        [self.delegate ycoreCaptureDidOutputVideoSampleBuffer:sampleBuffer];
    }
}

-(void)performOutputAudioFrame:(YCOAudioFrame *)audioFrame
{
    if (self.delegate && [self.delegate conformsToProtocol:@protocol(YcoreCaptureManagerDelegate)] && [self.delegate respondsToSelector:@selector(ycoreCaptureDidOutputAudioframe:)]) {
        [self.delegate ycoreCaptureDidOutputAudioframe:audioFrame];
    }
}

-(void)performDetectFaceWithRects:(NSArray<NSString *> *)faceRects {
    if (self.delegate && [self.delegate conformsToProtocol:@protocol(YcoreCaptureManagerDelegate)] && [self.delegate respondsToSelector:@selector(ycoreCaptureDidDetectFaceWithRects:)]) {
        [self.delegate ycoreCaptureDidDetectFaceWithRects:faceRects];
    }
}

-(void)dealloc
{
    [self removeObserves];
    NSLog(@"dealloc");
}
@end
