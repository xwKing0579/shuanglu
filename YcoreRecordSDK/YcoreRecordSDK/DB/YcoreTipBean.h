//
//  YcoreTipBean.h
//  YcoreVideoCapture
//
//  Created by 苟欣 on 2017/12/22.
//  Copyright © 2017年 苟欣. All rights reserved.
//

#import <Foundation/Foundation.h>

/** 话术的缓存模型 */
@interface YcoreTipBean : NSObject
///与视频关联的id(新版本被transactionId取代)
@property (nonatomic,copy)NSString *fileId;
///与投保单关联的id
@property (nonatomic, copy)NSString *transactionId;
///话术
@property (nonatomic,copy)NSString *tip;
///话术录制时产生的开始时间、结束时间、识别结果等信息
@property (nonatomic,copy) NSString *allTips;

///话术录制时产生的快照截图文件信息
@property (nonatomic,copy) NSString *allFiles;

///这个话术是否播放了语音
@property (nonatomic,assign)BOOL isPlayedVoice;
///这个话术的action是否执行成功
@property (nonatomic,assign)BOOL isActionSuccess;


@end
