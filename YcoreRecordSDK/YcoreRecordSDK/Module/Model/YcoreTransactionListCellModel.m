//
//  YcoreTransactionListCellModel.m
//  YcoreRecordSDK
//
//  Created by glw on 2020/12/31.
//

#import "YcoreTransactionListCellModel.h"

#import "YcoreFileUtil.h"
#import "YcoreDateUtil.h"
#import "YcoreRecordSDKDef.h"
#import "YcoreFileDAO.h"

@interface YcoreTransactionListCellModel ()

/** 保单对象 */
@property (nonatomic,strong) YcoreTransactionBean *transaction;

/** 视频缩略图 */
@property (nonatomic,strong) UIImage *posterImage;
/** 保单号 */
@property (nonatomic,copy) NSString *transactionId;
/** 投保人 */
@property (nonatomic,copy) NSString *insurer;
/** 投保日期 */
@property (nonatomic,copy) NSString *insureDate;
/** 保单主险名称 */
@property (nonatomic,strong) NSArray<YcoreTransactionListRiskNameCellModel *> *riskNameModels;
/** 标签 */
@property (nonatomic,strong) NSArray<YcoreTransactionListTagItemCellModel *> *tagModels;
@property (nonatomic,strong) NSArray<YcoreTransactionListBtnItemCellModel *> *btnModels;

/** 中间保单信息的高度 */
@property (nonatomic,assign) CGFloat transactionDetailInfoHeight;

@property (nonatomic,assign) CGFloat cellHeight;

@end

@implementation YcoreTransactionListCellModel

- (instancetype)init {
    self = [super init];
    if (self) {
        
        self.cellWidth = Ycore_ScreenWidth;
        
        self.contentInsets = UIEdgeInsetsMake(12, 18, 0, 18);
        
        ///主险名称
        _riskIndexFont = [YcoreFont systemFontOfSize:16];
        _riskNameFont = [YcoreFont boldSystemFontOfSize:16];
        
        ///标签
        _tagFont = [YcoreFont systemFontOfSize:12];
        _tagInsets = UIEdgeInsetsMake(4, 6, 4, 6);
        
        ///按钮
        _btnFont = [YcoreFont systemFontOfSize:14];
        _btnLeftMargin = 10;
        
        _tagAndBtnContentHeight = 50;
        
        /** 保单详情 */
        ///视频缩略图
        CGFloat imageHeight = 75;
        if ([YcoreDeviceUtil isPad]) {
            imageHeight += 20;
        }
        _posterImageSize = CGSizeMake(imageHeight, imageHeight);
        _posterImageInsets = UIEdgeInsetsMake(12, 0, 14, 13);
        // 详情文字
        _labFont = [YcoreFont systemFontOfSize:14];
        _labMargin = 10;
        
        _uplodContentHeight = 25;
        
        [self updateCellHeight];
        
    }
    return self;
}

+ (instancetype)cellModelWithTransaction:(YcoreTransactionBean *)transaction viewModelType:(YcoreTransactionViewModelType)viewModelType {
    YcoreTransactionListCellModel *model = [[YcoreTransactionListCellModel alloc] init];
    model.viewModelType = viewModelType;
    model.transaction = transaction;
    [model updateRiskNameModels];
    [model updateBtnModels];
    [model updateTagModels];
    [model updateCellHeight];
    return model;
}

#pragma mark — Getter
- (UIImage *)posterImage {
    YcoreFileBean *file = [self videoFile];
    if (file.posterPath) {
        return [UIImage imageWithContentsOfFile:file.posterPath];
    }
    return nil;
}

- (NSString *)transactionId {
    return self.transaction.businessKey;
}

- (NSString *)insurer {
    return self.transaction.appntName;
}

- (NSString *)insureDate {
    if (self.transaction.createTime) {
        return [[YcoreDateUtil sharedInstance] stringFromDate:self.transaction.createTime formatter:YcoreDateFormatterTypeValue1];
    }
    return nil;
}

