//
//  YcoreBaseRTCManager.m
//  YcoreCapture
//
//  Created by glw on 2020/8/19.
//  Copyright © 2020 yuancore. All rights reserved.
//

#import "YCOBaseRTCManager.h"
#import "YCOTencentRTCManager.h"
#import "YCOHttpManager.h"
#import "YCOLocationManager.h"

@interface YCOBaseRTCManager ()

@property (nonatomic,copy) NSString *userId;

@property (nonatomic,copy) NSString *roomId;

@property (nonatomic,assign) BOOL autoRequestRemoteLocation;///是否在获取远端位置失败后，自动继续请求



@end

@implementation YCOBaseRTCManager

- (void)configRTC {
    
}

-(void)enterRoom
{
    self.audioMixManager.delegate = self;
}

-(void)exitRoom
{
    self.audioMixManager.delegate = nil;
    self.audioMixManager = nil;
    self.pushable = NO;
    
    [[YCOHttpManager sharedInstance] leaveRoomWithRoomId:self.roomId success:^(NSDictionary * _Nonnull responseObject) {
    } failure:^(NSError * _Nonnull error) {
    }];
}

-(void)remoteUserEnterRoomHandler:(NSString *)userId
{
    
    [[NSNotificationCenter defaultCenter] postNotificationName:@"YcoreRemoteUserEnterRoom" object:nil userInfo:@{@"userId":userId}];
    
    dispatch_async(dispatch_get_main_queue(), ^{
        [self performOnRemoteUserEnterRoom:userId];
    });
    
//    __weak typeof(self) weakself = self;
//    [self getLocationWithUserId:userId completion:^(YCOBaseError * _Nullable error) {
//        if (error) {
//            [weakself performRTCOnErrorWithErrorType:error.errorType systemError:error];
//        }
//        else{
//            [[NSNotificationCenter defaultCenter] postNotificationName:@"YcoreGetRemoteUserLocationInfo" object:nil];
//        }
//    }];
}

-(void)remoteUserLeaveRoomHandler:(NSString *)userId
{
    [[NSNotificationCenter defaultCenter] postNotificationName:@"YcoreRemoteUserLeaveRoom" object:nil];
    
    [self clearLocationInfo];
    
    dispatch_async(dispatch_get_main_queue(), ^{
        [self performOnRemoteUserLeaveRoom:userId];
    });
}

-(void)getLocationWithUserId:(NSString *)userId completion:(YcoreRecordCompletion)completion
{
    __weak typeof(self) weakself = self;
    self.autoRequestRemoteLocation = YES;
    [[YCOHttpManager sharedInstance] getRTCLocationWithUserId:self.userId roomId:self.roomId success:^(NSDictionary * _Nonnull responseObject) {
        NSLog(@"location ==  %@", responseObject);
        [weakself dealLocationInfo:responseObject[@"content"] userId:userId completion:completion];
        
    } failure:^(NSError * _Nonnull error) {
        if (weakself.autoRequestRemoteLocation) [weakself getLocationWithUserId:userId completion:completion];
    }];
}

#pragma mark — YcoreAudioMixManagerDelegate
-(void)mixDidFinishedWithManager:(YCOAudioMixManager *)mixManager framme:(YCOAudioFrame *)frame
{
    [self performOnMixAudioFrame:frame];
}



#pragma mark — YcoreRTCManagerDelegate代理方法检测与回调
-(void)performRTCOnErrorWithErrorType:(YcoreBaseErrorType)errorType systemError:(NSError *)error
{
    YCOBaseError *bError = [[YCOBaseError alloc] initWithErrorType:errorType systermError:error];
    if (self.delegate && [self.delegate conformsToProtocol:@protocol(YcoreRTCManagerDelegate)] && [self.delegate respondsToSelector:@selector(ycoreRTCManagerOnError:)]) {
        [self.delegate ycoreRTCManagerOnError:bError];
    }
}

