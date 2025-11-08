//
//  YcoreTipManager.m
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/13.
//

#import "YcoreTipManager.h"

@interface YcoreTipManager ()

/** 当前话术的索引 */
@property (nonatomic,assign) NSInteger currentTipIndex;
/** 当前话术子环节的索引 */
@property (nonatomic,assign) NSInteger currentSubTipIndex;

@end

@implementation YcoreTipManager

- (instancetype)initWithTipList:(NSArray<YcoreTipModel *> *)tipList
                       tipIndex:(NSInteger)tipIndex
                    subTipIndex:(NSInteger)subTipIndex {
    self = [super init];
    if (self) {
        _tipList = tipList;
        _currentTipIndex = tipIndex;
        _currentSubTipIndex = subTipIndex;
    }
    return self;
}

#pragma mark — Public
- (BOOL)isRecognizeLocal {
    return self.subTipModel.templateContent.executeRoleType == YcoreRTCIdentityType_Agent;
}

- (NSString *)getCurrentExcuteRole {
    return self.subTipModel.templateContent.executeRole;
}

- (NSString *)getCurrentExcuteName {
    return self.subTipModel.templateContent.executeName;
}

- (BOOL)isFirstSubTipOfAll {
    return [self isFirstTip] && [self isFirstSubTipOfTip];
}

- (BOOL)isLastSubTipOfAll {
    return [self isLastTip] && [self isLastSubTipOfTip];
}

- (BOOL)isSpeechContentChoosableWithIsAutoChoose:(BOOL)isAutoChoose {
    return [self chouldChooseWithIsSpeechContent:YES isAutoChoose:isAutoChoose] == nil;
}

- (BOOL)isSignSpeechContentChoosableWithIsAutoChoose:(BOOL)isAutoChoose {
    return [self chouldChooseWithIsSpeechContent:NO isAutoChoose:isAutoChoose] == nil;
}

- (YCOBaseError *)chouldChooseWithIsSpeechContent:(BOOL)isSpeechContent isAutoChoose:(BOOL)isAutoChoose {
    return [self chouldChooseWithSubTipModel:self.subTipModel isSpeechContent:isSpeechContent isAutoChoose:isAutoChoose];
}

- (BOOL)isCompletedOfCurrentTipModel {
    return [self isCompletedOfTipModel:self.tipModel];
}

- (BOOL)isCompletedOfCurrentSubTipModel {
    return [self isCompletedOfSubTipModel:self.subTipModel];
}

- (BOOL)isVoiceContentPlayed {
    return [self.subTipModel isCompletedVoiceContentPlay];
}

- (BOOL)isSignVoiceContentPlayed {
    return [self.subTipModel isCompletedSignVoiceContentPlay];
}

- (BOOL)isSigned {
    BOOL res = YES;
    switch (self.subTipModel.templateType) {
        case YcoreTipTemplateTypeText_Sign:
        case YcoreTipTemplateTypeText_Sign_ASR:
        case YcoreTipTemplateTypeText_PDF_Sign:
        case YcoreTipTemplateTypeText_PDF_RiskMarkCopySign:
            res = [self.subTipModel.signImage isKindOfClass:[UIImage class]];
            break;
            
        default:
            break;
    }
    return res;
}

- (BOOL)chouldNextAction {
    BOOL res = [self chouldNextActionWithCompletion:^(NSInteger tipIndex, NSInteger subTipIndex) {
        
    }];
    return res;
}

- (BOOL)nextAction {
    Ycore_WeakSelf(self)
    BOOL res = [self chouldNextActionWithCompletion:^(NSInteger tipIndex, NSInteger subTipIndex) {
        weakself.currentTipIndex = tipIndex;
        weakself.currentSubTipIndex = subTipIndex;
    }];
    return res;
}

- (BOOL)chouldBackAction {
    BOOL res = [self chouldBackActionWithCompletion:^(NSInteger tipIndex, NSInteger subTipIndex) {
        
    }];
    return res;
}

- (BOOL)backAction {
    Ycore_WeakSelf(self)
    BOOL res = [self chouldBackActionWithCompletion:^(NSInteger tipIndex, NSInteger subTipIndex) {
        weakself.currentTipIndex = tipIndex;
        weakself.currentSubTipIndex = subTipIndex;
    }];
    return res;
}

- (void)resetCurrentTipModel {
    [self resetTipModel:self.tipModel];
}

- (void)resetCurrentSubTipModel {
    [self resetSubTipModel:self.subTipModel];
}