-(float)uplodProgress {
    CGFloat progress = 0;
    int64_t uploadSize = 0;
    int64_t totalSize = 0;
    NSArray *files = [YcoreFileDAO getAllFileWithTransactionId:self.transaction.transactionId];
    for (YcoreFileBean *file in files) {
        uploadSize += file.uploadedSize;
        totalSize += file.fileSize;
    }
    progress = uploadSize * 1.0 / totalSize;
    return progress;
}

- (BOOL)hiddenUpload {
    if (self.viewModelType == YcoreTransactionViewModelTypeHome) {
        switch (self.transaction.uploadState) {
            case YcoreUploadStateInUploading:
//            case YcoreUploadStateWaitingUpload:
//            case YcoreUploadStateFailedUpload:
                return NO;
                break;
                
            default:
                return YES;
                break;
        }
    }
    return YES;
}

#pragma mark — Private
- (YcoreFileBean *)videoFile {
    if (self.transaction) {
        return [YcoreFileDAO getAllFileWithTransactionId:self.transaction.transactionId andFileType:YcoreFileTypeVideo].firstObject;
    }
    return nil;
}

- (void)updateRiskNameModels {
//    NSMutableArray *array = [NSMutableArray array];
//    Ycore_WeakSelf(self)
//    [self.transaction.riskNames enumerateObjectsUsingBlock:^(NSString * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
//        YcoreTransactionListRiskNameCellModel *model = [[YcoreTransactionListRiskNameCellModel alloc] init];
//        model.riskName = obj;
//        model.riskIndex = [NSString stringWithFormat:@"主险%ld：", idx];
//        model.riskNameFont = weakself.riskNameFont;
//        model.riskIndexFont = weakself.riskIndexFont;
//        model.hiddenRiskIndex = weakself.transaction.riskNames.count <= 1;
//        model.maxWidth = weakself.cellWidth - weakself.contentInsets.left - weakself.contentInsets.right;
//        [array addObject:model];
//    }];
//    self.riskNameModels = [array copy];
    
    YcoreTransactionListRiskNameCellModel *model = [[YcoreTransactionListRiskNameCellModel alloc] init];
    model.riskName = self.transaction.getBusinessTypeValue == YcorebusinessType_Bq ? self.transaction.policyNo : self.transaction.transactionName;
    model.riskNameFont = self.riskNameFont;
    model.hiddenRiskIndex = YES;
    model.maxWidth = self.cellWidth - self.contentInsets.left - self.contentInsets.right;
    
    self.riskNameModels = @[model];
}

- (void)updateTagModels {
    NSMutableArray *array = [NSMutableArray array];
    NSMutableArray *tags = [NSMutableArray array];
    
    NSArray *videoFiles = [YcoreFileDAO getAllFileWithTransactionId:self.transaction.transactionId andFileType:YcoreFileTypeVideo];
    YcoreTransactionListTagItemType tagType = [self getTagItemTypeFromTransactionState:self.transaction.transactionState];
    if (tagType != YcoreTransactionListTagItemType_Null) {
        [tags addObject:@(tagType)];
    }
    
    ///首页
    if (self.viewModelType == YcoreTransactionViewModelTypeHome) {
        
        ///有视频表示已录制
        if (videoFiles.count && self.transaction.isNormalFinishedRecord) {
            switch (self.transaction.uploadState) {
                case YcoreUploadStateNotUpload:
                    [tags addObject:@(YcoreTransactionListTagItemType_Recorded)];///已录制
                    break;
                case YcoreUploadStateWaitingUpload:
                    [tags addObject:@(YcoreTransactionListTagItemType_WaittingUpload)];
                    break;
                case YcoreUploadStateInUploading:
                    [tags addObject:@(YcoreTransactionListTagItemType_Uploading)];
                    break;
                case YcoreUploadStateFailedUpload:
                    [tags addObject:@(YcoreTransactionListTagItemType_UploadFailed)];
                    break;
                case YcoreUploadStateInMerging:
                    [tags addObject:@(YcoreTransactionListTagItemType_UploadFileMerging)];
                    break;
                case YcoreUploadStateCommiting:
                    [tags addObject:@(YcoreTransactionListTagItemType_Commiting)];
                    break;
                case YcoreUploadStateFailedCommit:
                    [tags addObject:@(YcoreTransactionListTagItemType_CommitFailed)];
                    break;
                    
                default:
                    break;
            }
        }
        else {
            [tags addObject:@(YcoreTransactionListTagItemType_WaittingRecord)];
        }
    }
    
    Ycore_WeakSelf(self)
    [tags enumerateObjectsUsingBlock:^(id  _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        YcoreTransactionListTagItemCellModel *model = [[YcoreTransactionListTagItemCellModel alloc] init];
        model.type = (YcoreTransactionListTagItemType)[obj integerValue];
        model.font = weakself.tagFont;
        model.insets = weakself.tagInsets;
        [array addObject:model];
    }];
    self.tagModels = [array copy];
}

