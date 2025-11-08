//
//  YcoreRecordSnapShotInfoModel.m
//  YcoreRecordSDK
//
//  Created by glw on 2022/12/23.
//

#import "YcoreRecordSnapShotInfoModel.h"

@implementation YcoreRecordSnapShotInfoModel

- (instancetype)init {
    self = [super init];
    if (self) {
        _fileList = [NSMutableArray array];
    }
    return self;
}

- (void)updateOrInsertFile:(YcoreRecordSnapShotFileModel *)file {
    __block NSInteger index = NSNotFound;
    [self.fileList enumerateObjectsUsingBlock:^(YcoreRecordSnapShotFileModel * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        if ([obj.fileName isEqualToString:file.fileName] && obj.type == file.type) {
            index = idx;
            *stop = YES;
        }
    }];
    
    if (index != NSNotFound)
        [self.fileList replaceObjectAtIndex:index withObject:file];
    else
        [self.fileList addObject:file];
}

@end


@implementation YcoreRecordSnapShotFileModel

 /*黑名单中的属性不会参与字典转模型*/
+(nullable NSArray<NSString *> *)modelPropertyBlacklist
{
    return @[@"type", @"imgBase64Str", @"uploadTryCount", @"isUploaded"];
}

- (void)setType:(YcoreRecordSnapshotFileType)type {
    _type = type;
    switch (type) {
        case YcoreRecordSnapshotFileType_pdf:
            self.fileType = @"pdf";
            break;
        case YcoreRecordSnapshotFileType_photo:
            self.fileType = @"photo";
            break;
            
        default:
            break;
    }
}

@end