- (BOOL)chouldSelectedTipAtIndex:(NSInteger)tipIndex
                   subTipAtIndex:(NSInteger)subTipIndex {
    
    BOOL res = tipIndex < self.tipList.count;
    if (res) {
        YcoreTipModel *tipModel = self.tipList[tipIndex];
        res = subTipIndex < tipModel.tipsList.count;
        if (res) {
            YcoreSubTipModel *subTipModel = tipModel.tipsList[subTipIndex];
            res = subTipModel.selectable;
        }
    }
    return res;
}

- (BOOL)selectedTipAtIndex:(NSInteger)tipIndex
                   subTipAtIndex:(NSInteger)subTipIndex {
    BOOL res = [self chouldSelectedTipAtIndex:tipIndex subTipAtIndex:subTipIndex];
    if (res) {
        self.currentTipIndex = tipIndex;
        self.currentSubTipIndex = subTipIndex;
    }
    return res;
}

/**
 判断指定节点是否完成要求的内容
 @param tipModel 指定的话术节点
 */
- (BOOL)isCompletedOfTipModel:(YcoreTipModel *)tipModel {
    __block BOOL result = YES;
    [tipModel.tipsList enumerateObjectsUsingBlock:^(YcoreSubTipModel * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        BOOL res = [self isCompletedOfSubTipModel:obj];
        if (!res) {
            result = NO;
            *stop = YES;
        }
    }];
    return result;
}

/**
 判断指定子节点是否完成要求的内容
 @param subTipModel 指定的话术子节点
 */
- (BOOL)isCompletedOfSubTipModel:(YcoreSubTipModel *)subTipModel {
    BOOL res = YES;
    
    if (Ycore_ValidString(subTipModel.templateContent.speechContent)) {
        res = res && subTipModel.speechContentChoosed;
    }
    if (Ycore_ValidString(subTipModel.templateContent.signSpeechContent)) {
        res = res && subTipModel.signSpeechContentChoosed;
    }
    
    return res;
}

- (YcoreTipModel *)getTipModelAtIndex:(NSInteger)index {
    if (Ycore_ValidArrayCountGreaterNum(self.tipList, index)) {
        return self.tipList[index];
    }
    return nil;
}

- (YcoreSubTipModel *)getSubTipModelOfTipModel:(YcoreTipModel *)tipModel atIndex:(NSInteger)index {
    if ([tipModel isKindOfClass:[YcoreTipModel class]] && Ycore_ValidArrayCountGreaterNum(tipModel.tipsList, index)) {
        return tipModel.tipsList[index];
    }
    return nil;
}

- (YcoreSubTipModel *)getSubTipModelAtTipIndex:(NSInteger)tipIndex subTipIndex:(NSInteger)subTipIndex {
    YcoreTipModel *tipModel = [self getTipModelAtIndex:tipIndex];
    if (tipModel) {
        YcoreSubTipModel *subTipModel = [self getSubTipModelOfTipModel:tipModel atIndex:subTipIndex];
        return subTipModel;
    }
    return nil;
}

- (YcoreSubTipModel *)getSubTipModelByGroupInfo:(NSString *)groupInfo {
    __block YcoreSubTipModel *subTipModel = nil;
    if (Ycore_ValidString(groupInfo)) {
        [self.tipList enumerateObjectsUsingBlock:^(YcoreTipModel * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
            
            [obj.tipsList enumerateObjectsUsingBlock:^(YcoreSubTipModel * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
                if ([obj.groupInfo isEqualToString:groupInfo]) {
                    subTipModel = obj;
                    *stop = YES;
                }
            }];
            
            if (subTipModel) {
                *stop = YES;
            }
        }];
    }
    return subTipModel;
}

#pragma mark — Private

- (YcoreTipModel *)tipModel {
    if (Ycore_ValidArrayCountGreaterNum(self.tipList, self.currentTipIndex)) {
        return self.tipList[self.currentTipIndex];
    }
    return nil;
}

- (YcoreSubTipModel *)subTipModel {
    if (Ycore_ValidArrayCountGreaterNum(self.tipModel.tipsList, self.currentSubTipIndex)) {
        YcoreSubTipModel *subTipModel = self.tipModel.tipsList[self.currentSubTipIndex];
        if (!subTipModel.canPlayVoice) {
            subTipModel.voiceContentPlayed = YES;
            subTipModel.signVoiceContentPlayed = YES;
        }
        return subTipModel;
    }
    return nil;
}