- (void)updateBtnModels {
    NSMutableArray *array = [NSMutableArray array];
    NSMutableArray *tags = [NSMutableArray array];
    if (self.viewModelType == YcoreTransactionViewModelTypeReject) {
//        [tags addObject:@(YcoreTransactionListBtnItemActionType_SeeTheReasonOfRejection)];
    }
    else {
        
        NSArray *videoFiles = [YcoreFileDAO getAllFileWithTransactionId:self.transaction.transactionId andFileType:YcoreFileTypeVideo];
        
        if (self.transaction.uploadState != YcoreUploadStateUploaded) {
            if (videoFiles.count == 1 && self.transaction.isNormalFinishedRecord) {
                switch (self.transaction.uploadState) {
                    case YcoreUploadStateFailedUpload:
                        [tags addObject:@(YcoreTransactionListBtnItemActionType_Reupload)];
                        break;
                    case YcoreUploadStateFailedCommit:
                        [tags addObject:@(YcoreTransactionListBtnItemActionType_Recommit)];
                        break;
                    case YcoreUploadStateNotUpload:
                        [tags addObject:@(YcoreTransactionListBtnItemActionType_Upload)];
                        break;
                        
                    default:
                        break;
                }
            }
            
            if (self.transaction.getInsuranceTypeValue == YcoreInsuranceType_Manual) {
                [tags addObject:@(YcoreTransactionListBtnItemActionType_Edit)];///编辑按钮
                [tags addObject:@(YcoreTransactionListBtnItemActionType_Delete)];///删除按钮
            }
        }
    }
    
    Ycore_WeakSelf(self)
    [tags enumerateObjectsUsingBlock:^(id  _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        YcoreTransactionListBtnItemCellModel *model = [[YcoreTransactionListBtnItemCellModel alloc] init];
        model.type = (YcoreTransactionListBtnItemActionType)[obj integerValue];
        model.font = weakself.btnFont;
        model.hiddenLine = idx == 0;
        model.leftMargin = weakself.btnLeftMargin;
        model.userInteractionEnabled = YES;
        ///已录制的保单，不可再点击编辑按钮
        if (model.type == YcoreTransactionListBtnItemActionType_Edit) {
            model.userInteractionEnabled = [self videoFile] ? NO : YES;
        }
        [array addObject:model];
    }];
    self.btnModels = [array copy];
}

- (void)updateCellHeight {
    __block CGFloat height = 0;
    
    ///加上顶部和底部间距
    height += self.contentInsets.top + self.contentInsets.bottom;
    
    ///加上所有险种名称的高度
    [self.riskNameModels enumerateObjectsUsingBlock:^(YcoreTransactionListRiskNameCellModel * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        height += obj.cellHeight;
    }];
    
    ///加上中间的缩略图的高度和间距
    NSInteger labNum = 4;// 标签的个数
    YcoreFont *labFont = self.labFont;//标签的字体大小
    CGFloat labMargin = self.labMargin;//标签之间的间距
    CGFloat labHeight = labFont.lineHeight * labNum + labMargin * (labNum - 1);//标签的高度
    _transactionDetailInfoHeight = MAX(self.posterImageSize.height, labHeight) + self.posterImageInsets.top + self.posterImageInsets.bottom;
    height += _transactionDetailInfoHeight;
    
    ///加上标签和按钮的高度
    if (Ycore_ValidArray(self.btnModels) || Ycore_ValidArray(self.tagModels)) {
        height += self.tagAndBtnContentHeight;
    }
    
    if (!self.hiddenUpload) {
        height += self.uplodContentHeight;
    }
    
    self.cellHeight = height;
}

