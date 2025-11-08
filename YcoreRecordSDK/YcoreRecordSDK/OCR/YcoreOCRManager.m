//
//  YcoreOCRManager.m
//  YcoreHzKit
//
//  Created by glw on 2021/3/30.
//  Copyright © 2021 Denny. All rights reserved.
//

#import "YcoreOCRManager.h"

#import "YcoreRecordSDKDef.h"
#import "NSObject+YcAdd.h"

#import "HMScanner.h"
#import "YcoreBaiduOCRService.h"
#import "YcoreBaiduIdCardRecognizeService.h"

@interface YcoreOCRManager ()<YcoreBaiduOCRServiceDelegate, YcoreBaiduIdCardRecognizeServiceDelegate>

@property (nonatomic,strong) YcoreBaiduOCRService *ocrService;
@property (nonatomic,strong) YcoreBaiduIdCardRecognizeService *idCardService;
@property (nonatomic,assign) BOOL isRecongnizing;

@end

@implementation YcoreOCRManager

- (instancetype)init {
    self = [super init];
    if (self) {
        _ocrService = [[YcoreBaiduOCRService alloc] initWithDelegate:self];
        _idCardService = [[YcoreBaiduIdCardRecognizeService alloc] initWithDelegate:self];
    }
    return self;
}

- (void)recognizeWithImage:(UIImage *)image {
    
    if (![image isKindOfClass:[UIImage class]]) {
        return;
    }
    
    self.isRecongnizing = YES;
    switch (self.type) {
        case YcoreOCRType_Text:
            [self detectTextWithImage:image];
            break;
        case YcoreOCRType_IdCard:
            [self detectIdCardWithImage:image];
            break;
        case YcoreOCRType_QRCode:
            [self detectQrcodeWithImage:image];
            break;
            
        default:
            self.isRecongnizing = NO;
            break;
    }
}

- (void)cancel {
    self.isRecongnizing = NO;
    switch (self.type) {
        case YcoreOCRType_Text:
            [self.ocrService cancel];
            break;
        case YcoreOCRType_IdCard:
            [self.idCardService cancel];
            break;
            
        default:
            break;
    }
    
    self.type = YcoreOCRType_Null;
}

- (BOOL)isRecognize {
    return self.isRecongnizing;
}

#pragma mark — Private
- (void)detectTextWithImage:(UIImage *)image {
    if (![image isKindOfClass:[UIImage class]]) {
        dispatch_async(dispatch_get_main_queue(), ^{
            if (self.textRecognizeBlock) self.textRecognizeBlock(NO, nil, [[self class] errorWithLocalizedDescription:@"图片为空，无法识别"]);
        });
        return;
    }
    self.ocrService.isCanceld = NO;
    [self.ocrService detectTextFromImage:image];
}

- (void)detectIdCardWithImage:(UIImage *)image {
    if (![image isKindOfClass:[UIImage class]]) {
        dispatch_async(dispatch_get_main_queue(), ^{
            if (self.idCardRecognizeBlock) self.idCardRecognizeBlock(NO, nil, nil, [[self class] errorWithLocalizedDescription:@"图片为空，无法识别"]);
        });
        return;
    }
    self.idCardService.isCanceld = NO;
    [self.idCardService recognizeIdCardInImage:image];
}

- (void)detectQrcodeWithImage:(UIImage *)image {
    if (![image isKindOfClass:[UIImage class]]) {
        dispatch_async(dispatch_get_main_queue(), ^{
            if (self.qrcodeBlock) self.qrcodeBlock(NO, nil, [[self class] errorWithLocalizedDescription:@"图片为空，无法识别"]);
        });
        return;
    }
    [HMScanner scaneImage:image completion:^(NSArray *values) {
        self.isRecongnizing = NO;
        if (self.qrcodeBlock) self.qrcodeBlock(Ycore_ValidArray(values), values, nil);
    }];
}

#pragma mark — YcoreBaiduOCRServiceDelegate
-(void)baiduOCRRecognizeSuccessWithWords:(NSArray *)words {
//    self.isRecongnizing = NO;
    if (self.textRecognizeBlock) self.textRecognizeBlock(YES, words, nil);
}
-(void)baiduOCRRecognizeFailedWithErr:(NSError *)err {
//    self.isRecongnizing = NO;
    if (self.textRecognizeBlock) self.textRecognizeBlock(NO, nil, err);
}


#pragma mark — YcoreBaiduIdCardRecognizeServiceDelegate
-(void)baiduIdCardRecognizeSuccessWithCardName:(NSString *)cardName cardNum:(NSString *)cardNum {
//    self.isRecongnizing = NO;
    if (self.idCardRecognizeBlock) self.idCardRecognizeBlock(YES, cardName, cardNum, nil);
}
-(void)baiduIdCardRecognizeFailedWithErr:(NSError *)err {
//    self.isRecongnizing = NO;
    if (self.idCardRecognizeBlock) self.idCardRecognizeBlock(NO, nil, nil, err);
}

@end
