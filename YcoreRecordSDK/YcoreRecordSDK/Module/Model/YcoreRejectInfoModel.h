//
//  YcoreRejectInfoModel.h
//  YcoreRecordSDK
//
//  Created by glw on 2021/4/10.
//

#import <Foundation/Foundation.h>
#import "YcoreBaseModel.h"

NS_ASSUME_NONNULL_BEGIN

@class YcoreRejectInfoSuppModel;
@class YcoreRejectInfoAuditDetailsModel;
@class YcoreRejectAuditDetailTipBeanModel;

#pragma mark —---------------------------------------------- 驳回内容
@interface YcoreRejectInfoModel : YcoreBaseModel

@property (nonatomic,copy) NSString *insuranceNo;
@property (nonatomic,copy) NSString *state;
@property (nonatomic,assign) NSInteger remakeNum;
/** 驳回节点 */
@property (nonatomic,strong) NSArray<YcoreRejectInfoSuppModel *> *supp;
/** 具体的驳回原因和整改意见 */
@property (nonatomic,strong) NSArray<YcoreRejectInfoAuditDetailsModel *> *auditDetails;

@end

#pragma mark —---------------------------------------------- 驳回节点
@interface YcoreRejectInfoSuppModel : YcoreBaseModel

/** 驳回小节点序号：groupInfo */
@property (nonatomic,copy) NSString *suppNode;
/** 驳回次数 */
@property (nonatomic,assign) NSInteger suppNum;

@end

#pragma mark —---------------------------------------------- 驳回详情
@interface YcoreRejectInfoAuditDetailsModel : YcoreBaseModel

/** 驳回大节点的mainNode */
@property (nonatomic,copy) NSString *tip;
/** 驳回子节点 */
@property (nonatomic,strong) NSArray<YcoreRejectAuditDetailTipBeanModel *> *tipsBeans;

@end

@interface YcoreRejectAuditDetailTipBeanModel : YcoreBaseModel

/** 驳回小节点的 groupInfo*/
@property (nonatomic,copy) NSString *subTitle;
/** 驳回原因 */
@property (nonatomic,strong) NSArray *select;
/** 与select拼接组成完整的驳回原因 */
@property (nonatomic,copy) NSString *text;
/** 整改意见 */
@property (nonatomic,copy) NSString *suggestSelect;
/** 与suggestSelect拼接组成完整的整改意见 */
@property (nonatomic,copy) NSString *suggestText;

/** 完整的驳回原因 */
- (NSString *)totalAuditCause;

/** 完整的整改意见 */
- (NSString *)totalAmendmentCause;

@end

NS_ASSUME_NONNULL_END