- (YcoreTransactionListTagItemType)getTagItemTypeFromTransactionState:(YcoreTransactionState)state {
    YcoreTransactionListTagItemType type = YcoreTransactionListTagItemType_Null;
    switch (state) {
            /** 待人工复核 */
        case YcoreTransactionStateReview:
            type = YcoreTransactionListTagItemType_Review;
            break;
            /** 等待抽检 */
        case YcoreTransactionStateWaiting:
            type = YcoreTransactionListTagItemType_Waiting;
            break;
            /** 待质检 */
        case YcoreTransactionStateAuditing:
            type = YcoreTransactionListTagItemType_Auditing;
            break;
            /** 被抓取 */
        case YcoreTransactionStateGrabbed:
            type = YcoreTransactionListTagItemType_Grabbed;
            break;
            /** 驳回 */
        case YcoreTransactionStateReject:
            type = YcoreTransactionListTagItemType_Rejected;
            break;
            /** 通过 */
        case YcoreTransactionStatePass:
            type = YcoreTransactionListTagItemType_Pass;
            break;
            /** 免检 */
        case YcoreTransactionStateExemption:
            type = YcoreTransactionListTagItemType_Exemption;
            break;
            /** 终止 */
        case YcoreTransactionStateTermination:
            type = YcoreTransactionListTagItemType_Termination;
            break;
            /** 抽检失败 */
        case YcoreTransactionStateSamplingFailed:
            type = YcoreTransactionListTagItemType_SamplingFailed;
            break;
            /** 驳回待质检 */
        case YcoreTransactionStateRejectAuditing:
            type = YcoreTransactionListTagItemType_RejectAuditing;
            break;
            /** 驳回重录 */
        case YcoreTransactionStateRejectMakeup:
            type = YcoreTransactionListTagItemType_RejectMakeup;
            break;
            /** 驳回补录 */
        case YcoreTransactionStateRejectReRecord:
            type = YcoreTransactionListTagItemType_RejectReRecord;
            break;
            /** 新建 */
        case YcoreTransactionStateTodo:
            type = YcoreTransactionListTagItemType_Todo;
            break;
            /** 不通过 */
        case YcoreTransactionStateFail:
            type = YcoreTransactionListTagItemType_Fail;
            break;
            /** 处理中（上传成功，但是以上传的接口还没返回，本地缓存数据的一个中间状态） */
            
//        case YcoreTransactionStateDealing:
//            type = YcoreTransactionListTagItemType_Dealing;
//            break;
            
        default:
            break;
    }
    return type;
}

@end

@implementation YcoreTransactionListRiskNameCellModel

- (instancetype)init {
    self = [super init];
    if (self) {
        _riskIndexFont = [YcoreFont systemFontOfSize:16];
        _riskNameFont = [YcoreFont boldSystemFontOfSize:16];
    }
    return self;
}

- (CGFloat)cellHeight {
    CGFloat height = 0;
    if (Ycore_ValidString(self.riskName) || (Ycore_ValidString(self.riskIndex) && !self.hiddenRiskIndex)) {
        if (self.hiddenRiskIndex) {
            height = [self.riskName boundingRectWithSize:CGSizeMake(self.maxWidth, MAXFLOAT) options:NSStringDrawingUsesFontLeading | NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName : self.riskNameFont} context:nil].size.height;
        }
        else {
            CGSize riskIndexStrSize = [self.riskIndex boundingRectWithSize:CGSizeMake(self.maxWidth, MAXFLOAT) options:NSStringDrawingUsesFontLeading | NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName : self.riskIndexFont} context:nil].size;
            CGSize riskNameSize = [self.riskName boundingRectWithSize:CGSizeMake(self.maxWidth - riskIndexStrSize.width, MAXFLOAT) options:NSStringDrawingUsesFontLeading | NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName : self.riskNameFont} context:nil].size;
            height = MAX(riskIndexStrSize.height, riskNameSize.height);
        }
    }
    return height;
}

