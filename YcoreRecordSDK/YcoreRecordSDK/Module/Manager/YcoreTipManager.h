//
//  YcoreTipManager.h
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/13.
//

#import <Foundation/Foundation.h>

///model
#import "YcoreTipModel.h"

///error
#import "YCOBaseError.h"

NS_ASSUME_NONNULL_BEGIN

typedef void(^YcooreTipManagerTipBlock)(NSInteger tipIndex, NSInteger subTipIndex);

@interface YcoreTipManager : NSObject

@property (nonatomic,strong) NSArray<YcoreTipModel *> *tipList;

/** 当前话术 */
@property (nonatomic,strong, readonly) YcoreTipModel *tipModel;
/** 当前话术子环节 */
@property (nonatomic,strong, readonly) YcoreSubTipModel *subTipModel;
/** 当前话术的索引 */
@property (nonatomic,assign, readonly) NSInteger currentTipIndex;
/** 当前话术子环节的索引 */
@property (nonatomic,assign, readonly) NSInteger currentSubTipIndex;

+ (instancetype _Nullable)new NS_UNAVAILABLE;
- (instancetype _Nullable)init NS_UNAVAILABLE;

/**
 初始化方法
 @param tipList 话术集合
 @param tipIndex    初始时大节点的索引
 @param subTipIndex    初始时小节点的索引
 */
- (instancetype)initWithTipList:(NSArray<YcoreTipModel *> *)tipList tipIndex:(NSInteger)tipIndex subTipIndex:(NSInteger)subTipIndex;

/** 是否识别本地采集 */
- (BOOL)isRecognizeLocal;

/** 获取当前子话术动作执行人的角色。分别为：投保人、被保人、业务员 */
- (NSString *)getCurrentExcuteRole;

/** 获取当前子话术动作执行人的姓名。 */
- (NSString *)getCurrentExcuteName;

/** 当前话术子环节是否为所有话术中，第一个话术的第一个子环节 */
- (BOOL)isFirstSubTipOfAll;

/** 当前话术子环节是否为所有话术中，第最后一个话术的最后一个子环节 */
- (BOOL)isLastSubTipOfAll;
/** 当前话术子环节是否为当前话术中，最后一个子环节 */
- (BOOL)isLastSubTipOfTip;

/**
 当前子话术话术文本展示cell是否满足勾选条件（例如：需要展示pdf文件的，必须浏览完pdf才可勾选）
 @param isAutoChoose    当前判断条件（勾选动作）来源。YES：代码内部自动勾选；NO：手动勾选。
 */
- (BOOL)isSpeechContentChoosableWithIsAutoChoose:(BOOL)isAutoChoose;
/**
 当前子话术的签字成功后的语音识别提示cell是否满足勾选条件（签名完成后，才可勾选签字内容）
 @param isAutoChoose    当前判断条件（勾选动作）来源。YES：代码内部自动勾选；NO：手动勾选。
 */
- (BOOL)isSignSpeechContentChoosableWithIsAutoChoose:(BOOL)isAutoChoose;

/**
 判断当前子话术的内容是否可勾选
 @param isSpeechContent  cell中显示的文本内容（text）。YES表示text为speechContent；NO表示text为signSpeechContent
 @param isAutoChoose    当前判断条件（勾选动作）来源。YES：代码内部自动勾选；NO：手动勾选。
 @return nil：可以勾选；error：不可勾选的错误原因。
 */
- (YCOBaseError *)chouldChooseWithIsSpeechContent:(BOOL)isSpeechContent
                                       isAutoChoose:(BOOL)isAutoChoose;

/**
 判断当前节点话术（tipModel）是否完成要求的内容(即全部勾选)
 */
- (BOOL)isCompletedOfCurrentTipModel;

/**
 判断当前子话术（subTipModel）是否完成要求的内容
 */
- (BOOL)isCompletedOfCurrentSubTipModel;

/** 话术文本(voiceContent)是否已播报。
    如果子话术的不允许语音播报（canPlayVoice为NO），直接返回YES
 */
- (BOOL)isVoiceContentPlayed;

/** 签字成功后的语音识别文本(ignVoiceContent)是否已播报。
    如果子话术的不允许语音播报（canPlayVoice为NO），直接返回YES
 */
- (BOOL)isSignVoiceContentPlayed;

/**
 当前子话术是否已签名。如果当前子话术不需要签名或者需要签名并且以完成，则返回YES。
 */
- (BOOL)isSigned;

/**
 判断是否能够执行《下一步》操作
 即判断当前话术还有可录制的子话术
 @return 是否存在下一个可录制的子话术。YES：存在；NO：不存在。
 */
- (BOOL)chouldNextAction;
/** 执行《下一步》操作。
 @return 执行结果。YES：存在并选中了满足条件的subTipModel（子话术）;NO：不存在。
 */
- (BOOL)nextAction;
/**
 判断是否能够执行《上一步》操作
 即是在currentSubTipModel（当前子话术）之前是否存在可录制的subTipModel（子话术），如果有，选中与当前子话术最近的一个。
 @return 是否存在上一个可录制的子话术。YES：存在；NO：不存在。
 */
- (BOOL)chouldBackAction;
/** 执行《上一步》操作 。
 @return YES：存在并选中了满足条件的subTipModel（子话术）;NO：不存在
 */
- (BOOL)backAction;
/** 重置当前话术中所有录制相关的参数 */
- (void)resetCurrentTipModel;
/** 重置当前子话术录制相关的参数 */
- (void)resetCurrentSubTipModel;

/** 重置话术的所有子话术中录制相关的参数 */
- (void)resetTipModel:(YcoreTipModel *)tipModel;

/** 重置子节点的有关录制的参数 */
- (void)resetSubTipModel:(YcoreSubTipModel *)subTipModel;

/**
 判断是否能够切换到指定的话术节点
 @param tipIndex tip（话术）在tiplist（话术集合）的位置
 @param subTipIndex subTip（子话术）在tip（话术）中的位置
 */
- (BOOL)chouldSelectedTipAtIndex:(NSInteger)tipIndex
                   subTipAtIndex:(NSInteger)subTipIndex;

/**
 选中某一个节点。执行成功返回YES，失败返回NO。
 @param tipIndex tip（话术）在tiplist（话术集合）的位置
 @param subTipIndex subTip（子话术）在tip（话术）中的位置
 */
- (BOOL)selectedTipAtIndex:(NSInteger)tipIndex
                   subTipAtIndex:(NSInteger)subTipIndex;

/**
 判断指定节点是否完成要求的内容(即全部勾选)
 @param tipModel 指定的话术节点
 */
- (BOOL)isCompletedOfTipModel:(YcoreTipModel *)tipModel;

/**
 判断指定子节点是否完成要求的内容
 @param subTipModel 指定的话术子节点
 */
- (BOOL)isCompletedOfSubTipModel:(YcoreSubTipModel *)subTipModel;

- (YcoreTipModel *)getTipModelAtIndex:(NSInteger)index;
- (YcoreSubTipModel *)getSubTipModelOfTipModel:(YcoreTipModel *)tipModel atIndex:(NSInteger)index;
- (YcoreSubTipModel *)getSubTipModelAtTipIndex:(NSInteger)tipIndex subTipIndex:(NSInteger)subTipIndex;
- (YcoreSubTipModel *)getSubTipModelByGroupInfo:(NSString *)groupInfo;
@end

NS_ASSUME_NONNULL_END
