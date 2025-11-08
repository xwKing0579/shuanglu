//
//  YcoreRecordDataManager.h
//  YcoreRecordSDK
//
//  Created by glw on 2022/8/5.
//

#import <Foundation/Foundation.h>

#import "YCOCommonEnum.h"

///db
#import "YcoreTipDAO.h"
#import "YcoreFileDAO.h"
#import "YcoreTransactionDAO.h"

///model
#import "YcoreTipModel.h"
#import "YcoreTipRecordInfoModel.h"

///util
#import "YcoreStringUtil.h"
#import "NSArray+YcoreAdd.h"

NS_ASSUME_NONNULL_BEGIN


/** 保单整个录制过程的数据管理对象，负责续录录制前的话术解析，录制结束后的视频、话术合并。 */
@interface YcoreRecordDataManager : NSObject

/** 保单id */
@property (nonatomic,copy) NSString *transactionId;

/** 全部节点话术json字符串 */
@property (nonatomic,copy, nullable) NSString *tip;

/** 是否为续录 */
@property (nonatomic,assign) BOOL isContinue;

/** 待录制的话术节点json字符串 */
@property (nonatomic,copy, readonly) NSString *waitRecordTip;

/** 录制时起始时长，就是之前已录制的视频时长。 */
@property (nonatomic,assign) NSInteger startDuration;

/** 是否有数据需要合并 */
- (BOOL)shouldMerge;

/** 是否需要续录 */
- (BOOL)shouldContinue;


/**  续录结束后，合并数据 */
- (void)mergeDataWithCompletion:(YcoreRecordCompletion)completion;

@end

NS_ASSUME_NONNULL_END