@end

@implementation YcoreTransactionListTagItemCellModel

- (CGFloat)cellWidth {
    CGFloat width = 0;
    if (Ycore_ValidString(self.title)) {
        width = [self.title boundingRectWithSize:CGSizeMake(MAXFLOAT, MAXFLOAT) options:NSStringDrawingUsesFontLeading | NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName : self.font} context:nil].size.width + self.insets.left + self.insets.right;
    }
    return width;
}

- (NSString *)title {
    switch (self.type) {
        case YcoreTransactionListTagItemType_Rejected:
            return @"驳回";
            break;
        case YcoreTransactionListTagItemType_Recorded:
            return @"已录制";
            break;
        case YcoreTransactionListTagItemType_WaittingRecord:
            return @"待录制";
            break;
        case YcoreTransactionListTagItemType_WaittingUpload:
            return @"等待上传";
            break;
        case YcoreTransactionListTagItemType_Uploading:
            return @"正在上传";
            break;
        case YcoreTransactionListTagItemType_UploadFailed:
            return @"上传失败";
            break;
        case YcoreTransactionListTagItemType_Review:
            return @"待人工复核";
            break;
        case YcoreTransactionListTagItemType_Waiting:
            return @"等待抽检";
            break;
        case YcoreTransactionListTagItemType_Auditing:
            return @"待人工质检";
            break;
        case YcoreTransactionListTagItemType_Grabbed:
            return @"人工质检中";
            break;
        case YcoreTransactionListTagItemType_Pass:
            return @"已通过";
            break;
        case YcoreTransactionListTagItemType_Exemption:
            return @"系统质检通过";
            break;
        case YcoreTransactionListTagItemType_Termination:
            return @"终止";
            break;
        case YcoreTransactionListTagItemType_SamplingFailed:
            return @"抽检失败";
            break;
        case YcoreTransactionListTagItemType_RejectAuditing:
            return @"驳回待质检";
            break;
        case YcoreTransactionListTagItemType_RejectMakeup:
            return @"驳回重录";
            break;
        case YcoreTransactionListTagItemType_RejectReRecord:
            return @"驳回补录";
            break;
        case YcoreTransactionListTagItemType_Commiting:
            return @"提交中";
            break;
        case YcoreTransactionListTagItemType_CommitFailed:
            return @"提交失败";
            break;
        case YcoreTransactionListTagItemType_Todo:
            return @"新建";
            break;
        case YcoreTransactionListTagItemType_Fail:
            return @"不通过";
            break;
        case YcoreTransactionListTagItemType_Dealing:
            return @"待处理";
        case YcoreTransactionListTagItemType_UploadFileMerging:
            return @"文件合并中";
            break;
            
        default:
            return nil;
            break;
    }
}

