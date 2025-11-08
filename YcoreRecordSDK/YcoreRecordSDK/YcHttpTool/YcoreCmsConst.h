//
//  YcoreCmsConst.h
//  YcHttpTool
//
//  Created by 苟欣 on 2018/1/3.
//  Copyright © 2018年 苟欣. All rights reserved.
//

#import <Foundation/Foundation.h>


static const NSNotificationName YcoreCmsGetNewCmsTokenNotification = @"YcoreCmsGetNewCmsTokenNotification";
/** 一些常量或宏定义 */
#define RequestMaxRetyTime 3
#define BlockStateUploaded 1
#define BlockStateNotUpload 0
#define FirstNotUploadIndexNotFound -1
/** header相关的key */
#define CmsHeader_TokenKey @"x-vcs-cms-token"
#define CmsHeader_BlockCountKey @"X-Vcs-Blocks"
#define CmsHeader_ContentMD5Key @"Content-MD5"
#define CmsHeader_FileUploadTime @"x-cms-object-meta-upload-user-time"
#define CmsHeader_CommitUrl @"x-cms-callback"//业务单提交地址
/** response相关的key */
#define CmsContent_BlockCompleteKey @"X-Vcs-Blocks-Complete"
#define CmsContent_BlockStateKey @"BlockState"
#define CmsContent_BlockMD5Key @"X-Vcs-Block-MD5"


