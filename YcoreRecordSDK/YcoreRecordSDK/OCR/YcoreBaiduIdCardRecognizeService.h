//
//  YcoreBaiduIdCardRecognizeService.h
//  TKVcsKit
//
//  Created by 苟欣 on 2018/11/20.
//  Copyright © 2018年 苟欣. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
@protocol YcoreBaiduIdCardRecognizeServiceDelegate <NSObject>

-(void)baiduIdCardRecognizeSuccessWithCardName:(NSString * _Nullable)cardName cardNum:(NSString * _Nullable)cardNum;
-(void)baiduIdCardRecognizeFailedWithErr:(NSError *)err;

@end


@interface YcoreBaiduIdCardRecognizeService : NSObject

@property(nonatomic,weak)id<YcoreBaiduIdCardRecognizeServiceDelegate> delegate;
@property(nonatomic,assign)BOOL isCanceld;
-(instancetype)initWithDelegate:(id<YcoreBaiduIdCardRecognizeServiceDelegate>)delegate;

-(void)recognizeIdCardInImage:(UIImage *)image;
-(void)cancel;

@end
