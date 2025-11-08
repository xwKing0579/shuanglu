//
//  YcoreTipBean+WCTTableCoding.h
//  YcoreVideoCapture
//
//  Created by 苟欣 on 2017/12/27.
//  Copyright © 2017年 苟欣. All rights reserved.
//

#import "YcoreTipBean.h"

@interface YcoreTipBean (WCTTableCoding) <WCTTableCoding>

WCDB_PROPERTY(fileId)
WCDB_PROPERTY(transactionId)
WCDB_PROPERTY(tip)
WCDB_PROPERTY(allTips)
WCDB_PROPERTY(allFiles)
WCDB_PROPERTY(isPlayedVoice)
WCDB_PROPERTY(isActionSuccess)

@end