/** 当前话术是否为第一个话术 */
- (BOOL)isFirstTip {
    return self.currentTipIndex == 0;
}

/** 当前话术是否为最后一个话术 */
- (BOOL)isLastTip {
    return self.currentTipIndex == self.tipList.count - 1;
}

/** 当前子话术是否为该话术中第一个 */
- (BOOL)isFirstSubTipOfTip {
    return self.currentSubTipIndex == 0;
}
/** 当前子话术是否为该话术中最后一个 */
- (BOOL)isLastSubTipOfTip {
    return self.currentSubTipIndex == self.tipModel.tipsList.count - 1;
}

- (BOOL)chouldNextActionWithCompletion:(YcooreTipManagerTipBlock)completion {
    for (NSInteger i = self.currentTipIndex; i < self.tipList.count; i++) {
        YcoreTipModel *tipModel = self.tipList[i];
        NSInteger k = 0;
        if (i == self.currentTipIndex) {
            k = self.currentSubTipIndex + 1;
        }
        for (; k < tipModel.tipsList.count; k++) {
            YcoreSubTipModel *subTipModel = tipModel.tipsList[k];
            if (subTipModel.selectable) {
                if (completion) completion(i, k);
                return YES;
            }
        }
    }
    return NO;
}

- (BOOL)chouldBackActionWithCompletion:(YcooreTipManagerTipBlock)completion {
    for (NSInteger i = self.currentTipIndex; i < self.tipList.count; i--) {
        YcoreTipModel *tipModel = self.tipList[i];
        NSInteger k = tipModel.tipsList.count - 1;
        if (i == self.currentTipIndex) {
            k = self.currentSubTipIndex - 1;
        }
        for (; k >= 0; k--) {
            YcoreSubTipModel *subTipModel = tipModel.tipsList[k];
            if (subTipModel.selectable) {
                if (completion) completion(i, k);
                return YES;
            }
        }
    }
    return NO;
}

/**
 判断子话术的内容是否可勾选
 @param subTipModel 子话术
 @param isSpeechContent  cell中显示的文本内容（text）。YES表示text为speechContent；NO表示text为signSpeechContent
 @param isAutoChoose    当前判断条件（勾选动作）来源。YES：代码内部自动勾选；NO：手动勾选。
 @return nil：可以勾选；error：不可勾选
 */
