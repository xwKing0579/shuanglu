//
//  YcoreTransactionListCellModel.h
//  YcoreRecordSDK
//
//  Created by glw on 2020/12/31.
//

///tool
#import "YcoreFileDAO.h"
#import "YcoreFont.h"

///model
#import "YcoreTransactionBean.h"

NS_ASSUME_NONNULL_BEGIN

/** 保单列表中每个保单底部的标签类型 */
typedef NS_ENUM(NSUInteger, YcoreTransactionListTagItemType) {
    YcoreTransactionListTagItemType_Null = 0,
    /** 待人工复核 */
    YcoreTransactionListTagItemType_Review = 1,
    /** 等待抽检 */
    YcoreTransactionListTagItemType_Waiting = 2,
    /** 待质检 */
    YcoreTransactionListTagItemType_Auditing = 3,
    /** 被抓取 */
    YcoreTransactionListTagItemType_Grabbed = 4,
    /** 驳回 */
    YcoreTransactionListTagItemType_Rejected = 5,
    /** 通过 */
    YcoreTransactionListTagItemType_Pass = 6,
    /** 免检 */
    YcoreTransactionListTagItemType_Exemption = 7,
    /** 终止 */
    YcoreTransactionListTagItemType_Termination = 8,
    /** 抽检失败 */
    YcoreTransactionListTagItemType_SamplingFailed = 9,
    /** 驳回待质检 */
    YcoreTransactionListTagItemType_RejectAuditing = 10,
    /** 驳回重录 */
    YcoreTransactionListTagItemType_RejectMakeup = 11,
    /** 驳回补录 */
    YcoreTransactionListTagItemType_RejectReRecord = 12,
    /** 待处理 */
    YcoreTransactionListTagItemType_Dealing = 13,
    /** 待录制 */
    YcoreTransactionListTagItemType_WaittingRecord = 14,
    /** 已录制 */
    YcoreTransactionListTagItemType_Recorded = 15,
    /** 等待上传 */
    YcoreTransactionListTagItemType_WaittingUpload = 16,
    /** 正在上传 */
    YcoreTransactionListTagItemType_Uploading = 17,
    /** 上传失败 */
    YcoreTransactionListTagItemType_UploadFailed = 18,
    /** 提交中 */
    YcoreTransactionListTagItemType_Commiting = 19,
    /** 提交失败 */
    YcoreTransactionListTagItemType_CommitFailed = 20,
    /** 新建 */
    YcoreTransactionListTagItemType_Todo = 21,
    /** 不通过 */
    YcoreTransactionListTagItemType_Fail = 22,
    /** 上传文件合并中 */
    YcoreTransactionListTagItemType_UploadFileMerging,
};

/** 保单列表中每个保单底部的按钮类型 */
typedef NS_ENUM(NSUInteger, YcoreTransactionListBtnItemActionType) {
    /** 回放 */
    YcoreTransactionListBtnItemActionType_Replay,
    /** 上传 */
    YcoreTransactionListBtnItemActionType_Upload,
    /** 重新上传 */
    YcoreTransactionListBtnItemActionType_Reupload,
    /** 重新提交 */
    YcoreTransactionListBtnItemActionType_Recommit,
    /** 编辑 */
    YcoreTransactionListBtnItemActionType_Edit,
    /** 删除 */
    YcoreTransactionListBtnItemActionType_Delete,
    /** 查看驳回原因 */
    YcoreTransactionListBtnItemActionType_SeeTheReasonOfRejection,
    /** 选中 */
    YcoreTransactionListBtnItemActionType_Selected,
};


@class YcoreTransactionListRiskNameCellModel;
@class YcoreTransactionListTagItemCellModel;
@class YcoreTransactionListBtnItemCellModel;

/** YcoreTransactionListCollectionViewCell的数据、布局模型。 */
@interface YcoreTransactionListCellModel : NSObject

#pragma mark — 布局属性
/** cell的宽度 */
@property (nonatomic,assign) CGFloat cellWidth;
/** 整体的内边距(即为tableview的内边距) */
@property (nonatomic,assign) UIEdgeInsets contentInsets;
/** 主险序号字体大小。默认值为[[YcoreFont systemFontOfSize:16] */
@property (nonatomic,strong) UIFont *riskIndexFont;
/** 主险字体大小。默认值为[[YcoreFont boldSystemFontOfSize:16] */
@property (nonatomic,strong) UIFont *riskNameFont;
/** tag和btn cell高度 */
@property (nonatomic,assign) CGFloat tagAndBtnContentHeight;
/** 标签字体大小（底部左侧的标签：驳回、已录制等）。默认值为[[YcoreFont systemFontOfSize:12] */
@property (nonatomic,strong) UIFont *tagFont;
/** 标签的内边距。默认值为(4, 6, 4, 6) */
@property (nonatomic,assign) UIEdgeInsets tagInsets;
/** 按钮字体大小（与标签同行的，右侧按钮：删除、上传。回放等）。默认值为[[YcoreFont systemFontOfSize:14] */
@property (nonatomic,strong) UIFont *btnFont;
/** 按钮左侧边距（可以视为与左侧分割线的距离，以及每个btnCell的最小间距） 。默认值为10*/
@property (nonatomic,assign) CGFloat btnLeftMargin;

