//
//  YcoreBaiduIdCardRecognizeService.m
//  TKVcsKit
//
//  Created by 苟欣 on 2018/11/20.
//  Copyright © 2018年 苟欣. All rights reserved.
//

#import "YcoreBaiduIdCardRecognizeService.h"
#import "YcoreRecordSDKDef.h"
#import "YcoreUserManager.h"
#import <AipOcrSdk/AipOcrSdk.h>

@implementation YcoreBaiduIdCardRecognizeService


-(instancetype)initWithDelegate:(id<YcoreBaiduIdCardRecognizeServiceDelegate>)delegate {
    self = [super init];
    if(self != nil){
        NSString *appKey = [YcoreUserManager sharedInstance].appKey;
        NSString *secretKey = [YcoreUserManager sharedInstance].secretKey;
        [[AipOcrService shardService] authWithAK:appKey andSK:secretKey];
        _delegate = delegate;
    }
    return self;
    
}

-(void)recognizeIdCardInImage:(id)image {
    __weak typeof(self) weakSelf = self;
    NSLog(@"@@@@@@@@@== 身份证开始识别");
    [[AipOcrService shardService] detectIdCardFrontFromImage:image withOptions:nil successHandler:^(id result) {
        if(weakSelf.isCanceld == YES){ return ; }
        id wordsResult = result[@"words_result"];
        id cardNumInfo = wordsResult[@"公民身份号码"];
        id cardNameInfo = wordsResult[@"姓名"];
        NSString *num = nil;
        NSString *name = nil;
        NSMutableArray *info = [NSMutableArray array];
        if(Ycore_ValidDictionary(cardNumInfo)){
            num = cardNumInfo[@"words"];
        }
        if (Ycore_ValidDictionary(cardNameInfo)) {
            name = cardNameInfo[@"words"];
        }
        
        dispatch_async(dispatch_get_main_queue(), ^{
            if (Ycore_ValidString(num) && Ycore_ValidString(name)) {
                NSLog(@"@@@@@@@=== 身份证识别成功");
                [weakSelf.delegate baiduIdCardRecognizeSuccessWithCardName:name cardNum:num];
            }
            else {
                [weakSelf.delegate baiduIdCardRecognizeFailedWithErr:[NSError errorWithDomain:@"OCR" code:0 userInfo:@{
                    NSLocalizedDescriptionKey : @"未识别到身份证信息"
                }]];
            }
        });
        
    } failHandler:^(NSError *err) {
        NSLog(@"@@@@@@== 身份证识别失败");
        if(weakSelf.isCanceld == YES){ return ; }
        dispatch_async(dispatch_get_main_queue(), ^{
            [weakSelf.delegate baiduIdCardRecognizeFailedWithErr:err];
        });
    }];
}

-(void)cancel {
    _isCanceld = YES;
}


@end