- (void)performOnRemoteUserEnterRoom:(NSString *)userId {
    if (self.delegate && [self.delegate conformsToProtocol:@protocol(YcoreRTCManagerDelegate)] && [self.delegate respondsToSelector:@selector(onRemoteUserEnterRoom:)]) {
        [self.delegate onRemoteUserEnterRoom:userId];
    }
}

- (void)performOnRemoteUserLeaveRoom:(NSString *)userId {
    if (self.delegate && [self.delegate conformsToProtocol:@protocol(YcoreRTCManagerDelegate)] && [self.delegate respondsToSelector:@selector(onRemoteUserLeaveRoom:)]) {
        [self.delegate onRemoteUserLeaveRoom:userId];
    }
}

-(void)performOnLocation:(CLLocation *)location address:(NSString *)address userId:(NSString *)userId
{
    if (self.delegate && [self.delegate conformsToProtocol:@protocol(YcoreRTCManagerDelegate)] && [self.delegate respondsToSelector:@selector(onLocation:address:userId:)]) {
        [self.delegate onLocation:location address:address userId:userId];
    }
}

- (void)performOnUserVideoAvailable:(NSString *)userId available:(BOOL)available view:(nonnull UIView *)view {
    if (self.delegate && [self.delegate conformsToProtocol:@protocol(YcoreRTCManagerDelegate)] && [self.delegate respondsToSelector:@selector(onUserVideoAvailable:available:view:)]) {
        [self.delegate onUserVideoAvailable:userId available:available view:view];
    }
}

-(void)performOnRenderVideoFrame:(YCOVideoFrame *)frame userId:(NSString *)userId
{
    if (self.delegate && [self.delegate conformsToProtocol:@protocol(YcoreRTCManagerDelegate)] && [self.delegate respondsToSelector:@selector(onRenderVideoFrame:userId:)]) {
        [self.delegate onRenderVideoFrame:frame userId:userId];
    }
}

-(void)performonPlayAudioFrame:(YCOAudioFrame *)frame userId:(NSString *)userId
{
    if (self.delegate && [self.delegate conformsToProtocol:@protocol(YcoreRTCManagerDelegate)] && [self.delegate respondsToSelector:@selector(onPlayAudioFrame:userId:)]) {
        [self.delegate onPlayAudioFrame:frame userId:userId];
    }
}

-(void)performOnCapturedAudioFrame:(YCOAudioFrame *)frame
{
    if (self.delegate && [self.delegate conformsToProtocol:@protocol(YcoreRTCManagerDelegate)] && [self.delegate respondsToSelector:@selector(onCapturedAudioFrame:)]) {
        [self.delegate onCapturedAudioFrame:frame];
    }
}

-(void)performOnMixAudioFrame:(YCOAudioFrame *)frame
{
    if (self.delegate && [self.delegate conformsToProtocol:@protocol(YcoreRTCManagerDelegate)] && [self.delegate respondsToSelector:@selector(onMixAudioFrame:)]) {
        [self.delegate onMixAudioFrame:frame];
    }
}

- (void)performOnNetworkQuality:(TRTCQualityInfo *)localQuality remoteQuality:(NSArray<TRTCQualityInfo *> *)remoteQuality {
    if (self.delegate && [self.delegate conformsToProtocol:@protocol(YcoreRTCManagerDelegate)] && [self.delegate respondsToSelector:@selector(onNetworkQuality:remoteQuality:)]) {
        [self.delegate onNetworkQuality:localQuality remoteQuality:remoteQuality];
    }
}


/** 创建房间号 */
+(NSString *)createRoomId
{
    //房间号 = 项目编号（2位） + 时间戳后7位（m毫秒）+随机数（0-9）
    
    //项目编号
    NSString *progrectNumber = @"20";
    
    //中间7位
    NSTimeInterval timeStamp = [[NSDate date] timeIntervalSince1970];
    NSString *string = [NSString stringWithFormat:@"%.0f", timeStamp];
    string = [string substringFromIndex:string.length - 7];
    
    //随机数
    NSInteger rand = arc4random() % 10;
    
    NSMutableString *roomId = [NSMutableString string];
    [roomId appendString:progrectNumber];
    [roomId appendString:string];
    [roomId appendString:[NSString stringWithFormat:@"%ld", rand]];
    return [roomId copy];
}

