//
//  YcoreTipRecordInfoModel.h
//  YcoreRecordSDK
//
//  Created by glw on 2021/3/4.
//

#import "YcoreTipModel.h"

NS_ASSUME_NONNULL_BEGIN

/** 话术节点在录制过程中的信息（包括：节点开始、结束时间，识别、扣分结果） */
@interface YcoreTipRecordInfoModel : YcoreBaseModel


@property (nonatomic,copy) NSString *mainTitle;
/** 节点名称。如：节点一 */
@property (nonatomic,copy) NSString *mainNode;
@property (nonatomic,copy) NSString *mainName;
@property (nonatomic,copy) NSString *groupInfo;
@property (nonatomic,copy) NSString *subTitle;
/** 开始录制时间（默认值为-1） */
@property (nonatomic,assign) NSInteger startTime;
/** 结束录制时间（默认值为-1） */
@property (nonatomic,assign) NSInteger endTime;
@property (nonatomic,copy) NSString *templateType;
@property (nonatomic,copy) NSString *templateDesc;
/** 话术识别结果 */
@property (nonatomic,assign) BOOL templateResult;
/** 话术识别扣分值 */
@property (nonatomic, copy) NSString *intelBuckleScore;
/** 人脸同框检测扣分值 */
@property (nonatomic,copy) NSString *faceBuckleScore;
/** 人脸同框检测结果 */
@property (nonatomic,assign) BOOL faceResult;

@property (nonatomic,strong) NSArray<YcoreTipRecordPreCheckItemModel *> *preCheckItemList;

- (void)updateWithTipModel:(YcoreTipModel *)tipModel subTipModel:(YcoreSubTipModel *)subTipModel;

@end

NS_ASSUME_NONNULL_END
