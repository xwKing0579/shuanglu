//
//  YcoreRecordSnapShotInfoModel.h
//  YcoreRecordSDK
//
//  Created by glw on 2022/12/23.
//

#import "YcoreBaseModel.h"

/** 快照文件类型 */
typedef NS_ENUM(NSUInteger, YcoreRecordSnapshotFileType) {
    /** pdf */
    YcoreRecordSnapshotFileType_pdf = 0,
    /** 图片 */
    YcoreRecordSnapshotFileType_photo
};

NS_ASSUME_NONNULL_BEGIN

@class YcoreRecordSnapShotFileModel;

/** 录制过程中的快照截图信息模型 */
@interface YcoreRecordSnapShotInfoModel : YcoreBaseModel

/** 截图时间 */
@property (nonatomic,assign) NSInteger pushTime;

@property (nonatomic,strong) NSMutableArray<YcoreRecordSnapShotFileModel *> *fileList;

/** 插入或更新快照文件 */
- (void)updateOrInsertFile:(YcoreRecordSnapShotFileModel *)file;

@end

@interface YcoreRecordSnapShotFileModel : YcoreBaseModel

/** 文件名称 */
@property (nonatomic,copy) NSString *fileName;

/** 文件类型 */
@property (nonatomic,copy) NSString *fileType;

/** 文件上传到cms对应的objId */
@property (nonatomic,copy) NSString *fileId;

@property (nonatomic,assign) YcoreRecordSnapshotFileType type;

/** 快照图片的base64字符串 */
@property (nonatomic,copy, nullable) NSString *imgBase64Str;

/** 是否已上传 */
@property (nonatomic,assign) BOOL isUploaded;

/** 上传次数 */
@property (nonatomic,assign) NSInteger uploadTryCount;
@end

NS_ASSUME_NONNULL_END
