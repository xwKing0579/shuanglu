//
//  YcoreTipBean.m
//  YcoreVideoCapture
//
//  Created by 苟欣 on 2017/12/22.
//  Copyright © 2017年 苟欣. All rights reserved.
//

#import "YcoreTipBean.h"
#import <WCDB/WCDB.h>
@implementation YcoreTipBean


WCDB_IMPLEMENTATION(YcoreTipBean)
WCDB_SYNTHESIZE(YcoreTipBean, fileId)
WCDB_SYNTHESIZE(YcoreTipBean, transactionId)
WCDB_SYNTHESIZE(YcoreTipBean, tip)
WCDB_SYNTHESIZE(YcoreTipBean, allTips)
WCDB_SYNTHESIZE(YcoreTipBean, allFiles)
WCDB_SYNTHESIZE(YcoreTipBean, isPlayedVoice)
WCDB_SYNTHESIZE(YcoreTipBean, isActionSuccess)

@end
