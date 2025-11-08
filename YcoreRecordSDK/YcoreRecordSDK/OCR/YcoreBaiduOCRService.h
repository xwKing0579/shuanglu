//
//  YcoreBaiduOCRService.h
//  TKVcsKit
//
//  Created by 苟欣 on 2018/8/26.
//  Copyright © 2018年 苟欣. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
@protocol YcoreBaiduOCRServiceDelegate <NSObject>

-(void)baiduOCRRecognizeSuccessWithWords:(NSArray *)words;
-(void)baiduOCRRecognizeFailedWithErr:(NSError *)err;


@end


/** 百度ocr */
@interface YcoreBaiduOCRService : NSObject

@property(nonatomic,weak)id<YcoreBaiduOCRServiceDelegate> delegate;
@property(nonatomic,assign)BOOL isCanceld;
-(instancetype)initWithDelegate:(id<YcoreBaiduOCRServiceDelegate>)delegate;

-(void)detectTextFromImage:(UIImage *)image;
-(void)cancel;
@end
