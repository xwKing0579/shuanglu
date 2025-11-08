//
//  YcoreFileBean+WCTTableCoding.h
//  YcoreVideoCapture
//
//  Created by 苟欣 on 2017/12/26.
//  Copyright © 2017年 苟欣. All rights reserved.
//
#import "YcoreFileBean+WCTTableCoding.h"
#import <WCDB/WCDB.h>

@interface YcoreFileBean (WCTTableCoding) <WCTTableCoding>

WCDB_PROPERTY(fileId)
WCDB_PROPERTY(transactionId)
WCDB_PROPERTY(title)
WCDB_PROPERTY(filePath)
WCDB_PROPERTY(fileSize)
WCDB_PROPERTY(fileMd5)
WCDB_PROPERTY(posterPath)
WCDB_PROPERTY(fileType)
WCDB_PROPERTY(videoDuration)
WCDB_PROPERTY(videoStartTime)
WCDB_PROPERTY(uploadedSize)
WCDB_PROPERTY(fileUploadState)
WCDB_PROPERTY(roomId)
WCDB_PROPERTY(source)
WCDB_PROPERTY(fileUrl)
WCDB_PROPERTY(fileDownloadState)


@end