- (YCOBaseError *)chouldChooseWithSubTipModel:(YcoreSubTipModel *)subTipModel
                                isSpeechContent:(BOOL)isSpeechContent
                                   isAutoChoose:(BOOL)isAutoChoose {
    YcoreBaseErrorType errorType = YcoreBaseErrorType_Null;
    BOOL res = YES;
    
    if (isSpeechContent) {
        
        ///话术播报
        res = [subTipModel isCompletedVoiceContentPlay];
        if (!res && errorType == YcoreBaseErrorType_Null) {
            errorType = YcoreBaseErrorType_Record_NotChoose_TipVoiceContentNotPlay;
        }
        
        ///执业证展示
        res = [subTipModel isCompletedAgentLicense];
        if (!res && errorType == YcoreBaseErrorType_Null) {
            errorType = YcoreBaseErrorType_Record_NotChoose_AgentLicense_NotShow;
        }
        
        ///风险问答
        res = [subTipModel isCompletedRiskAssessment];
        if (!res && errorType == YcoreBaseErrorType_Null) {
            errorType = YcoreBaseErrorType_Record_NotChoose_NotRiskAssessment;
        }
        
        ///授权声明
        res = [subTipModel isCompletedAuthorizationAndDeclaration];
        if (!res && errorType == YcoreBaseErrorType_Null) {
            errorType = YcoreBaseErrorType_Record_NotChoose_NotAuthorizationAndDeclaration;
        }
        
        ///PDF展示
        res = [subTipModel isCompletedPDF];
        if (!res && errorType == YcoreBaseErrorType_Null) {
            if (!subTipModel.isPDFBrowsed) {
                errorType = YcoreBaseErrorType_Record_NotChoose_PDF_NotBrowsed;
            }
            else {
                errorType = YcoreBaseErrorType_Record_NotChoose_PDF_VoiceContentNotPlay;
            }
        }
        
        ///签名
        res = [subTipModel isCompletedSign];
        if (!res && errorType == YcoreBaseErrorType_Null) {
            if ([subTipModel shouldShowPDF]) {
                errorType = YcoreBaseErrorType_Record_NotChoose_PDF_NotSign;
            }
            else {
                errorType = YcoreBaseErrorType_Record_NotChoose_NotSign;
            }
        }
        
        ///语音识别
        if ([subTipModel isASROfSpeechContent]) {
            res = [subTipModel isCompletedASR];
//            if (!res && !isAutoChoose) {
//                res = subTipModel.asrFailureCount >= Ycore_ChouldManualChose_ASRFail_Number;
//            }
            if (!res && errorType == YcoreBaseErrorType_Null) {
                errorType = YcoreBaseErrorType_Record_NotChoose_ASR_NotFinish;
            }
        }
        
        ///身份证识别
        res = [subTipModel isCompletedIdCardRecognize];
//        if (!res && !isAutoChoose) {
//            res = subTipModel.asrFailureCount >= Ycore_ChouldManualChose_ASRFail_Number;
//        }
        if (!res && errorType == YcoreBaseErrorType_Null) {
            errorType = YcoreBaseErrorType_Record_NotChoose_IdCardRecognize_NotFinish;
        }
        
        ///印章识别
        res = [subTipModel isCompletedSealRecognize];
//        if (!res && !isAutoChoose) {
//            res = subTipModel.asrFailureCount >= Ycore_ChouldManualChose_ASRFail_Number;
//        }
        if (!res && errorType == YcoreBaseErrorType_Null) {
            errorType = YcoreBaseErrorType_Record_NotChoose_SealRecognize_NotFinish;
        }
        
        ///文字识别
        res = [subTipModel isCompletedOCR];
        if (!res && errorType == YcoreBaseErrorType_Null) {
            errorType = YcoreBaseErrorType_Record_NotChoose_TextRecognize_NotFinish;
        }
        
        ///人脸认证
        res = [subTipModel isCompletedFaceCheck];
        if (!res && errorType == YcoreBaseErrorType_Null) {
            errorType = YcoreBaseErrorType_Record_NotChoose_FaceCheck_NotFinish;
        }
    }
    else {
        ///签名提醒播报
        res = [subTipModel isCompletedSignVoiceContentPlay];
        if (!res && errorType == YcoreBaseErrorType_Null) {
            errorType = YcoreBaseErrorType_Record_NotChoose_TipVoiceContentNotPlay;
        }
        
        ///语音识别
        res = [subTipModel isCompletedASR];
        if (!res && !isAutoChoose) {
            res = subTipModel.asrFailureCount >= Ycore_ChouldManualChose_ASRFail_Number;
        }
        if (!res && errorType == YcoreBaseErrorType_Null) {
            errorType = YcoreBaseErrorType_Record_NotChoose_ASR_NotFinish;
        }
        
    }
    
    YCOBaseError *error = nil;
    if (errorType != YcoreBaseErrorType_Null) {
        error = [[YCOBaseError alloc] initWithErrorType:errorType];
    }
    return error;
}

/** 重置话术的所有子话术中录制相关的参数 */
- (void)resetTipModel:(YcoreTipModel *)tipModel {
    [tipModel.tipsList enumerateObjectsUsingBlock:^(YcoreSubTipModel * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        [self resetSubTipModel:obj];
    }];
}

/** 重置子节点的有关录制的参数 */
- (void)resetSubTipModel:(YcoreSubTipModel *)subTipModel {
    subTipModel.startTime = 0;
    subTipModel.endTime = 0;
    subTipModel.selectable = YES;
    subTipModel.voiceContentPlayed = NO;
    subTipModel.speechContentChoosed = NO;
    subTipModel.signVoiceContentPlayed = NO;
    subTipModel.signSpeechContentChoosed = NO;
    subTipModel.isAuthorizationAndDeclaration = NO;
    subTipModel.asrFailureCount = 0;
    subTipModel.signImage = nil;
    subTipModel.agentLicenseImage = nil;
    subTipModel.asrFailureCount = 0;
    subTipModel.templateContent.state = YcoreRecognitionStateNull;
    subTipModel.faceLocation.state = YcoreRecognitionStateNull;
    subTipModel.captureState = YcoreRecognitionStateNull;
    subTipModel.isPDFBrowsed = NO;
    subTipModel.PDFVoiceContentPlayed = NO;
    subTipModel.PDFVoiceContent = nil;
    subTipModel.agent_syncScreenUrl = nil;
    subTipModel.remote_syncScreenUrl = nil;
}

@end