/**
 保单详情
 */
/** 视频缩略图的size 。默认值为(54, 54)*/
@property (nonatomic,assign) CGSize posterImageSize;
/** 视频缩略图的内边距。默认值为(12, 0, 14, 13) */
@property (nonatomic,assign) UIEdgeInsets posterImageInsets;
/** 保单详情lab字体大小 */
@property (nonatomic,strong) YcoreFont *labFont;
/** 保单详情lab之间的垂直间距 */
@property (nonatomic,assign) CGFloat labMargin;

/** 中间保单信息的高度 */
@property (nonatomic,assign, readonly) CGFloat transactionDetailInfoHeight;

/** 上传部分的高度 */
@property (nonatomic,assign) CGFloat uplodContentHeight;

/** cell的整体高度 */
@property (nonatomic,assign, readonly) CGFloat cellHeight;

/** 是否隐藏上传部分view。*/
@property (nonatomic,assign, readonly) BOOL hiddenUpload;


#pragma mark — 数据属性
/** 驳回单列表类型 */
@property (nonatomic,assign) YcoreTransactionViewModelType viewModelType;
/** 保单对象 */
@property (nonatomic,strong, readonly) YcoreTransactionBean *transaction;
/** 视频缩略图 */
@property (nonatomic,strong, readonly) UIImage *posterImage;
/** 保单号 */
@property (nonatomic,copy, readonly) NSString *transactionId;
/** 投保人 */
@property (nonatomic,copy, readonly) NSString *insurer;
/** 投保日期 */
@property (nonatomic,copy, readonly) NSString *insureDate;
/** 保单主险名称 */
@property (nonatomic,strong, readonly) NSArray<YcoreTransactionListRiskNameCellModel *> *riskNameModels;
/** 标签 */
@property (nonatomic,strong, readonly) NSArray<YcoreTransactionListTagItemCellModel *> *tagModels;
@property (nonatomic,strong, readonly) NSArray<YcoreTransactionListBtnItemCellModel *> *btnModels;
/** 上传进度 */
@property (nonatomic,assign, readonly) float uplodProgress;



+ (instancetype)cellModelWithTransaction:(YcoreTransactionBean *)transaction viewModelType:(YcoreTransactionViewModelType)viewModelType;

- (YcoreTransactionBean *)transaction;

@end

/** YcoreTransactionMainRiskNameTableViewCell的模型 */
@interface YcoreTransactionListRiskNameCellModel : NSObject

@property (nonatomic,copy) NSString *riskIndex;
@property (nonatomic,copy) NSString *riskName;
@property (nonatomic,strong) UIFont *riskIndexFont;
@property (nonatomic,strong) UIFont *riskNameFont;
@property (nonatomic,assign) BOOL hiddenRiskIndex;
@property (nonatomic,assign) CGFloat maxWidth;
@property (nonatomic,assign, readonly) CGFloat cellHeight;

@end

/** ycoreTransactionTagItemCollectionViewCell的模型 */
@interface YcoreTransactionListTagItemCellModel : NSObject

@property (nonatomic,assign) YcoreTransactionListTagItemType type;
@property (nonatomic,strong) UIFont *font;
@property (nonatomic,assign) UIEdgeInsets insets;

@property (nonatomic,strong, readonly) UIColor *textColor;
@property (nonatomic,strong, readonly) UIColor *backgroundColor;
@property (nonatomic,copy, readonly) NSString *title;
@property (nonatomic,assign, readonly) CGFloat cellWidth;

@end

/** YcoreTransactionButtonItemCollectionViewCell的模型 */
@interface YcoreTransactionListBtnItemCellModel : NSObject

@property (nonatomic,assign) YcoreTransactionListBtnItemActionType type;
@property (nonatomic,strong) UIFont *font;
/** 文字的左边距 */
@property (nonatomic,assign) CGFloat leftMargin;
/** 是否隐藏左侧的分割线。默认为NO(不隐藏) */
@property (nonatomic,assign) BOOL hiddenLine;
/** 是否响应交互 */
@property (nonatomic,assign) BOOL userInteractionEnabled;
@property (nonatomic,copy, readonly) NSString *title;
@property (nonatomic,assign, readonly) CGFloat cellWidth;

@end

NS_ASSUME_NONNULL_END
