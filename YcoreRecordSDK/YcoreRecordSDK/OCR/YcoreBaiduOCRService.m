//
//  YcoreBaiduOCRService.m
//  TKVcsKit
//
//  Created by 苟欣 on 2018/8/26.
//  Copyright © 2018年 苟欣. All rights reserved.
//

#import "YcoreBaiduOCRService.h"
#import "YcoreUserManager.h"
#import <AipOcrSdk/AipOcrSdk.h>

@implementation YcoreBaiduOCRService

-(instancetype)initWithDelegate:(id<YcoreBaiduOCRServiceDelegate>)delegate {
    self = [super init];
    if(self != nil){
        NSString *appKey = [YcoreUserManager sharedInstance].appKey;
        NSString *secretKey = [YcoreUserManager sharedInstance].secretKey;
        [[AipOcrService shardService] authWithAK:appKey andSK:secretKey];
        _delegate = delegate;
    }
    return self;
    
}

-(void)detectTextFromImage:(UIImage *)image {
    NSDictionary *options = @{@"language_type": @"CHN_ENG", @"detect_direction": @"true"};
    __weak typeof(self) weakSelf = self;
    [[AipOcrService shardService] detectTextBasicFromImage:image
                                               withOptions:options
                                            successHandler:^(id result) {
                                                if(weakSelf.isCanceld == YES){ return ; }
//                                                NSLog(@"%@",result);
                                                id wordsResult = result[@"words_result"];
                                                if(wordsResult != nil && [wordsResult isKindOfClass:[NSArray class]]){
                                                    NSMutableArray *wordsArray = [[NSMutableArray alloc] init];
                                                    for (NSDictionary *dic in wordsResult) {
                                                        id words = dic[@"words"];
                                                        if(words != nil && [words isKindOfClass:[NSString class]]){
                                                            [wordsArray addObject:words];
                                                        }else{
                                                            [wordsArray addObject:@""];
                                                        }
                                                    }
                                                    dispatch_async(dispatch_get_main_queue(), ^{
                                                        [weakSelf.delegate baiduOCRRecognizeSuccessWithWords:wordsArray];
                                                    });
                                                }else{
                                                    dispatch_async(dispatch_get_main_queue(), ^{
                                                        [weakSelf.delegate baiduOCRRecognizeSuccessWithWords:@[@""]];
                                                    });
                                                }
                                            } failHandler:^(NSError *err) {
                                                if(weakSelf.isCanceld == YES){ return ; }
                                                dispatch_async(dispatch_get_main_queue(), ^{
                                                    [weakSelf.delegate baiduOCRRecognizeFailedWithErr:err];
                                                });
                                            }];
}

-(void)cancel {
    _isCanceld = YES;
}


@end