- (UIColor *)textColor {
    switch (self.type) {
        
        ///bule
        case YcoreTransactionListTagItemType_Waiting:
        case YcoreTransactionListTagItemType_Auditing:
        case YcoreTransactionListTagItemType_RejectAuditing:
        case YcoreTransactionListTagItemType_Grabbed:
        case YcoreTransactionListTagItemType_Review:
        case YcoreTransactionListTagItemType_Uploading:
        case YcoreTransactionListTagItemType_Dealing:
        case YcoreTransactionListTagItemType_Commiting:
        case YcoreTransactionListTagItemType_Todo:
        case YcoreTransactionListTagItemType_UploadFileMerging:
            return [UIColor yc_colorWithHexString:@"3C8FE5"];
            break;
           
        ///red
        case YcoreTransactionListTagItemType_Rejected:
        case YcoreTransactionListTagItemType_RejectMakeup:
        case YcoreTransactionListTagItemType_RejectReRecord:
        case YcoreTransactionListTagItemType_SamplingFailed:
        case YcoreTransactionListTagItemType_UploadFailed:
        case YcoreTransactionListTagItemType_CommitFailed:
        case YcoreTransactionListTagItemType_Fail:
            return [UIColor yc_colorWithHexString:@"D31145"];
            break;
         
        ///green
        case YcoreTransactionListTagItemType_Pass:
        case YcoreTransactionListTagItemType_Exemption:
        case YcoreTransactionListTagItemType_Termination:
        case YcoreTransactionListTagItemType_Recorded:
        case YcoreTransactionListTagItemType_WaittingRecord:
        case YcoreTransactionListTagItemType_WaittingUpload:
            return [UIColor yc_colorWithHexString:@"05AE61"];
            break;
            
        default:
            return [UIColor clearColor];
            break;
    }
}

- (UIColor *)backgroundColor {
    switch (self.type) {
        
        ///bule
        case YcoreTransactionListTagItemType_Waiting:
        case YcoreTransactionListTagItemType_Auditing:
        case YcoreTransactionListTagItemType_RejectAuditing:
        case YcoreTransactionListTagItemType_Grabbed:
        case YcoreTransactionListTagItemType_Review:
        case YcoreTransactionListTagItemType_Uploading:
        case YcoreTransactionListTagItemType_Dealing:
        case YcoreTransactionListTagItemType_Commiting:
        case YcoreTransactionListTagItemType_Todo:
        case YcoreTransactionListTagItemType_UploadFileMerging:
            return [UIColor yc_colorWithHexString:@"F3F9FF"];
            break;
           
        ///red
        case YcoreTransactionListTagItemType_Rejected:
        case YcoreTransactionListTagItemType_RejectMakeup:
        case YcoreTransactionListTagItemType_RejectReRecord:
        case YcoreTransactionListTagItemType_SamplingFailed:
        case YcoreTransactionListTagItemType_UploadFailed:
        case YcoreTransactionListTagItemType_CommitFailed:
        case YcoreTransactionListTagItemType_Fail:
            return [UIColor yc_colorWithHexString:@"FFF4F4"];
            break;
         
        ///green
        case YcoreTransactionListTagItemType_Pass:
        case YcoreTransactionListTagItemType_Exemption:
        case YcoreTransactionListTagItemType_Termination:
        case YcoreTransactionListTagItemType_Recorded:
        case YcoreTransactionListTagItemType_WaittingRecord:
        case YcoreTransactionListTagItemType_WaittingUpload:
            return [UIColor yc_colorWithHexString:@"F4FFFA"];
            break;
            
        default:
            return [UIColor clearColor];
            break;
    }
}

@end

@implementation YcoreTransactionListBtnItemCellModel
- (CGFloat)cellWidth {
    CGFloat width = 0;
    if (Ycore_ValidString(self.title)) {
        width = [self.title boundingRectWithSize:CGSizeMake(MAXFLOAT, 20) options:NSStringDrawingUsesFontLeading | NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName : self.font} context:nil].size.width + self.leftMargin;
    }
    return width;
}

- (NSString *)title {
    NSString *str = nil;
    switch (self.type) {
        case YcoreTransactionListBtnItemActionType_Replay:
            str = @"回放";
            break;
        case YcoreTransactionListBtnItemActionType_Upload:
            str = @"上传";
            break;
        case YcoreTransactionListBtnItemActionType_Reupload:
            str = @"重新上传";
            break;
        case YcoreTransactionListBtnItemActionType_Recommit:
            str = @"重新提交";
            break;
        case YcoreTransactionListBtnItemActionType_Edit:
            str = @"编辑";
            break;
        case YcoreTransactionListBtnItemActionType_Delete:
            str = @"删除";
            break;
        case YcoreTransactionListBtnItemActionType_SeeTheReasonOfRejection:
            str = @"查看驳回原因";
            break;
            
        default:
            break;
    }
    return str;
}

@end