-(void)clearLocationInfo
{
    self.autoRequestRemoteLocation = NO;;
}

/** 处理签名信息 */
-(void)dealSignInfo:(NSDictionary *)info
{
    
}

#pragma mark — 自定义音视频推流
- (void)pushVideoBuffer:(CMSampleBufferRef)sampleBuffer
{
    
}

- (void)pushAudioBuffer:(CMSampleBufferRef)sampleBuffer
{
    
}

- (void)pushAudioPcmData:(NSData *)pcmData sampleRate:(int64_t)sampleRate channels:(int)channels timestamp:(int32_t)timestamp
{
    
}

#pragma mark — 音效
-(NSInteger)playAudioEffectWithSoundId:(NSInteger)soundId filePath:(NSString *)filePath progress:(nonnull void (^)(CGFloat))progress completion:(nonnull YcoreRecordCompletion)completion
{
    if ([[NSFileManager defaultManager] fileExistsAtPath:filePath]) {
        
        return 0;
    }
    
    YCOBaseError *bError = [[YCOBaseError alloc] initWithErrorType:YcoreBaseErrorType_RTC_AudioEffect_FileNotExists];
    if (completion) completion(bError);
    
    return 1;
}

-(void)stopAudioEffectWithSoundId:(NSInteger)soundId
{
    
}

-(void)pauseAudioEffectWithSoundId:(NSInteger)soundId
{
    
}

-(void)resumeAudioEffectWithSoundId:(NSInteger)soundId
{
    
}

-(NSInteger)getAudioEffectPublishVolumeWithSoundId:(NSInteger)soundId
{
    return 0;
}

-(void)setAudioEffectPublishVolumeWithSoundId:(NSInteger)soundId volume:(NSInteger)volume
{
    
}

-(NSInteger)getAudioEffectPlayoutVolumeWithSoundId:(NSInteger)soundId
{
    return 0;
}

-(void)setAudioEffectPlayoutVolumeWithSoundId:(NSInteger)soundId volume:(NSInteger)volume
{
    
}


#pragma mark — Private
-(void)dealLocationInfo:(NSDictionary *)locationInfo userId:(NSString *)userId completion:(YcoreRecordCompletion)completion
{
    NSString *message = nil;
    if ([locationInfo isKindOfClass:[NSDictionary class]] && locationInfo[@"latitude"] && locationInfo[@"longitude"]) {
        
        CGFloat latitude = [locationInfo[@"latitude"] floatValue];
        CGFloat longitude = [locationInfo[@"longitude"] floatValue];
        
        ///反地理编码
        CLLocation *location = [[CLLocation alloc] initWithLatitude:latitude longitude:longitude];
        [[YCOLocationManager sharedInstance] reverseGeocodeLocation:location completion:^(BOOL isAuthorized, CLLocation * _Nullable location, NSString * _Nullable address, NSError * _Nullable error) {
            YCOBaseError *bError = nil;
            if (error){
                bError = [[YCOBaseError alloc] initWithErrorType:YcoreBaseErrorType_RTC_GetLocationInfo_Failed systermError:error];
            }
            else
            {
                [self performOnLocation:location address:address userId:userId];
            }
            
            if (completion) completion(bError);
        }];
    }
    else
    {
        message = @"返回参数错误";
    }
    
    if (message && completion){
        YCOBaseError *bError = [[YCOBaseError alloc] initWithErrorType:YcoreBaseErrorType_RTC_GetLocationInfo_Failed localizedDesc:message];
        completion(bError);
    }
}

- (UIInterfaceOrientation) geCurrentDeviceOrientation {
    return [UIApplication sharedApplication].statusBarOrientation;
}

@end
