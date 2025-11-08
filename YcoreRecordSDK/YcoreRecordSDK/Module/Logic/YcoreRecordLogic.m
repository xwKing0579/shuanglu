//
//  YcoreRecordLogic.m
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/6.
//

#import "YcoreRecordLogic.h"
#import "YcoreNotificationConfig.h"
#import "YCOHttpManager.h"
#import "YcoreUserManager.h"
#import "YcoreConfiguration.h"
#import "YcoreConfiguration+URL.h"
#import "HMScanner.h"
#import "YcoreRejectInfoModel.h"
#import "UIImage+YcoreAdd.h"
#import "YcoreCacheUtil.h"
#import "YcoreEncryptUtil.h"
#import "YcoreTipDAO.h"
#import "YcoreTransactionDAO.h"

#import "YcLogTool.h"

#import "NSArray+YcoreAdd.h"
@interface YcoreRecordLogic ()

/** 话术模型管理对象 */
@property (nonatomic,strong) YcoreTipManager *tipManager;
/** 签名管理对象 */
@property (nonatomic,strong) YcoreSignManager *signManager;
/** IM */
@property (nonatomic,strong) YcoreIMManager *imManager;

/** popView的显示内容类型 */
@property (nonatomic,assign) YcoreRecordPopContentType popViewContentType;
/** popView的title */
@property (nonatomic,copy) NSString *popViewTitle;
/** 当前环节的签名类型 */
@property (nonatomic,assign) YcoreSignBizType signBizType;

/** 当前播报内容是否为话术文本类型。 */
@property (nonatomic,assign) YcoreRecordTTSTextType ttsTextType;
/** 最近响应的话术文本中的超链接数据模型 */
@property (nonatomic,strong) YcoreTipTextLinkModel *linkModel;
/** 是否为驳回补录 */
@property (nonatomic,assign) BOOL isReject;
/** 是否正在语音播报 */
@property (nonatomic,assign) BOOL isTTS;
@property (nonatomic,assign) BOOL isTTSPause;

/** 是否正在语音识别 */
@property (nonatomic,assign) BOOL isASR;
/** 是否正在文字识别 */
@property (nonatomic,assign) BOOL isOCR;
/** 是否正在是身份证识别 */
@property (nonatomic,assign) BOOL isIdCardRecognize;
/** 是否正在是印章识别 */
@property (nonatomic,assign) BOOL isSealRecognize;
/** 是否正在是人脸认证 */
@property (nonatomic,assign) BOOL isFaceCheck;
/** 是否正在人脸检测 */
@property (nonatomic,assign) BOOL isFaceLocation;
/** 是否正在进行重录 */
@property (nonatomic,assign) BOOL isRerecord;
/** 是否正在进行上一步 */
@property (nonatomic,assign) BOOL isBack;
/** 是否正在进行下一步 */
@property (nonatomic,assign) BOOL isNext;
/** 是否正在执行跳过 */
@property (nonatomic,assign) BOOL isSkiping;
/** 是否正在展示自动打开的超链 */
@property (nonatomic,assign) BOOL isShowAutoOPenLink;

/** 当前子节点录制内容信息的模型 */
@property (nonatomic,strong) YcoreTipRecordInfoModel *currentSubTipRecordInfoModel;

/** 整个录制过程中的快照截图文件信息的集合 */
@property (nonatomic,strong) NSMutableArray *snapShotFileList;
/** 当前子节点留存的快照截图集合 */
@property (nonatomic,strong) YcoreRecordSnapShotInfoModel *currentSubTipSnapInfoModel;

/** 当前节点已发的消息 */
@property (nonatomic,strong) NSMutableArray<YcoreIMSendMessage *> *sendMessageList;

/** 是否所有节点均以录制 */
@property (nonatomic,assign) BOOL isAllTipRecorded;

@property (nonatomic,strong) YcoreTransactionBean *transaction;

@end

@implementation YcoreRecordLogic
{
    NSString     *_tips;
    NSInteger     _rerecordTipIndex;
    NSInteger     _rerecordSubTipIndex;
    NSDictionary *_rerecordTipDic;///缓存tipModel在重录之前的数据，以便取消重录时，回复原有数据。
}

- (instancetype)init {
    self = [super init];
    if (self) {
        
        _recordTimeList = [NSMutableArray array];
        
        _snapShotFileList = [NSMutableArray array];
        
        _sendMessageList = [NSMutableArray array];
        
        _signManager = [[YcoreSignManager alloc] init];
        
        [self addNotification];
    }
    return self;
}

- (void)dealloc {
    [self removeNotification];
}

#pragma mark —---------------------------------------------- Public

- (void)setTransactionId:(NSString *)transactionId {
    _transactionId = transactionId;
    _transaction = [YcoreTransactionDAO getTransactionById:transactionId];
}

#pragma mark — 传入话术和驳回信息
/**
 传入话术内容和驳回内容
 @param tips    话术内容json字符串
 */
- (void)setTips:(NSString *)tips {
    NSArray *tipList = [NSArray yy_modelArrayWithClass:[YcoreTipModel class] json:tips];
    
    ///第一个显示的话术的大小节点的索引
    NSInteger firstTipIndex = NSNotFound;
    NSInteger firstSubTipIndex = NSNotFound;
    
    for (NSInteger i = 0; i < tipList.count; i++) {
        YcoreTipModel *tipModel = tipList[i];
        
        for (NSInteger j = 0; j < tipModel.tipsList.count; j++) {
            YcoreSubTipModel *subTipModel = tipModel.tipsList[j];
            if (subTipModel.selectable) {
                firstTipIndex = i;
                firstSubTipIndex = j;
                break;
            }
        }
        
        if (firstTipIndex != NSNotFound) break;
    }
    
    _tips = tips;
    self.tipList = tipList;
    self.tipManager = [[YcoreTipManager alloc] initWithTipList:tipList tipIndex:firstTipIndex subTipIndex:firstSubTipIndex];
    self.isAllTipRecorded = firstTipIndex == NSNotFound;
}

- (NSString *)tipJsonString {
    NSString *tips = _tips;
    // 已录制的话术记录
    YcoreTipBean *tipBean = [YcoreTipDAO getAllTipWithTransactionId:self.transactionId].firstObject;
    if (Ycore_ValidString(tipBean.tip))
        tips = tipBean.tip;
    
    return tips;
}

- (NSAttributedString *)getNotice {
    NSInteger index = self.tipManager.currentTipIndex;
    NSString *notice = [self notices].firstObject;
    
    NSMutableAttributedString *muStr = [[NSMutableAttributedString alloc] initWithString:notice];
    NSMutableParagraphStyle *paragraph = [[NSMutableParagraphStyle alloc] init];
    paragraph.paragraphSpacing = 15;
    [muStr addAttributes:@{NSParagraphStyleAttributeName : paragraph, NSForegroundColorAttributeName : Ycore_TextColor_SubContent, NSFontAttributeName : [YcoreFont systemFontOfSize:12]} range:NSMakeRange(0, notice.length)];
    return [muStr copy];
}

- (NSArray<NSString *> *)getMenuTitles {
    NSMutableArray *array = [NSMutableArray array];
    for (NSInteger i = 0; i < self.tipList.count; i++) {
        NSString *title = [NSString stringWithFormat:@"节点%ld", i];
        YcoreTipModel *tipModel = [self.tipManager getTipModelAtIndex:i];
        if (Ycore_ValidString(tipModel.mainNode)) {
            title = tipModel.mainNode;
        }
        [array addObject:title];
    }
    
    if (Ycore_ValidArray(array)) {
        [array addObject:@"预检"];
    }
    
    return [array copy];
}

- (NSArray<YcoreTipRecordInfoModel *> *)getDataSourceOfPreView {
    
    NSMutableArray *dataSource = [NSMutableArray array];
    NSMutableArray *recordTimeList = [NSMutableArray array];
    YcoreTipBean *tip = [YcoreTipDAO getAllTipWithTransactionId:self.transactionId].firstObject;
    NSArray *allTips = [NSArray yy_modelArrayWithClass:[YcoreTipRecordInfoModel class] json:tip.allTips];
    if (Ycore_ValidArray(allTips))
        [recordTimeList addObjectsFromArray:allTips];
    
    [recordTimeList addObjectsFromArray:self.recordTimeList];
    
    
    for (NSInteger i = 0; i < self.tipList.count; i++) {
        YcoreTipModel *tipModel = self.tipList[i];
        NSMutableArray *arr = [NSMutableArray array];
        for (NSInteger k = 0; k < tipModel.tipsList.count; k++) {
            YcoreSubTipModel *subTipModel = tipModel.tipsList[k];
            [recordTimeList enumerateObjectsWithOptions:NSEnumerationReverse usingBlock:^(YcoreTipRecordInfoModel *  _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
                if ([obj.groupInfo isEqualToString:subTipModel.groupInfo]) {
                    [arr addObject:obj];
                    *stop = YES;
                }
            }];
        }
        
        if (Ycore_ValidArray(arr))
            [dataSource addObject:arr];
    };
    
    return [dataSource copy];
}

- (NSArray<YcoreRecordTipListBaseSectionHeaderViewModel *> *)getDataSourceOfListView {
    NSMutableArray *array = [NSMutableArray array];
    YcoreSubTipModel *subTipModel = self.tipManager.subTipModel;
    YcoreTipTemplateType type = subTipModel.templateType;
    ///驳回原因和整改意见
    if ([self getCellModelOfauditCause] && [self getCellModelOfamendmentCause]) {
        YcoreRecordTipListBaseSectionHeaderViewModel *presetSectionModel = [[YcoreRecordTipListBaseSectionHeaderViewModel alloc] init];
        NSMutableArray *arr = [NSMutableArray array];
        if ([self getCellModelOfauditCause]) {
            [arr addObject:[self getCellModelOfauditCause]];
        }
        if ([self getCellModelOfamendmentCause]) {
            [arr addObject:[self getCellModelOfamendmentCause]];
        }
        presetSectionModel.cellModels = [arr copy];
        [array addObject:presetSectionModel];
    }
   
    YcoreRecordTipListBaseSectionHeaderViewModel *sectionModel = [self getListViewSectionModelWithType:type];
    if (sectionModel) [array addObject:sectionModel];
    ///人脸认证结果
    if (subTipModel.templateType == YcoreTipTemplateTypeText_FaceCheck && subTipModel.templateContent.state != YcoreRecognitionStateNull) {
        YcoreRecordTipListTextSectionHeaderViewModel *resultSectionModel = [[YcoreRecordTipListTextSectionHeaderViewModel alloc] init];
        resultSectionModel.text = @"认证结果";
        YcoreRecordTipListFaceCheckResultCollectionViewCellModel *cellModel = [self getCellModelOfFaceCheckResult];
        resultSectionModel.cellModels = @[cellModel];
        [array addObject:resultSectionModel];
    }
    
    ///当前子环节的签名类型
    switch (type) {
        case YcoreTipTemplateTypeText_PDF_Sign:
            self.signBizType = YcoreSignBizTypeSignProFlag;
            break;
        case YcoreTipTemplateTypeText_Sign:
        case YcoreTipTemplateTypeText_Sign_ASR:
            self.signBizType = YcoreSignBizTypePolicyFlag;
            break;
        case YcoreTipTemplateTypeText_PDF_RiskMarkCopySign:
            self.signBizType = YcoreSignBizTypeSign38Flag;
            break;
            
        default:
            self.signBizType = YcoreSignBizTypeNull;
            break;
    }
    
    if (!self.currentSubTipRecordInfoModel || ![self.currentSubTipRecordInfoModel.subTitle isEqualToString:self.tipManager.subTipModel.subTitle]) {
        self.currentSubTipRecordInfoModel = nil;
        self.currentSubTipRecordInfoModel = [[YcoreTipRecordInfoModel alloc] init];
        self.currentSubTipRecordInfoModel.subTitle = self.tipManager.subTipModel.subTitle;
        if (![self.tipManager isCompletedOfCurrentSubTipModel]) {
            self.currentSubTipRecordInfoModel.startTime = self.duration;
            self.tipManager.subTipModel.startTime = self.duration;
        }
        
        _currentSubTipSnapInfoModel = [[YcoreRecordSnapShotInfoModel alloc] init];
        _currentSubTipSnapInfoModel.pushTime = self.duration;
    }
    
    return [array copy];
}

- (NSArray<YcoreRecordTipListBaseSectionHeaderViewModel *> *)getDataSourceOfPopView {
    NSMutableArray *array = [NSMutableArray array];
    switch (self.popViewContentType) {
            ///证件
        case YcoreRecordPopContentTypeLicensed:
        case YcoreRecordPopContentTypeDownloadImage:
        {
            self.popViewTitle = self.linkModel.fileName;
            YcoreRecordTipListBaseSectionHeaderViewModel *sectionModel = [[YcoreRecordTipListBaseSectionHeaderViewModel alloc] init];
            YcoreRecordTipListImageCollectionViewCellModel *cellModel = [self getCellModelOfAgentImage];
            sectionModel.cellModels = @[cellModel];
            [array addObject:sectionModel];
        }
            break;
            ///PDF
        case YcoreRecordPopContentTypePDF:
        case YcoreRecordPopContentTypePDFAndSign:
        {
            self.popViewTitle = self.linkModel.fileName;
            YcoreRecordTipListBaseSectionHeaderViewModel *sectionModel = [[YcoreRecordTipListBaseSectionHeaderViewModel alloc] init];
            YcoreRecordTipListBaseCollectionViewCellModel *cellModel = [self getCellModelOfPDF];
            if (cellModel) sectionModel.cellModels = @[cellModel];
            
            [array addObject:sectionModel];
            //            if (self.popViewContentType == YcoreRecordPopContentTypePDFAndSign) {
            //                YcoreRecordTipListPopSignSectionHeaderViewModel *signSectionModel = [[YcoreRecordTipListPopSignSectionHeaderViewModel alloc] init];
            //                signSectionModel.text = @"客户签名";
            //                if ([self getCellModelOfQrcodeSign]) {
            //                    YcoreRecordTipQrcodeSignCollectionViewCellModel *signCellModel = [self getCellModelOfQrcodeSign];
            //                    signCellModel.shouldHiddenDotted = YES;
            //                    signSectionModel.cellModels = @[signCellModel];
            //                }
            //                if ([self getCellModelOfBoardSign]) {
            //                    YcoreRecordTipDrawingBoardSignCollectionViewCellModel *signCellModel = [self getCellModelOfBoardSign];
            //                    signCellModel.shouldHiddenDotted = YES;
            //                    signSectionModel.cellModels = @[signCellModel];
            //                }
            //
            //                [array addObject:signSectionModel];
            //            }
        }
            break;
        case YcoreRecordPopContentTypeCASign:
        {
            self.popViewTitle = [NSString stringWithFormat:@"%@%@签字", [self.tipManager getCurrentExcuteRole], [self.tipManager getCurrentExcuteName]];
            YcoreRecordTipListBaseSectionHeaderViewModel *sectionModel = [[YcoreRecordTipListBaseSectionHeaderViewModel alloc] init];
            YcoreRecordTipListBaseCollectionViewCellModel *cellModel = [self getCellModelOfSignBoard];
            sectionModel.cellModels = @[cellModel];
            [array addObject:sectionModel];
        }
            break;
        case YcoreRecordPopContentTypeRiskAssessment:
        {
            self.popViewTitle = self.linkModel.fileName;
            YcoreRecordTipListBaseSectionHeaderViewModel *sectionModel = [[YcoreRecordTipListBaseSectionHeaderViewModel alloc] init];
            YcoreRecordTipListWebSignCollectionViewCellModel *cellModel = [self getCellModelOfSignBoard];
            sectionModel.cellModels = @[cellModel];
            [array addObject:sectionModel];
        }
            break;
            
        default:
            break;
    }
    return [array copy];
}

- (NSString *)getTitleOfPopView {
    return self.popViewTitle;
}

- (NSString *)getAlertMessageOfPopView {
    return nil;
    NSString *message = nil;
    YcoreSubTipModel *subTipModel = self.tipManager.subTipModel;
    BOOL isPopPDF = [subTipModel shouldShowPDF];
    ///因为有一种模型是纯文本+PDF，但是该PDF是通过超链类型为t004中url形式加载的，这种情况不显示该提示
    if (isPopPDF && !subTipModel.isPDFBrowsed && self.popViewContentType != YcoreRecordPopContentTypeRiskAssessment) {
        message = @"本环节需完整阅读PDF";
    }
    return message;
}

- (NSInteger)getCountdownOfPopView {
    return 0;//self.linkModel.cutdown;
}

- (YcoreRecordPopContentType)getConntentTypeOfPopView {
    return self.popViewContentType;
}

- (void)popViewCloseHandler {
    YcoreSubTipModel *subTipModel = self.tipManager.subTipModel;
    
    if (self.isShowAutoOPenLink) self.isShowAutoOPenLink = NO;
    
    if (subTipModel.isAutoChoose && [self.tipManager isSpeechContentChoosableWithIsAutoChoose:YES]) {
        [self updateSubTipModelChoose];
        [self reloadTipListView];
    }
    else if (subTipModel.templateType == YcoreTipTemplateTypeText_PDF_ASR) {
        [self chouldAutoStartASR];
        [self reloadTipListView];
    }
    else if (subTipModel.templateType == YcoreTipTemplateTypeText_PDF_Sign) {
        [self reloadTipListView];
    }
}

- (void)saveVideoHandler {
    [self saveSubTipRecordInfo];
}

- (void)ttsPlayOrPause:(BOOL)isPause {
    if (!self.isTTS) return;
    if (self.isTTSPause == isPause) return;
    
    self.isTTSPause = !self.isTTSPause;
    if (self.ttsPlayOrPauseBlock) self.ttsPlayOrPauseBlock();
    
    switch (self.ttsTextType) {
        case YcoreRecordTTSTextTypePDFVoiceContent:
            [[NSNotificationCenter defaultCenter] postNotificationName:YcoreRecordPDFVoiceContentPlayStateDidChangedNotification object:@(!self.isTTSPause)];
            break;
            
        default:
            [self reloadTipListView];
            break;
    }
}

- (void)ttsFinishedHandler:(BOOL)finished {
    self.isTTS = NO;
    if (!finished) {
        return;
    }
    YcoreSubTipModel *subTipModel = self.tipManager.subTipModel;
    switch (self.ttsTextType) {
            ///话术播报文本
        case YcoreRecordTTSTextTypeVoiceContent:
            subTipModel.voiceContentPlayed = YES;
            [self chouldAutoLoadFirstLink];
            [self chouldAutoStartASR];
            [self chouldAutoStartFaceCheck];
            [self chouldAutoStartIdCardRecognize];
            [self updateSubTipModelChoose];
            break;
            
            ///签名成功后的播报文本
        case YcoreRecordTTSTextTypeSignVoiceContent:
        {
            self.tipManager.subTipModel.signVoiceContentPlayed = YES;
            [self chouldAutoStartASR];
            [self updateSubTipModelChoose];
        }
            break;
            
            ///pdf播报文本
        case YcoreRecordTTSTextTypePDFVoiceContent:
            self.tipManager.subTipModel.PDFVoiceContentPlayed = YES;
            [[NSNotificationCenter defaultCenter] postNotificationName:YcoreRecordPDFVoiceContentPlayStateDidChangedNotification object:@0];
            break;
            
        default:
            break;
    }
}

- (void)asrFinishedWithResult:(YcoreRecognitionState)state keyword:(nullable NSString *)keyword errorMsg:(nullable NSString *)errorMsg {
    self.isASR = NO;
    YcoreSubTipModel *subTipModel = self.tipManager.subTipModel;
    NSArray *positiveKeywords = [subTipModel.positiveVoiceParam componentsSeparatedByString:@"|"];
    if (Ycore_SafeString(keyword) && [positiveKeywords containsObject:keyword])
        state = YcoreRecognitionStateSuccess;
    else
        state = YcoreRecognitionStateFail;
    
    subTipModel.keyword = keyword;
    subTipModel.templateContent.state = state;
    subTipModel.templateContent.errorMsg = errorMsg;
    if (state != YcoreRecognitionStateSuccess) {
        self.tipManager.subTipModel.asrFailureCount++;
    }
    [self updateSubTipModelChoose];
}

- (void)ocrFinishedWithResult:(YcoreRecognitionState)state
         recognizeTextContent:(NSString * _Nullable)recognizeTextContent {
    self.isOCR = NO;
    YcoreSubTipModel *subTipModel = self.tipManager.subTipModel;
    subTipModel.isOpenCapture = NO;
    subTipModel.templateContent.state = state;
    subTipModel.recognizeTextContent = recognizeTextContent;
    [self updateSubTipModelChoose];
}

- (void)idCardRecognizeFinishedWithResult:(YcoreRecognitionState)state
                        recognizeCardName:(NSString * _Nullable)recognizeCardName
                         recognizeCardNum:(NSString * _Nullable)recognizeCardNum
              recognizeIssuedOrganization:(NSString * _Nullable)recognizeIssuedOrganization
                        recognizeIssuedAt:(NSString * _Nullable)recognizeIssuedAt
                       recognizeExpiredAt:(NSString * _Nullable)recognizeExpiredAt
                                 errorMsg:(NSString * _Nullable)errorMsg {
    self.isIdCardRecognize = NO;
    YcoreSubTipModel *subTipModel = self.tipManager.subTipModel;
    subTipModel.isOpenCapture = NO;
    subTipModel.templateContent.state = state;
    subTipModel.templateContent.errorMsg = errorMsg;
    subTipModel.recognizeCardName = recognizeCardName;
    subTipModel.recognizeCardNum = recognizeCardNum;
    subTipModel.recognizeIssuedOrganization = recognizeIssuedOrganization;
    subTipModel.recognizeIssuedAt = recognizeIssuedAt;
    subTipModel.recognizeExpiredAt = recognizeExpiredAt;
    [self updateSubTipModelChoose];
}

- (void)sealRecognizeFinishedWithResult:(YcoreRecognitionState)state
                   recognizeSealContent:(NSString * _Nullable)recognizeSealContent {
    self.isSealRecognize = NO;
    YcoreSubTipModel *subTipModel = self.tipManager.subTipModel;
    subTipModel.isOpenCapture = NO;
    subTipModel.templateContent.state = state;
    subTipModel.recognizeSealContent = recognizeSealContent;
    [self updateSubTipModelChoose];
}

- (void)faceCehckFinishedWithResult:(YcoreRecognitionState)state errorMsg:(NSString * _Nullable)errorMsg {
    self.isFaceCheck = NO;
    YcoreSubTipModel *subTipModel = self.tipManager.subTipModel;
    subTipModel.templateContent.state = state;
    subTipModel.templateContent.errorMsg = errorMsg;
    [self updateSubTipModelChoose];
}

- (void)qrcodeRecognizeFinishedWithResult:(YcoreRecognitionState)state {
    YcoreSubTipModel *subTipModel = self.tipManager.subTipModel;
    subTipModel.templateContent.state = state;
    [self updateSubTipModelChoose];
}

- (void)faceLocationFinishedWithLocalFaceNumber:(NSInteger)localFaceNumber
                             rtcLocalFaceNumber:(NSInteger)rtcLocalFaceNumber
                            rtcDistalFaceNumber:(NSInteger)rtcDistalFaceNumber {
    YcoreSubTipModel *subTipModel = self.tipManager.subTipModel;
    NSInteger requiredLocalFaceNum = subTipModel.faceLocation.localFaceNumber;///业务员端要求的同框人脸数量
    NSInteger requiredRtcLocalFaceNumber = subTipModel.faceLocation.rtcLocalFaceNumber;///投保人端要求的同框人脸数量
    NSInteger requiredRtcDistalFaceNumber = subTipModel.faceLocation.rtcDistalFaceNumber;///被保人端要求的同框人脸数量
    
    BOOL result = NO;///检测结果
    
    switch ([YcoreRTCUserManager sharedInstance].sceneType) {
            /** 本地录制 */
        case YcoreRecordSceneType_Local:
            result = localFaceNumber >= requiredLocalFaceNum + requiredRtcLocalFaceNumber + requiredRtcDistalFaceNumber;
            break;
            
            /** 本人（即业务员）与投保人在一起 */
        case YcoreRecordSceneType_AgentAndPolicyholderAreTogether:
            result = localFaceNumber >= requiredLocalFaceNum + requiredRtcLocalFaceNumber;
            result = result && (rtcDistalFaceNumber >= requiredRtcDistalFaceNumber);
            break;
            
            /** 本人（即业务员）与被保人在一起 */
        case YcoreRecordSceneType_AgentAndInsuredAreTogether:
            result = localFaceNumber >= requiredLocalFaceNum + requiredRtcDistalFaceNumber;
            result = result && (rtcLocalFaceNumber >= requiredRtcLocalFaceNumber);
            break;
            
            /** 投保人与被保人在一起（或为同一人） */
        case YcoreRecordSceneType_PolicyholderAndInsuredAreTogether:
            result = localFaceNumber >= requiredLocalFaceNum;
            result = result && (rtcLocalFaceNumber >= requiredRtcLocalFaceNumber + requiredRtcDistalFaceNumber);
            break;
            
            /** 三者均不在一起  */
        case YcoreRecordSceneType_AllNotTogether:
            result = localFaceNumber >= requiredLocalFaceNum;
            result = result && (rtcLocalFaceNumber >= requiredRtcLocalFaceNumber);
            result = result && (rtcDistalFaceNumber >= requiredRtcDistalFaceNumber);
            break;
            
        default:
            break;
    }
    
    ///在整个节点录制过程中，出现一次满足要求的就要标记为整个节点人脸检测成功
    if (subTipModel.faceLocation.state != YcoreRecognitionStateSuccess) {
        subTipModel.faceLocation.state = result ? YcoreRecognitionStateSuccess : YcoreRecognitionStateFail;
    }
}

/** 重录 */
- (void)rerecordSubTipAtTipIndex:(NSInteger)index subTipIndex:(NSInteger)subTipIndex {
    if (!self.isStartRecord) return;
    
    self.isRerecord = YES;
    YcoreSubTipModel *subTipModel = [self.tipManager getSubTipModelAtTipIndex:index subTipIndex:subTipIndex];
    _rerecordTipIndex = index;
    _rerecordSubTipIndex = subTipIndex;
    ///缓存重录之前的信息
    _rerecordTipDic = [subTipModel yy_modelToJSONObject];
    ///重置该环节话术的录制、识别相关的参数
    [self.tipManager resetSubTipModel:subTipModel];
    ///选中准备重录的节点
    [self.tipManager selectedTipAtIndex:index subTipAtIndex:subTipIndex];
    [self doCurrentTipAction];
    if (self.reloadCurrentNodeViewBlock) self.reloadCurrentNodeViewBlock();
}

/** 选中某一节点 */
- (BOOL)selectNodeAtIndex:(NSInteger)index {
    ///如果是重录，不允许选择节点进行跳转
    if (self.isRerecord) {
        return NO;
    }
    BOOL chouldSelect = [self.tipManager chouldSelectedTipAtIndex:index subTipAtIndex:0];
    if (chouldSelect) {
        if (index < self.tipManager.currentTipIndex) {
            chouldSelect = YES;
        }
        else {
            for (NSInteger i = self.tipManager.currentTipIndex; i < index; i++) {
                BOOL isCompleted = NO;
                YcoreTipModel *tipModel = [self.tipManager getTipModelAtIndex:i];
                if (tipModel) {
                    isCompleted = [self.tipManager isCompletedOfTipModel:tipModel];
                }
                chouldSelect = isCompleted;
                if (!chouldSelect) break;
                
            }
        }
    }
    
    if (chouldSelect) {
        chouldSelect = [self.tipManager chouldSelectedTipAtIndex:index subTipAtIndex:0];
        if (chouldSelect) {
            [self.tipManager selectedTipAtIndex:index subTipAtIndex:0];
            if (self.reloadCurrentNodeViewBlock) self.reloadCurrentNodeViewBlock();
        }
        
    }
    return chouldSelect;
}

- (void)doCurrentTipAction {
    if (!self.isStartRecord) {
        return;
    }
    
    [self.sendMessageList removeAllObjects];
    [self chouldAutoStartTTS];
    [self chouldAutoLoadFirstLink];
    [self chouldAutoStartASR];
    [self chouldAutoStartFaceCheck];
    [self chouldAutoStartIdCardRecognize];
    [self chouldAutoStartSealRecognize];
    [self chouldStartFaceLocation];
    [self chouldAutoStartOCR];
    [self sendMessageWithType:YcoreIMMessageType_speech_show];
}

- (void)skipCurrentTip {
    self.isSkiping = YES;
    YcoreSubTipModel *subTipModel = self.tipManager.subTipModel;
    subTipModel.voiceContentPlayed = YES;
    subTipModel.signVoiceContentPlayed = YES;
    subTipModel.speechContentChoosed = YES;
    subTipModel.signSpeechContentChoosed = YES;
    if (subTipModel.templateContent.state == YcoreRecognitionStateNull) {
        subTipModel.templateContent.state = YcoreRecognitionStateFail;
    }
}

- (void)backAction {
    self.isSkiping = NO;
    [self.sendMessageList removeAllObjects];
    if (self.isRerecord) {
        self.isRerecord = NO;
        [self cancelRerecord];
        [self stopFaceLocation];
        
        if (self.cancelRerecordBlock) self.cancelRerecordBlock();
    }
    else if (![self.tipManager chouldBackAction]) {
        ///取消录制
        if (self.cancelRecordBlock) self.cancelRecordBlock();
    }
    else if (!self.isBack) {
        self.isBack = YES;
        [self stopCurrentTip:YES];
        if (self.reloadCurrentNodeViewBlock) self.reloadCurrentNodeViewBlock();
        self.isBack = NO;
        [self sendMessageWithType:YcoreIMMessageType_speech_show];
        
        YcoreSubTipModel *subTipModel = self.tipManager.subTipModel;
        YcLogInfo(@"%@ %@: %@ [%@]%@", NSStringFromClass([self class]), NSStringFromSelector(_cmd), subTipModel.groupInfo, subTipModel.templateDesc, subTipModel.subTitle);
    }
}

- (void)nextAction {
    self.isSkiping = NO;
    [self.sendMessageList removeAllObjects];
    ///重录时
    if (self.isRerecord) {
        self.isRerecord = NO;
        [self stopFaceLocation];
        [self saveSubTipRecordInfo];
        
        [self finishRerecord];
        if (self.finishRerecordBlock) self.finishRerecordBlock();
    }
    ///话术内容的录制结束
    else if (![self.tipManager chouldNextAction]) {
        [self stopFaceLocation];
        [self saveSubTipRecordInfo];
        self.isAllTipRecorded = YES;
        if (self.lastNextActionBlock) self.lastNextActionBlock();
    }
    else if (!self.isNext) {
        self.isNext = YES;
        [self stopCurrentTip:NO];
        //这个类型需要从接口获取播报类容
        if (self.tipManager.subTipModel.templateType == YcoreTipTemplateTypeText_IsUrl) {
            __weak typeof (self)wSelf = self;
            [self refreshTemplateContentFromNet:^{
                [wSelf nextAgain];
            }];
        }else {
            [self nextAgain];
        }
    }
}

- (void)nextAgain {
    [self doCurrentTipAction];
    if (self.reloadCurrentNodeViewBlock) self.reloadCurrentNodeViewBlock();
    self.isNext = NO;
    
    YcoreSubTipModel *subTipModel = self.tipManager.subTipModel;
    YcLogInfo(@"%@ %@: %@ [%@]%@", NSStringFromClass([self class]), NSStringFromSelector(_cmd), subTipModel.groupInfo, subTipModel.templateDesc, subTipModel.subTitle);
}

- (BOOL)voiceContentPlayed {
    return self.tipManager.subTipModel.voiceContentPlayed;
}

- (BOOL)isTTSOfPDFVoiceContent {
    return self.ttsTextType == YcoreRecordTTSTextTypePDFVoiceContent && self.isTTS;
}

- (BOOL)isFaceLocation {
    return _isFaceLocation;
}

- (BOOL)isCurrentSubTipModel:(YcoreSubTipModel *)subTipModel {
    return [self.tipManager.subTipModel isEqual:subTipModel];
}

- (BOOL)willCancelRecordIfToDoBackAction {
    BOOL result = (!self.isRerecord && ![self.tipManager chouldBackAction]);
    return result;
}

- (BOOL)isAllRemoteEnterRoom {
    __block BOOL res = YES;
    [[YcoreRTCUserManager sharedInstance].userList enumerateObjectsUsingBlock:^(YcoreRTCUserModel * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        if (!obj.isEnterRoom) {
            res = NO;
            *stop = YES;
        }
    }];
    return res;
}

- (void)deleteCache {
    [YcoreCacheUtil deleteAllCache];
}

#pragma mark -------------------- Http (数据请求)
- (void)getImageFileWithCompletion:(void (^)(YCOBaseError * _Nullable))completion {
    Ycore_WeakSelf(self)
    [[YCOHttpManager sharedInstance] downloadFileWithUrl:self.linkModel.fileCode success:^(NSString * _Nonnull filePath) {
        
        weakself.tipManager.subTipModel.agentLicenseImage = [UIImage imageWithContentsOfFile:filePath];
        weakself.tipManager.subTipModel.agentLicenseImageUrl = self.linkModel.fileCode;
        [weakself sendMessageWithType:YcoreIMMessageType_card_show];
        if (completion) completion(nil);
        
    } failure:^(YCOBaseError * _Nonnull error) {
        YCOBaseError *err = [[YCOBaseError alloc] initWithErrorType:YcoreBaseErrorType_Null localizedDesc:[NSString stringWithFormat:@"下载%@失败：%@", weakself.linkModel.fileName, error.localizedDescription]];
        if (completion) completion(err);
    }];
}

- (void)getAgentLicenseWithCompletion:(void (^)(YCOBaseError * _Nullable))completion {
    Ycore_WeakSelf(self)
    [[YCOHttpManager sharedInstance] getAgentLicenseWithSuccess:^(UIImage * _Nonnull image, NSString * _Nonnull downloadUrl) {
        weakself.tipManager.subTipModel.agentLicenseImage = image;
        weakself.tipManager.subTipModel.agentLicenseImageUrl = downloadUrl;
        [weakself sendMessageWithType:YcoreIMMessageType_card_show];
        if (completion) completion(nil);
    } failure:^(YCOBaseError * _Nonnull error) {
        
        YCOBaseError *err = nil;
        if (weakself.tipManager.subTipModel.agentLicenseImage == nil) {
            err = [[YCOBaseError alloc] initWithErrorType:YcoreBaseErrorType_Http_GetAgentImageError];
        }
        if (completion) completion(err);
    }];
    
}

- (void)getPDFFileWithCompletion:(void (^)(YCOBaseError * _Nullable))completion {
    
    Ycore_WeakSelf(self)
    __block YCOBaseError *err = nil;
    dispatch_group_t group = dispatch_group_create();
    
    // 获取pdf文件
    dispatch_group_enter(group);
    dispatch_group_async(group, dispatch_get_global_queue(0, 0), ^{
        [weakself yc_getPDFFileWithCompletion:^(YCOBaseError * _Nullable error) {
            if (error && !err) err = error;
            dispatch_group_leave(group);
        }];
    });
    
    if ([self.linkModel shouldBroadcast]) {
        // 获取pdf话术播报内容
        dispatch_group_enter(group);
        dispatch_group_async(group, dispatch_get_global_queue(0, 0), ^{
            [weakself yc_getPDFVoiceContentWithCompletion:^(YCOBaseError * _Nullable error) {
                if (error && !err) err = error;
                dispatch_group_leave(group);
            }];
        });
    }
    
    //    // 获取pdf同屏互动H5地址
    //    dispatch_group_enter(group);
    //    dispatch_group_async(group, dispatch_get_global_queue(0, 0), ^{
    //        [weakself yc_getSyncScreenUrlWithType:YcoreSyncSreenH5Type_PDF completion:^(YCOBaseError * _Nullable error) {
    //            if (error && !err) err = error;
    //            dispatch_group_leave(group);
    //        }];
    //    });
    
    dispatch_group_notify(group, dispatch_get_main_queue(), ^{
        
        if (!err)
            [weakself sendMessageWithType:YcoreIMMessageType_clause_reading];
        
        if (completion) completion(err);
    });
    
}

- (void)yc_getPDFFileWithCompletion:(void (^)(YCOBaseError * _Nullable))completion {
    Ycore_WeakSelf(self)
    [[YCOHttpManager sharedInstance] getPdfFileWithObjectId:self.linkModel.fileCode success:^(NSString * _Nonnull pdfDownloadUrl) {
        YcoreSubTipModel *subTipModel = weakself.tipManager.subTipModel;
        subTipModel.pdfDownloadUrl = pdfDownloadUrl;
        if (completion) completion(nil);
    } failure:^(YCOBaseError * _Nonnull error) {
        if (completion) completion(error);
    }];
}

- (void)yc_getPDFVoiceContentWithCompletion:(void (^)(YCOBaseError * _Nullable))completion {
    Ycore_WeakSelf(self)
    [[YCOHttpManager sharedInstance] getVoiceContentOfPDFWithObjectId:self.linkModel.fileCode success:^(NSString * _Nonnull text) {
        weakself.tipManager.subTipModel.PDFVoiceContent = text;
        if (completion) completion(nil);
    } failure:completion];
}

/** 获取同屏互动h5的地址 */
- (void)yc_getSyncScreenUrlWithType:(YcoreSyncSreenH5Type)type completion:(void (^)(YCOBaseError * _Nullable))completion {
    
    //判断是否需要同屏：只有远端签字才需要同屏；1.本地录制；2.远程录制本地签字。这两种情况不需要同屏。
    BOOL syncScreen = ![self isRecognizeLocal];
    
    Ycore_WeakSelf(self)
    [[YCOHttpManager sharedInstance] getSyncScreenH5UrlWithType:type syncScreen:syncScreen insuranceNo:self.transaction.businessKey success:^(NSDictionary * _Nonnull responseObject) {
        NSDictionary *content = responseObject[YcoreResponseContentKey];
        if (Ycore_ValidDictionary(content)) {
            weakself.tipManager.subTipModel.agent_syncScreenUrl = content[@"agentUrl"];
            weakself.tipManager.subTipModel.remote_syncScreenUrl = content[@"clientUrl"];
        }
        if (completion) completion(nil);
    } failure:completion];
}

/** 获取签字H5地址 */
- (void)getSignH5UrlWithCompletion:(void (^)(YCOBaseError * _Nullable))completion {
    
    // 先获取签字同屏互动H5的地址
    self.loadingAlertMessageBlock(@"获取签字地址中...");
    Ycore_WeakSelf(self)
    [self yc_getSyncScreenUrlWithType:YcoreSyncSreenH5Type_Sign completion:^(YCOBaseError * _Nullable error) {
        weakself.dismissAlertMessageBlock();
        if (error)
            weakself.alertMessageBlock(error.localizedDescription);
        else
        {
            // 远端签字
            if (![weakself isRecognizeLocal]) {
                [weakself sendMessageWithType:YcoreIMMessageType_sign];
                if (weakself.alertMessageBlock) weakself.alertMessageBlock(@"请等待签字完成");
            }
            
            weakself.popViewContentType = YcoreRecordPopContentTypeCASign;
            [weakself reloadTipPopView];
            [weakself snapShot];
        }
        
        if (completion) completion(error);
    }];
    
}

/** 获取抄录H5地址 */
- (void)getSignCopyH5UrlWithCompletion:(void (^)(YCOBaseError * _Nullable))completion {
    
    // 先获取签字同屏互动H5的地址
    self.loadingAlertMessageBlock(@"获取抄录地址中...");
    Ycore_WeakSelf(self)
    [self yc_getSyncScreenUrlWithType:YcoreSyncSreenH5Type_Sign completion:^(YCOBaseError * _Nullable error) {
        weakself.dismissAlertMessageBlock();
        if (error)
            weakself.alertMessageBlock(error.localizedDescription);
        else
        {
            
            if (![weakself isRecognizeLocal]) {
                [weakself sendMessageWithType:YcoreIMMessageType_AuthorizationAndDeclaration_start];
            }
            
            [weakself reloadTipPopView];
        }
        
        if (completion) completion(error);
    }];
    
}

- (void)getSignQrcodeWithCompletion:(void (^)(NSAttributedString * _Nullable, NSTimeInterval, UIImage * _Nullable, YCOBaseError * _Nullable))completion {
    NSString *signWebUrl = [self getSyncScreenUrlWithType:YcoreSyncSreenH5Type_Sign];
    ///生成二维码
    Ycore_WeakSelf(self)
    [HMScanner qrImageWithString:signWebUrl avatar:nil completion:^(UIImage *image) {
        ///提示语
        NSAttributedString *remark = [weakself getRemarkOfSignQrcode];
        ///距离失效的时间间隔
        NSTimeInterval expireInterval = 5*60;
        if (completion) {
            YCOBaseError *error = nil;
            if (!image) {
                error = [[YCOBaseError alloc] initWithErrorType:YcoreBaseErrorType_Http_GetSignQrcodeError];
                
            }
            completion(remark, expireInterval, image, error);
        }
    }];
}

- (void)getSignImageWithCompletion:(void (^)(YCOBaseError * _Nullable))completion {
    Ycore_WeakSelf(self)
    YcoreSubTipModel *subTipModel = self.tipManager.subTipModel;
    [[YCOHttpManager sharedInstance] checkSignWithObjectId:subTipModel.signObjectId success:^(UIImage * _Nonnull image, NSString * _Nonnull downloadUrl) {
        subTipModel.signImage = image;
        subTipModel.signImageUrl = downloadUrl;
        [weakself updateSubTipModelChoose];
        [weakself reLoadSignImage];
        if (completion) completion(nil);
    } failure:completion];
}

- (void)uploadSignImageWithCompletion:(void (^)(YCOBaseError * _Nullable))completion {
    
}

- (void)detectIdCardOfSubTipModel:(YcoreSubTipModel *)subTipModel image:(UIImage *)image completion:(void (^)(YCOBaseError * _Nullable))completion {
    [self snapshotHandler:image];
    
    Ycore_WeakSelf(self)
    YcLogInfo(@"+++++++ recognize start  身份证识别");
    [[YCOHttpManager sharedInstance] detectIdCardWithImageBase64Str:[image yc_base64String] cardSide:subTipModel.templateContent.cardSide success:^(NSString * _Nonnull cardName, NSString * _Nonnull cardNo, NSString * _Nonnull issuedOrganization, NSString * _Nonnull issuedAt, NSString * _Nonnull expiredAt) {
        if ([weakself.tipManager.subTipModel isEqual:subTipModel]) {
            BOOL result  = YES;
            if ([subTipModel isFrontOfIdCardRecognize]) {
                result = [cardNo isEqualToString:subTipModel.templateContent.cardId] && [cardName isEqualToString:subTipModel.templateContent.cardName];
            }
            YcoreRecognitionState state = result ? YcoreRecognitionStateSuccess : YcoreRecognitionStateFail;
            [weakself idCardRecognizeFinishedWithResult:state recognizeCardName:cardName recognizeCardNum:cardNo recognizeIssuedOrganization:issuedOrganization recognizeIssuedAt:issuedAt recognizeExpiredAt:expiredAt errorMsg:nil];
            if (completion) completion(result ? nil : [[YCOBaseError alloc] initWithErrorType:YcoreBaseErrorType_Null localizedDesc:@"结果不匹配"]);
            YcLogInfo(@"+++++++ recognize start  身份证识别成功 param = %@,%@ cardname == %@, cardno = %@", subTipModel.templateContent.cardName, subTipModel.templateContent.cardId, cardName, cardNo);
        }
        
    } failure:^(YCOBaseError * _Nonnull error) {
        YcLogError(@"+++++++ recognize start  身份证识别失败 error = %@", error);
        if ([weakself.tipManager.subTipModel isEqual:subTipModel]) {
            [weakself idCardRecognizeFinishedWithResult:YcoreRecognitionStateFail recognizeCardName:nil recognizeCardNum:nil recognizeIssuedOrganization:nil recognizeIssuedAt:nil recognizeExpiredAt:nil errorMsg:error.localizedDescription];
            if (completion) completion(error);
        }
    }];
    
    [self snapshotHandler:image];
}

- (void)detectSealOfSubTipModel:(YcoreSubTipModel *)subTipModel image:(UIImage *)image completion:(void (^)(YCOBaseError * _Nullable))completion {
    [self snapshotHandler:image];
    
    Ycore_WeakSelf(self)
    YcLogInfo(@"+++++++ recognize start  印章识别");
    [[YCOHttpManager sharedInstance] detectSealWithImageBase64Str:[image yc_base64String] success:^(NSString * _Nonnull sealContent) {
        if ([weakself.tipManager.subTipModel isEqual:subTipModel]) {
            BOOL result  = [sealContent containsString:subTipModel.templateContent.sealContent];
            YcoreRecognitionState state = result ? YcoreRecognitionStateSuccess : YcoreRecognitionStateFail;
            [weakself sealRecognizeFinishedWithResult:state recognizeSealContent:sealContent];
            if (completion) completion(nil);
            YcLogInfo(@"+++++++ recognize start  印章识别成功 param = %@", subTipModel.templateContent.sealContent);
        }
        
    } failure:^(YCOBaseError * _Nonnull error) {
        YcLogError(@"+++++++ recognize start  印章识别失败 error = %@", error);
        if ([weakself.tipManager.subTipModel isEqual:subTipModel]) {
            [weakself chouldAutoStartSealRecognize];
        }
    }];
}

- (void)detectTextOfSubTipModel:(YcoreSubTipModel *)subTipModel image:(UIImage *)image completion:(void (^)(YCOBaseError * _Nullable))completion {
    [self snapshotHandler:image];
    
    Ycore_WeakSelf(self)
    YcLogInfo(@"+++++++ recognize start  文字识别");
    [[YCOHttpManager sharedInstance] detectTextWithImageBase64Str:[image yc_base64String] success:^(NSString * _Nonnull textContent) {
        if ([weakself.tipManager.subTipModel isEqual:subTipModel]) {
            BOOL result  = [textContent containsString:subTipModel.templateContent.textContent];
            YcoreRecognitionState state = result ? YcoreRecognitionStateSuccess : YcoreRecognitionStateFail;
            [weakself ocrFinishedWithResult:state recognizeTextContent:textContent];
            if (completion) completion(nil);
            YcLogInfo(@"+++++++ recognize start  文字识别成功 param = %@", subTipModel.templateContent.sealContent);
        }
        
    } failure:^(YCOBaseError * _Nonnull error) {
        YcLogError(@"+++++++ recognize start  文字识别失败 error = %@", error);
        if ([weakself.tipManager.subTipModel isEqual:subTipModel]) {
            [weakself chouldAutoStartOCR];
        }
    }];
}

- (void)checkFaceOfSubTipModel:(YcoreSubTipModel *)subTipModel image:(UIImage *)image completion:(void (^)(YCOBaseError * _Nullable))completion {
    [self snapshotHandler:image];
    
    Ycore_WeakSelf(self)
    NSString *image64Str = [image yc_base64String];
    subTipModel.faceImageBase64String = image64Str;
    subTipModel.captureState = YcoreRecognitionStateSuccess;
    [[YCOHttpManager sharedInstance] checkFaceWithImageBase64Str:image64Str idCardNo:subTipModel.templateContent.cardId idCardName:subTipModel.templateContent.cardName success:^(NSDictionary * _Nonnull responseObject) {
        
        if ([self.tipManager.subTipModel isEqual:subTipModel]) {
            NSString *msg = nil;
            BOOL isPass = [responseObject[YcoreResponseContentKey] boolValue];
            msg = isPass ? nil : @"人脸验证未通过";
            
            if (completion) completion(msg ? [[YCOBaseError alloc] initWithErrorType:YcoreBaseErrorType_Null localizedDesc:msg] : nil);
        }
        
    } failure:^(YCOBaseError * _Nonnull error) {
        if ([weakself.tipManager.subTipModel isEqual:subTipModel]) {
            if (completion) completion(error);
        }
    }];
}

#pragma mark -------------------- IM(消息)

- (void)configIMWithSDKAppID:(NSString *)SDKAppID
                      userId:(NSString *)userId
                     suerSig:(NSString *)userSig
                  completion:(YcoreIMBlock)completion {
    [self.imManager configIMWithSDKAppID:SDKAppID userId:userId suerSig:userSig completion:completion];
}

- (void)sendMessageWithType:(YcoreIMMessageType)messageType {
    if (!self.isRTC) {
        return;
    }
    
    YcoreIMSendMessage *message = nil;
    YcoreSubTipModel *subTipModel = self.tipManager.subTipModel;
    switch (messageType) {
            /** 语音识别开始 */
        case YcoreIMMessageType_asr_start:
        {
            YcoreIMASRMessage *mes = [[YcoreIMASRMessage alloc] init];
            [mes setSpeechText:subTipModel.positiveVoiceParam];
            [mes setNotSpeechText:subTipModel.negativeVoiceParam];
            message = mes;
        }
            break;
            /** 语音识别结束 */
        case YcoreIMMessageType_asr_end:
        {
            YcoreIMASREndMessage *mes = [[YcoreIMASREndMessage alloc] init];
            [mes setSpeechResult:subTipModel.templateContent.state == YcoreRecognitionStateSuccess];
            message = mes;
        }
            break;
            
            /** 签名 */
        case YcoreIMMessageType_sign:
        {
            YcoreIMSignMessage *mes = [[YcoreIMSignMessage alloc] init];
            [mes setUrl:[self getSyncScreenUrlWithType:YcoreSyncSreenH5Type_Sign isRemote:YES]];
            NSString *phoneNumber = [self wanaPhone];
            NSString *insuranceNo = [YcoreTransactionDAO getInsuranceNo:self.transactionId];
            NSString *isGedai = [self wanaIsGedai];
            [mes setIsGedai:isGedai];
            [mes setphoneNumber:phoneNumber];
            [mes setInsuranceNo:insuranceNo];
            message = mes;
        }
            break;
            /** 截图 */
        case YcoreIMMessageType_snapshot:
        {
            YcoreIMSnapshotMessage *mes = [[YcoreIMSnapshotMessage alloc] init];
            [mes setActionType:subTipModel.templateType];
            if ([subTipModel shouldIdCardRecognize])
                [mes setIsFront:[subTipModel isFrontOfIdCardRecognize]];
            message = mes;
        }
            break;
            /** 阅读条款 */
        case YcoreIMMessageType_clause_reading:
        {
            YcoreIMClauseReadingMessage *mes = [[YcoreIMClauseReadingMessage alloc] init];
            [mes setUrl:[self getSyncScreenUrlWithType:YcoreSyncSreenH5Type_PDF isRemote:YES]];
            if (self.linkModel.cutdown > 0) [mes setCutdown:self.linkModel.cutdown];
            message = mes;
        }
            break;
            /** 证件展示 */
        case YcoreIMMessageType_card_show:
        {
            YcoreIMCardShowMessage *mes = [[YcoreIMCardShowMessage alloc] init];
            [mes setCardPath:subTipModel.agentLicenseImageUrl];
            message = mes;
        }
            break;
            /** 话术展示 */
        case YcoreIMMessageType_speech_show:
        {
            YcoreIMSpeechShowMessage *mes = [[YcoreIMSpeechShowMessage alloc] init];
            [mes setBusinessTitle:self.tipManager.tipModel.mainTitle];
            [mes setSpeechTitle:subTipModel.subTitle];
            [mes setSpeechContent:subTipModel.templateContent.speechContent];
            [mes setShouldReset:YES];
            message = mes;
        }
            break;
            /** 推屏 */
        case YcoreIMMessageType_push_screen:
        {
            YcoreIMPushScreenMessage *mes = [[YcoreIMPushScreenMessage alloc] init];
            message = mes;
        }
            break;
            /** 推屏结束 */
        case YcoreIMMessageType_push_screen_end:
        {
            YcoreIMPushScreenEndMessage *mes = [[YcoreIMPushScreenEndMessage alloc] init];
            message = mes;
        }
            break;
            
            /** 阅读条款-翻页（由本地发送） */
        case YcoreIMMessageType_clause_reading_turn_page_local:
        {
            YcoreIMLocalClauseReadingTurnPageMessage *mes = [[YcoreIMLocalClauseReadingTurnPageMessage alloc] init];
            [mes setCurrentPage:subTipModel.currentPage];
            message = mes;
        }
            break;
            /** 定位 */
        case YcoreIMMessageType_location:
        {
            YcoreIMLocationMessage *mes = [[YcoreIMLocationMessage alloc] init];
            YcoreRTCUserModel *localUser = [[YcoreRTCUserManager sharedInstance] getLocalUser];
            [mes setAddress:localUser.preview.locationAddress];
            message = mes;
        }
            break;
            /** 图片展示并语音识别开始 */
        case YcoreIMMessageType_image_asr_start:
        {
            YcoreIMImageAndASRMessage *mes = [[YcoreIMImageAndASRMessage alloc] init];
            [mes setImageUrl:subTipModel.signImageUrl];
            [mes setSpeechText:subTipModel.templateContent.voiceParam];
            message = mes;
        }
            break;
            /** 图片展示并语音识别结束 */
        case YcoreIMMessageType_image_asr_end:
        {
            YcoreIMImageAndASREndMessage *mes = [[YcoreIMImageAndASREndMessage alloc] init];
            [mes setSpeechResult:subTipModel.templateContent.state == YcoreRecognitionStateSuccess];
            message = mes;
        }
            break;
            /** 授权声明开始 */
        case YcoreIMMessageType_AuthorizationAndDeclaration_start:
        {
            YcoreIMAuthorizationAndDeclarationMessage *mes = [[YcoreIMAuthorizationAndDeclarationMessage alloc] init];
            [mes setUrl:[self getSyncScreenUrlWithType:YcoreSyncSreenH5Type_Copy isRemote:YES]];
            message = mes;
        }
            break;
            
        default:
            break;
    }
    
    [message setGroupInfo:subTipModel.groupInfo];
    
    Ycore_WeakSelf(self)
    
    ///定位地址、话术展示消息，发送给所有远端用户
    if (message.type == YcoreIMMessageType_location ||
        message.type == YcoreIMMessageType_speech_show || !Ycore_ValidString(subTipModel.templateContent.executeRole)) {
        [[YcoreRTCUserManager sharedInstance].userList enumerateObjectsUsingBlock:^(YcoreRTCUserModel * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
            if (obj.isRemote) {
                YcoreIMSendMessage *msg = [message yy_modelCopy];
                msg.toUserId = obj.userId;
                [weakself sendMessage:msg];
            }
        }];
    }
    ///动作执行消息，只需发个执行角色
    else {
        YcoreRTCUserModel *user = [self excuteUser];
        message.toUserId = user.userId;
        [self sendMessage:message];
    }
}

- (void)resendMessageToUserId:(NSString *)userId {
    NSString *prefix = [userId componentsSeparatedByString:@"_"].firstObject;
    Ycore_WeakSelf(self)
    [[self.sendMessageList copy] enumerateObjectsUsingBlock:^(YcoreIMSendMessage * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        if ([obj.toUserId hasPrefix:prefix]) {
            obj.toUserId = userId;
            if ([obj isKindOfClass:[YcoreIMSpeechShowMessage class]]) {
                YcoreIMSpeechShowMessage *mes = (YcoreIMSpeechShowMessage *)obj;
                [mes setShouldReset:NO];
            }
            [weakself sendMessage:obj];
        }
    }];
}

#pragma mark -------------------- 录制产生的快照信息
- (void)snapshotHandler:(UIImage *)image {
    YcoreSubTipModel *subTipModel = self.tipManager.subTipModel;
    [self addSnapshotWithFileName:[NSString stringWithFormat:@"%@-%@", subTipModel.templateDesc, subTipModel.templateContent.executeName] type:YcoreRecordSnapshotFileType_photo fileId:[YcoreStringUtil uuidStr] snapshotImage:image];
}

- (NSString *)getAllSnapshotInfoJsonString {
    NSMutableArray *allList = [NSMutableArray arrayWithArray:self.snapShotFileList];
    [self.snapShotFileList enumerateObjectsUsingBlock:^(YcoreRecordSnapShotInfoModel *  _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        
        NSMutableArray *list = [NSMutableArray arrayWithArray:obj.fileList];
        [obj.fileList enumerateObjectsUsingBlock:^(YcoreRecordSnapShotFileModel * _Nonnull file, NSUInteger idx1, BOOL * _Nonnull stop1) {
            if (!file.isUploaded)
                [list removeObject:file];
        }];
        obj.fileList = [list copy];
        
        if (!Ycore_ValidArray(obj.fileList))
            [allList removeObject:obj];
        
    }];
    
    self.snapShotFileList = allList;
    return [self.snapShotFileList yy_modelToJSONString];
}

#pragma mark -------------------- 异常中断
- (BOOL)chouldSaveVideoInfoWhenRecordIsInterrputed {
    ///必须有已完成的话术节点，才可保存当前进度。如果一个节点也未完成，也无需保存进度，用户可以下次删除重录。
    return Ycore_ValidArray(self.recordTimeList);
}

- (void)startBackgroundTask {
    
    [self stopBackgroundTaskIfNeed];
    
    Ycore_WeakSelf(self)
    self.backgroundTask = [[UIApplication sharedApplication] beginBackgroundTaskWithExpirationHandler:^{
        [weakself stopBackgroundTaskIfNeed];
    }];
}

- (void)stopBackgroundTaskIfNeed {
    if (self.backgroundTask != UIBackgroundTaskInvalid) {
        [[UIApplication sharedApplication] endBackgroundTask:self.backgroundTask];
        self.backgroundTask = UIBackgroundTaskInvalid;
    }
}



#pragma mark —---------------------------------------------- Private
//刷新话术类容
- (void)refreshTemplateContentFromNet:(void (^)(void))completion {
        [self getSpeechContent:self.tipManager.subTipModel.templateContent.riskUrl completion:^(NSString *speechContent) {
            self.tipManager.subTipModel.templateContent.speechContent = speechContent;
            self.tipManager.subTipModel.templateContent.voiceContent = speechContent;
            completion();
        }];
}
#pragma mark -------------------- viewModel（页面模型）



- (YcoreRecordTipListBaseSectionHeaderViewModel *)getListViewSectionModelWithType:(YcoreTipTemplateType)type {
    YcoreRecordTipListBaseSectionHeaderViewModel *sectionModel = nil;
    YcoreSubTipModel *subTipModel = self.tipManager.subTipModel;
    NSMutableArray *cellModels = [NSMutableArray array];
    switch (type) {
        case YcoreTipTemplateTypeText:///纯文本
        case YcoreTipTemplateTypeText_PDF:///纯文本+pdf
        case YcoreTipTemplateTypeText_AgentLicense:///纯文本+执业证展示
        case YcoreTipTemplateTypeText_RiskAssessment:///纯文本+风险评估
        case YcoreTipTemplateTypeText_AuthorizationAndDeclaration:///纯文本+授权声明
        {
            YcoreRecordTipListTextSectionHeaderViewModel *model = [[YcoreRecordTipListTextSectionHeaderViewModel alloc] init];
            model.text = subTipModel.subTitle;
            model.tagText = subTipModel.templateDesc;
            ///文本
            [cellModels addObject:[self getCellModelOfTipText]];
            
            sectionModel = model;
        }
            break;
            
        case YcoreTipTemplateTypeText_PDF_Sign:///纯文本+pdf+签字
        {
            YcoreRecordTipListTextSectionHeaderViewModel *model = [[YcoreRecordTipListTextSectionHeaderViewModel alloc] init];
            model.text = subTipModel.subTitle;
            model.tagText = subTipModel.templateDesc;
            ///文本
            [cellModels addObject:[self getCellModelOfTipText]];
            
            ///签字
            if ([subTipModel isPDFBrowsed]) {
                if ([self getCellModelOfQrcodeSign]) {
                    [cellModels addObject:[self getCellModelOfQrcodeSign]];
                }
                if ([self getCellModelOfBoardSign]) {
                    [cellModels addObject:[self getCellModelOfBoardSign]];
                }
            }
            
            sectionModel = model;
        }
            break;
            
        case YcoreTipTemplateTypeText_ASR://纯文本+语音识别
        case YcoreTipTemplateTypeText_PDF_ASR:///纯文本+pdf+语音识别
        case YcoreTipTemplateTypeText_IsUrl:///纯文本+语音识别
        {
            YcoreRecordTipListTextSectionHeaderViewModel *model = [[YcoreRecordTipListTextSectionHeaderViewModel alloc] init];
            model.text = subTipModel.subTitle;
            model.tagText = subTipModel.templateDesc;
            ///文本
            [cellModels addObject:[self getCellModelOfTipText]];
            
            ///语音识别
            YcoreRecordSpeechRecognitionCollectionViewCellModel *asrCellModel = [self getCellModelOfASR];
            if ([self.tipManager isVoiceContentPlayed] && asrCellModel) {
                [cellModels addObject:asrCellModel];
                if (type == YcoreTipTemplateTypeText_PDF_ASR && ![subTipModel isPDFBrowsed]) {
                    [cellModels removeObject:asrCellModel];
                }
            }
            sectionModel = model;
        }
            break;
        case YcoreTipTemplateTypeText_Sign:///纯文本+签字
        {
            YcoreRecordTipListSignSectionHeaderViewModel *model = [[YcoreRecordTipListSignSectionHeaderViewModel alloc] init];
            model.text = subTipModel.subTitle;
            model.tagText = subTipModel.templateDesc;
            
            ///文本
            [cellModels addObject:[self getCellModelOfTipText]];
            
            ///签字
            if ([self.tipManager isVoiceContentPlayed]) {
                if ([self getCellModelOfQrcodeSign]) {
                    [cellModels addObject:[self getCellModelOfQrcodeSign]];
                }
                if ([self getCellModelOfBoardSign]) {
                    [cellModels addObject:[self getCellModelOfBoardSign]];
                }
            }
            sectionModel = model;
        }
            break;
        case YcoreTipTemplateTypeText_Sign_ASR:///纯文本+签字+语音识别
        {
            YcoreRecordTipListTextSectionHeaderViewModel *model = [[YcoreRecordTipListTextSectionHeaderViewModel alloc] init];
            model.text = subTipModel.subTitle;
            model.tagText = subTipModel.templateDesc;
            ///文本
            [cellModels addObject:[self getCellModelOfTipText]];
            
            ///签字
            if ([self.tipManager isVoiceContentPlayed]) {
                if ([self getCellModelOfQrcodeSign]) {
                    [cellModels addObject:[self getCellModelOfQrcodeSign]];
                }
                if ([self getCellModelOfBoardSign]) {
                    [cellModels addObject:[self getCellModelOfBoardSign]];
                }
            }
            
            ///签字成功后的播报文本
            if ([self.tipManager isSigned] && [self getCellModelOfASRTextAfterSign]) {
                [cellModels addObject:[self getCellModelOfASRTextAfterSign]];
            }
            ///语音识别
            if ([self.tipManager isSignVoiceContentPlayed] && [self getCellModelOfASR]) {
                [cellModels addObject:[self getCellModelOfASR]];
            }
            sectionModel = model;
        }
            break;
        case YcoreTipTemplateTypeText_PDF_RiskMarkCopySign:///纯文本+风险提示语抄录
        {
            YcoreRecordTipListMarkedWordCopySectionHeaderViewModel *model = [[YcoreRecordTipListMarkedWordCopySectionHeaderViewModel alloc] init];
            model.text = subTipModel.subTitle;
            model.tagText = subTipModel.templateDesc;
            ///文本
            [cellModels addObject:[self getCellModelOfTipText]];
            
            ///注意事项
            if (Ycore_ValidString(subTipModel.templateContent.riskCare)) {
                YcoreRecordTipListPureTextCollectionViewCellModel *riskCareCellModel = [[YcoreRecordTipListPureTextCollectionViewCellModel alloc] init];
                riskCareCellModel.text = subTipModel.templateContent.riskCare;
                [cellModels addObject:riskCareCellModel];
            }
            ///抄录图片
            YcoreRecordTipListImageCollectionViewCellModel *imageCellModel = [[YcoreRecordTipListImageCollectionViewCellModel alloc] init];
            imageCellModel.image = self.tipManager.subTipModel.signImage;
            
            [cellModels addObject:imageCellModel];
            
            Ycore_WeakSelf(self)
            ///展示抄录二维码
            model.qrcodeBlock = ^{
                [weakself qrcodeRiskMarkedWordsCopyHandler];
            };
            model.downloadBlock = ^{
                [weakself downloadRiskMarkedWordsHandler];
            };
            
            sectionModel = model;
        }
            break;
        case YcoreTipTemplateTypeText_IdCard_Recognize:///纯文本+身份证识别
        {
            YcoreRecordTipListTextSectionHeaderViewModel *model = [[YcoreRecordTipListTextSectionHeaderViewModel alloc] init];
            model.text = subTipModel.subTitle;
            model.tagText = subTipModel.templateDesc;
            ///文本
            [cellModels addObject:[self getCellModelOfTipText]];
            
            ///身份证识别
            if ([self getCellModelOfIdCardRecognize] && [self.tipManager isVoiceContentPlayed]) {
                [cellModels addObject:[self getCellModelOfIdCardRecognize]];
            }
            sectionModel = model;
        }
            break;
        case YcoreTipTemplateTypeText_FaceCheck:///纯文本+人脸认证
        {
            YcoreRecordTipListTextSectionHeaderViewModel *model = [[YcoreRecordTipListTextSectionHeaderViewModel alloc] init];
            model.text = subTipModel.subTitle;
            model.tagText = subTipModel.templateDesc;
            
            ///身份信息
            YcoreRecordTipListPureTextCollectionViewCellModel *infoCellModel = [[YcoreRecordTipListPureTextCollectionViewCellModel alloc] init];
            infoCellModel.isLeftEqualToCenterView = YES;
            NSString *cardId = subTipModel.templateContent.cardId;
            NSString *cardName = subTipModel.templateContent.cardName;
            infoCellModel.text = [NSString stringWithFormat:@"姓名：%@ 身份证号：%@", cardName, cardId];
            [cellModels addObject:infoCellModel];
            
            ///文本
            [cellModels addObject:[self getCellModelOfTipText]];
            
            ///人脸认证
            if ([self.tipManager isVoiceContentPlayed] && [self getCellModelOfFaceCheck]) {
                [cellModels addObject:[self getCellModelOfFaceCheck]];
            }
            sectionModel = model;
        }
            break;
            
        case YcoreTipTemplateTypeText_Seal_Recognize:///纯文本+印章识别
        {
            YcoreRecordTipListTextSectionHeaderViewModel *model = [[YcoreRecordTipListTextSectionHeaderViewModel alloc] init];
            model.text = subTipModel.subTitle;
            model.tagText = subTipModel.templateDesc;
            ///文本
            [cellModels addObject:[self getCellModelOfTipText]];
            
            ///印章识别
            if ([self getCellModelOfSealRecognize] && [self.tipManager isVoiceContentPlayed]) {
                [cellModels addObject:[self getCellModelOfSealRecognize]];
            }
            sectionModel = model;
        }
            break;
            
        case YcoreTipTemplateTypeText_OCR:///纯文本+文字识别
        {
            YcoreRecordTipListTextSectionHeaderViewModel *model = [[YcoreRecordTipListTextSectionHeaderViewModel alloc] init];
            model.text = subTipModel.subTitle;
            model.tagText = subTipModel.templateDesc;
            ///文本
            [cellModels addObject:[self getCellModelOfTipText]];
            
            ///文字识别
            if ([self getCellModelOfOCR] && [self.tipManager isVoiceContentPlayed]) {
                [cellModels addObject:[self getCellModelOfOCR]];
            }
            sectionModel = model;
        }
            break;
            
        default:
            break;
    }
    
    if (sectionModel) {
        sectionModel.cellModels = [cellModels copy];
    }
    return sectionModel;
}

/** pdf cell模型 */
- (YcoreRecordTipPDFCollectionViewCellModel *)getCellModelOfPDF {
    
    YcoreRecordTipPDFCollectionViewCellModel *cellModel = [[YcoreRecordTipPDFCollectionViewCellModel alloc] init];
    cellModel.webUrl = [self getSyncScreenUrlWithType:YcoreSyncSreenH5Type_PDF];
    Ycore_WeakSelf(self)
    ///pdf强制播报
    if ([self.linkModel shouldBroadcast]) {
        
        if (!self.isTTS && !self.tipManager.subTipModel.PDFVoiceContentPlayed) {
            self.ttsTextType = YcoreRecordTTSTextTypePDFVoiceContent;
            [self startTTS];
        }
        
        cellModel.refreshable = YES;
        cellModel.playable = YES;
        cellModel.isTTS = self.isTTS && !self.isTTSPause && self.ttsTextType == YcoreRecordTTSTextTypePDFVoiceContent;
        cellModel.refreshBlock = ^{
            weakself.ttsTextType = YcoreRecordTTSTextTypePDFVoiceContent;
            [weakself startTTS];
        };
        cellModel.playBlock = ^{
            if (!weakself.isTTS) {
                weakself.ttsTextType = YcoreRecordTTSTextTypePDFVoiceContent;
                [weakself startTTS];
            }
            else {
                [weakself ttsPlayOrPause:!weakself.isTTSPause];
            }
        };
    }
    cellModel.browsedBlock = ^(BOOL isScrollBottom) {
        [weakself pdfBrowseFinished:isScrollBottom];
    };
    cellModel.pageNoChangeBlock = ^(NSInteger currentPageNo) {
        weakself.tipManager.subTipModel.currentPage = currentPageNo;
        [weakself sendMessageWithType:YcoreIMMessageType_clause_reading_turn_page_local];
    };
    
    YcoreTipTextLinkModel *linkModel = self.tipManager.subTipModel.templateContent.firstLinkModel;
    [self addSnapshotWithFileName:linkModel.fileName type:YcoreRecordSnapshotFileType_pdf fileId:linkModel.fileCode snapshotImage:nil];
    
    return cellModel;
}

/** 语音识别cell模型 */
- (YcoreRecordSpeechRecognitionCollectionViewCellModel *)getCellModelOfASR {
    YcoreSubTipModel *subTipModel = self.tipManager.subTipModel;
    YcoreRecordSpeechRecognitionCollectionViewCellModel *cellModel = [[YcoreRecordSpeechRecognitionCollectionViewCellModel alloc] init];
    cellModel.keyword = subTipModel.keyword;
    ///cell识别状态
    cellModel.state = subTipModel.templateContent.state;
    ///重新识别
    Ycore_WeakSelf(self)
    cellModel.rerecognitionBlock = ^{
        [weakself speechRerecognitionHandler];
    };
    
    return cellModel;
}

/** 身份证识别cell模型 */
- (YcoreRecordIDCardRecognitionCollectionViewCellModel *)getCellModelOfIdCardRecognize {
    [self chouldAutoStartIdCardRecognize];
    YcoreSubTipModel *subTipModel = self.tipManager.subTipModel;
    YcoreRecordIDCardRecognitionCollectionViewCellModel *cellModel = [[YcoreRecordIDCardRecognitionCollectionViewCellModel alloc] init];
    cellModel.result = [subTipModel recognizeResultOfIdCardRecognize];
    cellModel.isFront = [subTipModel isFrontOfIdCardRecognize];
    ///cell识别状态
    cellModel.state = subTipModel.templateContent.state;
    cellModel.errorMsg = subTipModel.templateContent.errorMsg;
    ///重新识别
    Ycore_WeakSelf(self)
    cellModel.rerecognitionBlock = ^{
        [weakself idCardRerecognitionHandler];
    };
    
    cellModel.captureBlock = ^{
        subTipModel.isOpenCapture = YES;
        [weakself reloadTipListView];
    };
    
    return cellModel;
}

/** 印章识别cell模型 */
- (YcoreRecordSealRecognitionCollectionViewCellModel *)getCellModelOfSealRecognize {
    [self chouldAutoStartSealRecognize];
    YcoreSubTipModel *subTipModel = self.tipManager.subTipModel;
    YcoreRecordSealRecognitionCollectionViewCellModel *cellModel = [[YcoreRecordSealRecognitionCollectionViewCellModel alloc] init];
    cellModel.sealContent = subTipModel.recognizeSealContent;
    ///cell识别状态
    cellModel.state = subTipModel.templateContent.state;
    
    cellModel.title = @"印章内容：";
    
    ///重新识别
    Ycore_WeakSelf(self)
    cellModel.rerecognitionBlock = ^{
        [weakself sealRerecognitionHandler];
    };
    
    cellModel.captureBlock = ^{
        subTipModel.isOpenCapture = YES;
        [weakself reloadTipListView];
    };
    
    return cellModel;
}

/** 文字识别cell模型 */
- (YcoreRecordSealRecognitionCollectionViewCellModel *)getCellModelOfOCR {
    [self chouldAutoStartOCR];
    YcoreSubTipModel *subTipModel = self.tipManager.subTipModel;
    YcoreRecordSealRecognitionCollectionViewCellModel *cellModel = [[YcoreRecordSealRecognitionCollectionViewCellModel alloc] init];
    cellModel.sealContent = subTipModel.recognizeTextContent;
    ///cell识别状态
    cellModel.state = subTipModel.templateContent.state;
    
    cellModel.title = @"文字内容：";
    
    ///重新识别
    Ycore_WeakSelf(self)
    cellModel.rerecognitionBlock = ^{
        [weakself textRerecognitionHandler];
    };
    
    cellModel.captureBlock = ^{
        subTipModel.isOpenCapture = YES;
        [weakself reloadTipListView];
    };
    
    return cellModel;
}

/** 人脸认证cell模型 */
- (YcoreFaceCheckRecognitionCollectionViewCellModel *)getCellModelOfFaceCheck {
    YcoreSubTipModel *subTipModel = self.tipManager.subTipModel;
    YcoreFaceCheckRecognitionCollectionViewCellModel *cellModel = [[YcoreFaceCheckRecognitionCollectionViewCellModel alloc] init];
    ///cell识别状态
    cellModel.state = subTipModel.captureState;
    cellModel.faceImageBase64Str = subTipModel.faceImageBase64String;
    Ycore_WeakSelf(self)
    cellModel.rerecognitionBlock = ^{
        subTipModel.templateContent.state = YcoreRecognitionStateNull;
        [weakself faceCheckRerecognitionHandler];
    };
    return cellModel;
}

/** 人脸认证结果cell模型 */
- (YcoreRecordTipListFaceCheckResultCollectionViewCellModel *)getCellModelOfFaceCheckResult {
    YcoreSubTipModel *subTipModel = self.tipManager.subTipModel;
    YcoreRecordTipListFaceCheckResultCollectionViewCellModel *cellModel = [[YcoreRecordTipListFaceCheckResultCollectionViewCellModel alloc] init];
    ///cell识别状态
    cellModel.state = subTipModel.templateContent.state;
    cellModel.errorMsg = subTipModel.templateContent.errorMsg;
    return cellModel;
}

/** 签字画板cell模型 */
- (YcoreRecordTipListWebSignCollectionViewCellModel *)getCellModelOfSignBoard {
    YcoreRecordTipListWebSignCollectionViewCellModel *cellModel = [[YcoreRecordTipListWebSignCollectionViewCellModel alloc] init];
    YcoreSyncSreenH5Type type = self.popViewContentType == YcoreRecordPopContentTypeRiskAssessment ? YcoreSyncSreenH5Type_Copy : YcoreSyncSreenH5Type_Sign;
    cellModel.url = [self getSyncScreenUrlWithType:type];
    Ycore_WeakSelf(self)
    cellModel.closeDialogBlock = ^{
        if (weakself.closePopViewBlock) weakself.closePopViewBlock();
    };
    cellModel.commitSignBlock = ^{
        if (type == YcoreSyncSreenH5Type_Sign)
            [weakself downloadSignHandler];
        else {
            weakself.tipManager.subTipModel.isAuthorizationAndDeclaration = YES;
            [weakself updateSubTipModelChoose];
            if (weakself.reloadCurrentNodeViewBlock) weakself.reloadCurrentNodeViewBlock();
            if (weakself.closePopViewBlock) weakself.closePopViewBlock();
        }
    };
    cellModel.signCompletionBlock = ^(NSString * _Nonnull signObjectId) {
        weakself.tipManager.subTipModel.signObjectId = signObjectId;
        [weakself downloadSignHandler];
    };
    return cellModel;
}

/** 画板签名cell模型 */
- (YcoreRecordTipDrawingBoardSignCollectionViewCellModel *)getCellModelOfBoardSign {
    YcoreSubTipModel *subTipModel = self.tipManager.subTipModel;
    if (![subTipModel isDrawingBoardSign]) {
        return nil;
    }
    YcoreRecordTipDrawingBoardSignCollectionViewCellModel *cellModel = [[YcoreRecordTipDrawingBoardSignCollectionViewCellModel alloc] init];
    NSString *str = [NSString stringWithFormat:@"请%@签名（%@）", [self.tipManager getCurrentExcuteRole], [self.tipManager getCurrentExcuteName]];
    ///签字中的提示
    NSString *signingStr = @"客户签字中...";
    cellModel.title = subTipModel.isRemoteSigning ? signingStr : str;
    cellModel.signImage = self.tipManager.subTipModel.signImage;
    Ycore_WeakSelf(self)
    ///签字部署回调
    cellModel.toSignBlock = ^{
        [weakself drawingboardsignHandler];
    };
    return cellModel;
}

/** 二维码签名cell模型 */
- (YcoreRecordTipQrcodeSignCollectionViewCellModel *)getCellModelOfQrcodeSign {
    if (![self.tipManager.subTipModel isQrcodeSign]) {
        return nil;
    }
    YcoreRecordTipQrcodeSignCollectionViewCellModel *cellModel = [[YcoreRecordTipQrcodeSignCollectionViewCellModel alloc] init];
    cellModel.signImage = self.tipManager.subTipModel.signImage;
    cellModel.title = [NSString stringWithFormat:@"%@签名（%@）", [self.tipManager getCurrentExcuteRole], [self.tipManager getCurrentExcuteName]];
    Ycore_WeakSelf(self)
    ///展示二维码信息
    cellModel.qrcodeBlock = ^{
        [weakself qrcodeSignHandler];
    };
    ///获取签字结果
    cellModel.downloadSignImageBlock = ^{
        [weakself downloadSignHandler];
    };
    return cellModel;
}

/** 业务员执业证 cell模型 */
- (YcoreRecordTipListImageCollectionViewCellModel *)getCellModelOfAgentImage {
    YcoreRecordTipListImageCollectionViewCellModel *cellModel = [[YcoreRecordTipListImageCollectionViewCellModel alloc] init];
    cellModel.image = self.tipManager.subTipModel.agentLicenseImage;
    
    YcoreTipTextLinkModel *linkModel = self.tipManager.subTipModel.templateContent.firstLinkModel;
    [self addSnapshotWithFileName:linkModel.fileName type:YcoreRecordSnapshotFileType_photo fileId:linkModel.fileCode snapshotImage:nil];
    
    return cellModel;
}

/** 风险问答 cell模型 */
- (YcoreRecordTipListWebRiskAssessmentCollectionViewCellModel *)getCellModelOfRiskAssessment {
    YcoreRecordTipListWebRiskAssessmentCollectionViewCellModel *cellModel = [[YcoreRecordTipListWebRiskAssessmentCollectionViewCellModel alloc] init];
    cellModel.url = [self getLinkWebUrl];
    Ycore_WeakSelf(self)
    cellModel.switchToNextBlock = ^{
        weakself.tipManager.subTipModel.isRiskAssessment = YES;
        [weakself updateSubTipModelChoose];
        if (weakself.reloadCurrentNodeViewBlock) weakself.reloadCurrentNodeViewBlock();
        if (weakself.todoNextActionBlock) weakself.todoNextActionBlock();
    };
    cellModel.closeDialogBlock = ^{
        weakself.tipManager.subTipModel.isAuthorizationAndDeclaration = YES;
        [weakself updateSubTipModelChoose];
        if (weakself.reloadCurrentNodeViewBlock) weakself.reloadCurrentNodeViewBlock();
        if (weakself.closePopViewBlock) weakself.closePopViewBlock();
    };
    return cellModel;
}

/** 话术文本cell模型 */
- (YcoreRecordTipTextCollectionViewCellModel *)getCellModelOfTipText {
    return [self getCellModelOfTipTextWithTextIsTipSpeechContent:YES];
}

/** 签字成功后语音识别的文本cell模型 */
- (YcoreRecordTipTextCollectionViewCellModel *)getCellModelOfASRTextAfterSign {
    return [self getCellModelOfTipTextWithTextIsTipSpeechContent:NO];
}

/** 驳回原因cell模型 */
- (YcoreRecordTipListRejectCollectionViewCellModel *)getCellModelOfauditCause {
    YcoreSubTipModel *subTipModel = self.tipManager.subTipModel;
    if (Ycore_ValidString(subTipModel.auditCause)) {
        YcoreRecordTipListRejectCollectionViewCellModel *cellModel = [[YcoreRecordTipListRejectCollectionViewCellModel alloc] init];
        cellModel.text = subTipModel.auditCause;
        cellModel.type = YcoreRecordTipListRejectCollectionViewCellTypeSeason;
        return cellModel;
    }
    return nil;
}

/** 整改意见cell模型 */
- (YcoreRecordTipListRejectCollectionViewCellModel *)getCellModelOfamendmentCause {
    YcoreSubTipModel *subTipModel = self.tipManager.subTipModel;
    if (Ycore_ValidString(subTipModel.amendmentCause)) {
        YcoreRecordTipListRejectCollectionViewCellModel *cellModel = [[YcoreRecordTipListRejectCollectionViewCellModel alloc] init];
        cellModel.text = subTipModel.amendmentCause;
        cellModel.type = YcoreRecordTipListRejectCollectionViewCellTypeSuggestion;
        return cellModel;
    }
    return nil;
}

/**
 创建话术文本cell模型
 @param isSpeechContent YES表示text为speechContent；NO表示text为signSpeechContent
 */
- (YcoreRecordTipTextCollectionViewCellModel *)getCellModelOfTipTextWithTextIsTipSpeechContent:(BOOL)isSpeechContent {
    YcoreSubTipModel *subTipModel = self.tipManager.subTipModel;
    NSString *text = isSpeechContent ? subTipModel.templateContent.speechContent : subTipModel.templateContent.signSpeechContent;
    
    YcoreRecordTipTextCollectionViewCellModel *cellModel = [[YcoreRecordTipTextCollectionViewCellModel alloc] init];
    NSAttributedString *textAttribute = nil;
    NSAttributedString *remarkAttribute = nil;
    if (Ycore_ValidString(text)) {
        NSMutableAttributedString *attStr = [[NSMutableAttributedString alloc] initWithData:[text dataUsingEncoding:NSUnicodeStringEncoding] options:@{
            NSDocumentTypeDocumentAttribute : NSHTMLTextDocumentType
        } documentAttributes:nil error:nil];
        [attStr addAttributes:@{NSFontAttributeName : [YcoreFont systemFontOfSize:14]} range:NSMakeRange(0, attStr.string.length)];
        if ([attStr.string hasSuffix:@"\n"]) {
            [attStr replaceCharactersInRange:NSMakeRange(attStr.string.length - 1, 1) withString:@""];
        }
        
        NSMutableParagraphStyle *paragh = [[NSMutableParagraphStyle alloc] init];
        paragh.lineSpacing = 8;
        ///设置行间距； 如果设置字间距可使用：NSKernAttributeName : @(2)
//        [attStr addAttributes:@{NSParagraphStyleAttributeName : paragh} range:NSMakeRange(0, attStr.length)];
        
        textAttribute = [attStr copy];
        
        if (!subTipModel.templateContent.firstLinkModel) {
            [textAttribute enumerateAttribute:NSLinkAttributeName inRange:NSMakeRange(0, textAttribute.length) options:NSAttributedStringEnumerationLongestEffectiveRangeNotRequired usingBlock:^(id  _Nullable value, NSRange range, BOOL * _Nonnull stop) {
                if ([value isKindOfClass:[NSURL class]]) {
                    NSString *linkJsonStr = [YcoreStringUtil stringWithLinkUrl:value];
                    subTipModel.templateContent.firstLinkModel = [YcoreTipTextLinkModel yy_modelWithJSON:linkJsonStr];
                    *stop = YES;
                }
            }];
        }
    }
    
    NSMutableArray *voiceParamList = [NSMutableArray array];
    NSString *positiveVoiceParam = subTipModel.positiveVoiceParam;
    if (Ycore_ValidString(positiveVoiceParam)) {
        positiveVoiceParam = [NSString stringWithFormat:@"“%@”", positiveVoiceParam];
        [voiceParamList addObject:positiveVoiceParam];
    }
    NSString *negativeVoiceParam = subTipModel.negativeVoiceParam;
    if (Ycore_ValidString(negativeVoiceParam)) {
        negativeVoiceParam = [NSString stringWithFormat:@"“%@”", negativeVoiceParam];
        if (![voiceParamList containsObject:negativeVoiceParam])
            [voiceParamList addObject:negativeVoiceParam];
    }
    
    NSMutableString *voiceParam = [NSMutableString string];
    for (NSInteger i = 0; i < voiceParamList.count; i++) {
        NSString *str = voiceParamList[i];
        if (Ycore_ValidString(str)) {
            if (Ycore_ValidString(voiceParam))
                [voiceParam appendString:@"或"];
            [voiceParam appendString:str];
        }
    }
    
    if (Ycore_ValidString(voiceParam)) {
        NSString *role = [self.tipManager getCurrentExcuteRole];
        
        NSString *string = [NSString stringWithFormat:@"请%@回答%@", role, voiceParam];
        
        NSMutableAttributedString *attStr = [[NSMutableAttributedString alloc] initWithString:string attributes:@{NSFontAttributeName : [YcoreFont systemFontOfSize:14], NSForegroundColorAttributeName : Ycore_MainColor}];
        for (NSString *keyword in voiceParamList) {
            NSRange keywordRange = [string rangeOfString:keyword options:NSBackwardsSearch];
            [attStr addAttributes:@{NSFontAttributeName : [YcoreFont systemFontOfSize:18]} range:keywordRange];
        }
        
        remarkAttribute = [attStr copy];
    }
    
    if ((!isSpeechContent && Ycore_ValidString(subTipModel.templateContent.signSpeechContent)) ||
        (isSpeechContent && !Ycore_ValidString(subTipModel.templateContent.signSpeechContent))) {
        cellModel.remarkText = remarkAttribute;
    }
    
    cellModel.tipText = textAttribute;
    cellModel.canPlayVoice = subTipModel.canPlayVoice;
    cellModel.choosed = isSpeechContent ? subTipModel.speechContentChoosed : subTipModel.signSpeechContentChoosed;
    cellModel.isAutoChoose = subTipModel.isAutoChoose;
    cellModel.isSpeechContent = isSpeechContent;
    cellModel.voiceContentPlayed = subTipModel.voiceContentPlayed;
    
    if (self.isTTS) {
        switch (self.ttsTextType) {
            case YcoreRecordTTSTextTypeVoiceContent:
                cellModel.isTTS = isSpeechContent && !self.isTTSPause;
                break;
            case YcoreRecordTTSTextTypeSignVoiceContent:
                cellModel.isTTS = !isSpeechContent && !self.isTTSPause;
                break;
                
            default:
                break;
        }
    }
    
    Ycore_WeakSelf(self)
    ///文本超链接点击回调
    cellModel.linkBlock = ^(NSString * _Nonnull urlString) {
        [weakself textLinkHandler:urlString];
    };
    
    cellModel.chouldVoicePlayBlock = ^BOOL(BOOL toValue) {
        return [weakself chouldTTSWithSpeechContent:isSpeechContent];
    };
    
    ///点击播报按钮回调
    cellModel.voicePlayBlock = ^{
        [weakself voicePlayHandler:isSpeechContent];
    };
    
    ///询问是否要改变勾选按钮选中状态
    cellModel.chouldchooseBlock = ^BOOL(BOOL toValue) {
        return [weakself chouldChangeChooseStateTo:toValue speechContent:isSpeechContent];
    };
    ///点击勾选按钮回调
    cellModel.chooseBlock = ^{
        [weakself chooseHandler:isSpeechContent];
    };
    return cellModel;
}

/** 签名二维码提示框底部注释 */
- (NSAttributedString *)getRemarkOfSignQrcode {
    if (self.signBizType != YcoreSignBizTypeNull) {
        NSString *role = [self.tipManager getCurrentExcuteRole];
        NSString *name = [self.tipManager getCurrentExcuteName];
        NSString *todoStr = @"签名";
        switch (self.signBizType) {
            case YcoreSignBizTypePolicyFlag:
                
                break;
            case YcoreSignBizTypeSignProFlag:
                break;
            case YcoreSignBizTypeSign38Flag:
                todoStr = @"抄录风险提示语";
                break;
                
            default:
                break;
        }
        NSString *string = [NSString stringWithFormat:@"请%@(%@)使用微信二维码%@", role, name, todoStr];
        NSMutableAttributedString *attributteStr = [[NSMutableAttributedString alloc] initWithString:string];
        if (Ycore_ValidString(name)) {
            NSRange nameRange = [string rangeOfString:name];
            if (nameRange.length + nameRange.location < string.length) {
                [attributteStr addAttributes:
                 @{NSFontAttributeName : [YcoreFont boldSystemFontOfSize:14],
                   NSUnderlineStyleAttributeName : @(NSUnderlineStyleSingle)}
                                       range:nameRange];
                
            }
        }
        return [attributteStr copy];
    }
    return nil;
}

#pragma mark -------------------- Action (响应事件)
/**
 播报按钮事件处理
 @param isSpeechContent YES表示勾选按钮所在cell中显示的text为speechContent；NO表示text为signSpeechContent
 */
- (void)voicePlayHandler:(BOOL)isSpeechContent {
    if (self.isTTSPause) {
        [self ttsPlayOrPause:!self.isTTSPause];
        return;
    }
    
    ///通过上一步返回至当前的子节点，必须点击第一个播报按钮后才保存记录信息
    if ([self.tipManager isCompletedOfCurrentSubTipModel] && self.currentSubTipRecordInfoModel.startTime == -1) {
        self.currentSubTipRecordInfoModel.startTime = self.duration;
        self.tipManager.subTipModel.startTime = self.duration;
    }
    
    if (isSpeechContent) {
        [self.tipManager resetCurrentSubTipModel];
    }
    else {
        YcoreSubTipModel *subTipModel = self.tipManager.subTipModel;
        subTipModel.signVoiceContentPlayed = NO;
        subTipModel.signSpeechContentChoosed = NO;
        subTipModel.templateContent.state = YcoreRecognitionStateNull;
    }
//    if (self.tipManager.subTipModel.canPlayVoice) {
//        self.ttsTextType = isSpeechContent ? YcoreRecordTTSTextTypeVoiceContent : YcoreRecordTTSTextTypeSignVoiceContent;
//        [self startTTS];
//    }
    
    self.isASR = NO;
    self.isOCR = NO;
    self.isFaceCheck = NO;
    self.isIdCardRecognize = NO;
    self.isSealRecognize = NO;
    if (self.replayBlock) self.replayBlock();
}

/**
 是否执行语音播报按钮的事件
 @param isSpeechContent YES表示勾选按钮所在cell中显示的text为speechContent；NO表示text为signSpeechContent
 */
- (BOOL)chouldTTSWithSpeechContent:(BOOL)isSpeechContent {
    if (!self.isStartRecord) {
        return NO;
    }
    if (self.isTTS) {
        return self.isTTSPause;
    }
    ///如果第一个播报按钮的内容未勾选，第二个播报按钮不可用
    if (!isSpeechContent && !self.tipManager.subTipModel.speechContentChoosed) {
        return NO;
    }
    ///如果第二个播报按钮的内容勾选，第二个播报按钮不可用
    else if (!isSpeechContent && self.tipManager.subTipModel.signSpeechContentChoosed) {
        return NO;
    }
    return YES;
}

/**
 是否允许勾选按钮改变选中状态
 @param selectedState 改变后的选中状态
 @param isSpeechContent YES表示勾选按钮所在cell中显示的text为speechContent；NO表示text为signSpeechContent
 */
- (BOOL)chouldChangeChooseStateTo:(BOOL)selectedState speechContent:(BOOL)isSpeechContent {
    if (!self.isStartRecord) {
        return NO;
    }
    if (self.isTTS) {
        return NO;
    }
    ///勾选按钮改为未选中状态。不允许
    if (!selectedState) {
        return NO;
    }
    
    YCOBaseError *error = [self.tipManager chouldChooseWithIsSpeechContent:isSpeechContent isAutoChoose:NO];
    if (error && self.alertMessageBlock) {
        self.alertMessageBlock(error.localizedDescription);
    }
    
    return error == nil;
}

/**
 勾选按钮点击处理
 @param isSpeechContent YES表示text为speechContent；NO表示text为signSpeechContent
 */
- (void)chooseHandler:(BOOL)isSpeechContent {
    YcoreSubTipModel *subTipModel = self.tipManager.subTipModel;
    if (isSpeechContent) {
        subTipModel.speechContentChoosed = !subTipModel.speechContentChoosed;
    }
    else {
        subTipModel.signSpeechContentChoosed = !subTipModel.signSpeechContentChoosed;
    }
    
    [self updateSubTipModelChoose];
    
    [self reloadTipListView];
}

/** 语音重新识别按钮点击处理 */
- (void)speechRerecognitionHandler {
    
    if (self.isTTS || [self.tipManager isCompletedOfCurrentSubTipModel]) {
        return;
    }
    [self startASR];
    [self reloadTipListView];
}

/** 身份证重新识别按钮点击处理 */
- (void)idCardRerecognitionHandler {
    if ([self.tipManager isCompletedOfCurrentSubTipModel]) {
        return;
    }
    [self resetActionParamOfCurrentSubTipModel];
    [self reloadTipListView];
}

/** 印章重新识别按钮点击处理 */
- (void)sealRerecognitionHandler {
    if ([self.tipManager isCompletedOfCurrentSubTipModel]) {
        return;
    }
    [self startSealRecognize];
    [self reloadTipListView];
}

/** 文字重新识别按钮点击处理 */
- (void)textRerecognitionHandler {
    if ([self.tipManager isCompletedOfCurrentSubTipModel]) {
        return;
    }
    [self startOCR];
    [self reloadTipListView];
}

/** 人脸认证重新采集按钮点击处理 */
- (void)faceCheckRerecognitionHandler {
    if ([self.tipManager isCompletedOfCurrentSubTipModel]) {
        return;
    }
    [self startFaceCheck];
    [self reloadTipListView];
}

/** 二维码签名点击处理 */
- (void)qrcodeSignHandler {
    
    NSString *errorStr = nil;
    YcoreSubTipModel *subTipModel = self.tipManager.subTipModel;
    if (subTipModel.templateType == YcoreTipTemplateTypeText_PDF_Sign && !subTipModel.isPDFBrowsed) {
        errorStr = @"PDF浏览完成后才能签字";
    }
    else if (subTipModel.templateType != YcoreTipTemplateTypeText_PDF_Sign) {
        if (self.tipManager.subTipModel.speechContentChoosed) {
            return;
        }
    }
    if (self.willDownloadSignQrcodeBlock) self.willDownloadSignQrcodeBlock(errorStr);
}

/** 获取签名点击处理 */
- (void)downloadSignHandler {
    
    NSString *errorStr = nil;
    YcoreSubTipModel *subTipModel = self.tipManager.subTipModel;
    if (subTipModel.templateType == YcoreTipTemplateTypeText_PDF_Sign && !subTipModel.isPDFBrowsed) {
        errorStr = @"PDF浏览完成后才能签字";
    }
    else if (subTipModel.templateType != YcoreTipTemplateTypeText_PDF_Sign) {
        if (self.tipManager.subTipModel.speechContentChoosed) {
            return;
        }
    }
    
    if (self.closePopViewBlock) self.closePopViewBlock();
    if (self.willDownloadSignImageBlock) self.willDownloadSignImageBlock(errorStr);
    
    [self addSnapshotWithFileName:[NSString stringWithFormat:@"%@-%@-签字", subTipModel.templateDesc, subTipModel.templateContent.executeName] type:YcoreRecordSnapshotFileType_photo fileId:subTipModel.signId snapshotImage:nil];
}

/** 签署点击处理 */
- (void)drawingboardsignHandler {
    
    if (self.tipManager.subTipModel.speechContentChoosed) {
        return;
    }
    NSString *errorStr = nil;
    YcoreSubTipModel *subTipModel = self.tipManager.subTipModel;
    if (subTipModel.templateType == YcoreTipTemplateTypeText_PDF_Sign && !subTipModel.isPDFBrowsed) {
        errorStr = @"PDF浏览完成后才能签字";
        if (self.alertMessageBlock) self.alertMessageBlock(errorStr);
        return;
    }
    
//    subTipModel.signId = nil;
//    [self getSignH5UrlWithCompletion:nil];
    
    self.popViewContentType = YcoreRecordPopContentTypeCASign;
    self.tipManager.subTipModel.signId = [YcoreStringUtil uuidStr];
    [self reloadTipPopView];
    
    [self snapShot];
}

/** 二维码抄录点击处理 */
- (void)qrcodeRiskMarkedWordsCopyHandler {
    if (self.tipManager.subTipModel.speechContentChoosed) {
        return;
    }
    NSString *errorStr = nil;
    YcoreSubTipModel *subTipModel = self.tipManager.subTipModel;
    if (subTipModel.templateType == YcoreTipTemplateTypeText_PDF_Sign && !subTipModel.isPDFBrowsed) {
        errorStr = @"PDF浏览完成后才能签字";
        if (self.alertMessageBlock) self.alertMessageBlock(errorStr);
        return;
    }
    if (self.willDownloadSignQrcodeBlock) self.willDownloadSignQrcodeBlock(nil);
}

/** 获取签名点击处理 */
- (void)downloadRiskMarkedWordsHandler {
    if (self.tipManager.subTipModel.speechContentChoosed) {
        return;
    }
    if (self.willDownloadSignImageBlock) self.willDownloadSignImageBlock(nil);
}

/** 话术文本超链接点击处理 */
- (void)textLinkHandler:(NSString *)linkContent {
    if (self.isTTS || self.tipManager.subTipModel.speechContentChoosed) {
        return;
    }
    self.linkModel = [YcoreTipTextLinkModel yy_modelWithJSON:linkContent];
    self.popViewContentType = self.linkModel.type;
    self.popViewTitle = self.linkModel.fileName;
    switch (self.linkModel.type) {
        case YcoreRecordPopContentTypePDF:
        case YcoreRecordPopContentTypePDFAndSign:
            self.tipManager.subTipModel.isPDFBroadcast = [self.linkModel shouldBroadcast];
            if (self.willDownloadPDFFileBlock) self.willDownloadPDFFileBlock();
            break;
            
        case YcoreRecordPopContentTypeLicensed:
            self.linkModel.fileName = @"销售人员执业证";
            if (self.willDownloadAgentLicenseBlock) self.willDownloadAgentLicenseBlock();
            break;
            
        case YcoreRecordPopContentTypeRiskAssessment:
        {
            [self getSignCopyH5UrlWithCompletion:nil];
        }
            break;
        case YcoreRecordPopContentTypeDownloadImage:
            if (self.willDownloadImageBlock) self.willDownloadImageBlock(self.linkModel.fileName);
            break;;
            
        default:
            break;
    }
}

#pragma mark -------------------- 刷新UI
/** 刷新话术展示内容 */
- (void)reloadTipListView {
    if (self.reloadListViewBlock) self.reloadListViewBlock();
}

/** 刷新话术展示内容 */
- (void)reloadTipPopView {
    if (self.reloadPoPViewBlock) self.reloadPoPViewBlock();
}

/** 显示签名结果图片 */
- (void)reLoadSignImage {
    YcoreSubTipModel *subTipModel = self.tipManager.subTipModel;
    switch (subTipModel.templateType) {
        case YcoreTipTemplateTypeText_PDF_Sign:
        case YcoreTipTemplateTypeText_Sign:
        case YcoreTipTemplateTypeText_Sign_ASR:
        case YcoreTipTemplateTypeText_PDF_RiskMarkCopySign:
            [self chouldAutoStartTTS];
            if (self.reloadCurrentNodeViewBlock) self.reloadCurrentNodeViewBlock();
            break;
            
        default:
            break;
    }
}

- (void)showAlertMessage:(NSString  *)message {
    if (self.alertMessageBlock) self.alertMessageBlock(message);
}

#pragma mark -------------------- TTS
/** 判断当前子话术是否可以直接自动开启语音识别。如果可以，立即执行 */
- (void)chouldAutoStartTTS {
    if (!self.tipManager.subTipModel.canPlayVoice) {
        [self updateSubTipModelChoose];
        return;
    }
    
    if (self.isTTS) {
        return;
    }
    
    YcoreSubTipModel *subTipModel = self.tipManager.subTipModel;
    YcoreRecordTTSTextType textType = YcoreRecordTTSTextTypeNull;
    BOOL chouldStart = subTipModel.canPlayVoice;
    if (![self.tipManager isVoiceContentPlayed]) {
        textType = YcoreRecordTTSTextTypeVoiceContent;
        chouldStart = chouldStart && YES;
    }
    else if (![self.tipManager isSignVoiceContentPlayed] && [self.tipManager isSigned])
    {
        textType = YcoreRecordTTSTextTypeSignVoiceContent;
        chouldStart  = chouldStart  && YES;
        
    }
    if (chouldStart && textType != YcoreRecordTTSTextTypeNull) {
        self.ttsTextType = textType;
        [self startTTS];
    }
}


- (void)startTTS {
    YcoreSubTipModel *subTipModel = self.tipManager.subTipModel;
    
    switch (self.ttsTextType) {
        case YcoreRecordTTSTextTypeVoiceContent:
        case YcoreRecordTTSTextTypeSignVoiceContent:
        {
            if (!subTipModel.canPlayVoice) {
                return;
            }
        }
            break;
            
        default:
            break;
    }
    
    self.isTTS = YES;
    self.isTTSPause = NO;
    
    if (self.ttsBlock) {
        NSString *text = nil;
        NSString *isSpeechContent = nil;
        switch (self.ttsTextType) {
            case YcoreRecordTTSTextTypeVoiceContent:
                text = subTipModel.templateContent.voiceContent;
                isSpeechContent = @"1";
                break;
            case YcoreRecordTTSTextTypeSignVoiceContent:
                text = subTipModel.templateContent.signVoiceContent;
                isSpeechContent = @"0";
                break;
            case YcoreRecordTTSTextTypePDFVoiceContent:
                text = subTipModel.PDFVoiceContent;
                break;
                
            default:
                break;
        }
        
        if (isSpeechContent)
            self.ttsProgressBlock = ^(CGFloat progress) {
                NSDictionary *info = @{
                    @"isSpeechContent" :   isSpeechContent,
                    @"progress"        :    @(progress)
                };
                [[NSNotificationCenter defaultCenter] postNotificationName:YcoreTTSPlayProgressNotification object:nil userInfo:info];
            };
        
        self.ttsBlock(text);
    }
}

#pragma mark -------------------- ASR
/** 判断当前子话术是否可以直接自动开启语音识别。如果可以，立即执行 */
- (void)chouldAutoStartASR {
    if (self.isASR) {
        return;
    }
    if (self.isShowAutoOPenLink) {
        return;
    }
    
    YcoreSubTipModel *subTipModel = self.tipManager.subTipModel;
    YcoreTipTemplateType type = subTipModel.templateType;
    BOOL chouldStart = subTipModel.templateContent.state == YcoreRecognitionStateNull;
    switch (type) {
        case YcoreTipTemplateTypeText_ASR:
        {
            chouldStart = chouldStart && [self.tipManager isVoiceContentPlayed];
        }
            break;
        case YcoreTipTemplateTypeText_IsUrl:
        {
            chouldStart = chouldStart && [self.tipManager isVoiceContentPlayed];
        }
            break;
        case YcoreTipTemplateTypeText_PDF_ASR:
            chouldStart = chouldStart && [subTipModel isPDFBrowsed];
            break;
        case YcoreTipTemplateTypeText_Sign_ASR:
        {
            chouldStart = chouldStart && [self.tipManager isSignVoiceContentPlayed];
        }
            break;
            
        default:
            chouldStart = NO;
            break;
    }
    
    if (chouldStart) {
        [self startASR];
    }
}


/** 开始语音识别 */
- (void)startASR {
    self.isASR = YES;
    YcoreSubTipModel *subTipModel = self.tipManager.subTipModel;
    
    NSMutableArray *keywords = [NSMutableArray array];
    NSArray *positiveKeywords = [subTipModel.positiveVoiceParam componentsSeparatedByString:@"|"];
    if (Ycore_ValidArray(positiveKeywords)) [keywords addObjectsFromArray:positiveKeywords];
    
    NSArray *negativeKeywords = [subTipModel.negativeVoiceParam componentsSeparatedByString:@"|"];
    if (Ycore_ValidArray(negativeKeywords)) [keywords addObjectsFromArray:negativeKeywords];
    
    ///远端识别，发送开始语音识别的消息
    if (![self isRecognizeLocal]) {
        subTipModel.templateContent.state = YcoreRecognitionStateNull;
        YcoreIMMessageType messageType = subTipModel.templateType == YcoreTipTemplateTypeText_Sign_ASR ? YcoreIMMessageType_image_asr_start : YcoreIMMessageType_asr_start;
        [self sendMessageWithType:messageType];
    }
    ///本地识别
    else {
        ///开启识别
        subTipModel.templateContent.state = YcoreRecognitionStateDoing;
        if (self.asrBlock) self.asrBlock([self executeClientType], keywords, self.tipManager.subTipModel);
    }
}


#pragma mark -------------------- 身份证识别
/** 判断当前子话术是否可以直接自动开启语音识别。如果可以，立即执行 */
- (void)chouldAutoStartIdCardRecognize {
    if (self.isIdCardRecognize) {
        return;
    }
    
    YcoreSubTipModel *subTipModel = self.tipManager.subTipModel;
    YcoreTipTemplateType type = subTipModel.templateType;
    
    BOOL chouldStart = subTipModel.templateContent.state == YcoreRecognitionStateNull;
    ///是否准备人脸认证的人脸捕捉（即在预览中显示辅助框）
    BOOL shouldPrepareStart = chouldStart;
    
    ///如果是本地识别，需要在点击开始按钮后开始识别
    if ([self isRecognizeLocal]) chouldStart = chouldStart && subTipModel.isOpenCapture;
    switch (type) {
        case YcoreTipTemplateTypeText_IdCard_Recognize:
        {
            chouldStart = chouldStart && [self.tipManager isVoiceContentPlayed];
            shouldPrepareStart = shouldPrepareStart && [self.tipManager isVoiceContentPlayed];
        }
            break;
            
        default:
            chouldStart = NO;
            shouldPrepareStart = NO;
            break;
    }
    
    if (shouldPrepareStart && self.prepareIdCardRecognizeBlock) {
        self.prepareIdCardRecognizeBlock([self executeClientType], subTipModel);
    }
    
    if (chouldStart) {
        [self startIdCardRecognize];
    }
}

/** 开始身份证识别 */
- (void)startIdCardRecognize {
    self.isIdCardRecognize = YES;
    YcoreSubTipModel *subTipModel = self.tipManager.subTipModel;
    subTipModel.templateContent.state = YcoreRecognitionStateDoing;
    ///远端识别,发送截屏消息
    if (![self isRecognizeLocal]) {
        [self sendMessageWithType:YcoreIMMessageType_snapshot];
        [self snapShot];
    }
    ///本地识别
    else if (self.idCardRecognizeBlock) {
        self.idCardRecognizeBlock(YcoreRTCIdentityType_Agent, subTipModel.templateContent.cardName, subTipModel.templateContent.cardId, subTipModel);
    }
}

#pragma mark -------------------- 印章识别
/** 判断当前子话术是否可以直接自动开启印章识别。如果可以，立即执行 */
- (void)chouldAutoStartSealRecognize {
    if (self.isSealRecognize) {
        return;
    }
    
    YcoreSubTipModel *subTipModel = self.tipManager.subTipModel;
    YcoreTipTemplateType type = subTipModel.templateType;
    BOOL chouldStart = subTipModel.templateContent.state == YcoreRecognitionStateNull;
    ///如果是本地识别，需要在点击开始按钮后开始识别
    if ([self isRecognizeLocal]) chouldStart = chouldStart && subTipModel.isOpenCapture;
    switch (type) {
        case YcoreTipTemplateTypeText_Seal_Recognize:
        {
            chouldStart = chouldStart && [self.tipManager isVoiceContentPlayed];
        }
            break;
            
        default:
            chouldStart = NO;
            break;
    }
    
    if (chouldStart) {
        [self startSealRecognize];
    }
}

/** 开始身份证识别 */
- (void)startSealRecognize {
    self.isSealRecognize = YES;
    YcoreSubTipModel *subTipModel = self.tipManager.subTipModel;
    subTipModel.templateContent.state = YcoreRecognitionStateDoing;
    ///远端识别,发送截屏消息
    if (![self isRecognizeLocal]) {
        [self sendMessageWithType:YcoreIMMessageType_snapshot];
        [self snapShot];
    }
    ///本地识别
    else if (self.sealRecognizeBlock) {
        self.sealRecognizeBlock(YcoreRTCIdentityType_Agent, subTipModel.templateContent.sealContent, subTipModel);
    }
}

#pragma mark -------------------- OCR
/** 判断当前子话术是否可以直接自动开启印章识别。如果可以，立即执行 */
- (void)chouldAutoStartOCR {
    if (self.isOCR) {
        return;
    }
    
    YcoreSubTipModel *subTipModel = self.tipManager.subTipModel;
    YcoreTipTemplateType type = subTipModel.templateType;
    BOOL chouldStart = subTipModel.templateContent.state == YcoreRecognitionStateNull;
    ///如果是本地识别，需要在点击开始按钮后开始识别
    if ([self isRecognizeLocal]) chouldStart = chouldStart && subTipModel.isOpenCapture;
    switch (type) {
        case YcoreTipTemplateTypeText_OCR:
        {
            chouldStart = chouldStart && [self.tipManager isVoiceContentPlayed];
        }
            break;
            
        default:
            chouldStart = NO;
            break;
    }
    
    if (chouldStart) {
        [self startOCR];
    }
}

/** 开始身份证识别 */
- (void)startOCR {
    self.isOCR = YES;
    YcoreSubTipModel *subTipModel = self.tipManager.subTipModel;
    subTipModel.templateContent.state = YcoreRecognitionStateDoing;
    ///远端识别,发送截屏消息
    if (![self isRecognizeLocal]) {
        [self sendMessageWithType:YcoreIMMessageType_snapshot];
        [self snapShot];
    }
    ///本地识别
    else if (self.ocrBlock) {
        self.ocrBlock(YcoreRTCIdentityType_Agent, subTipModel.templateContent.textContent, subTipModel);
    }
}

#pragma mark -------------------- 人脸认证
/** 判断当前子话术是否可以直接自动开启人脸核验。如果可以，立即执行 */
- (void)chouldAutoStartFaceCheck {
    ///是否开启人脸认证的人脸捕捉
    BOOL chouldStart = NO;
    ///是否准备人脸认证的人脸捕捉（即在预览中显示辅助框）
    BOOL shouldPrepareStart = NO;
    
    if (!self.isFaceCheck) {
        YcoreSubTipModel *subTipModel = self.tipManager.subTipModel;
        YcoreTipTemplateType type = subTipModel.templateType;
        chouldStart = subTipModel.templateContent.state == YcoreRecognitionStateDoing;
        shouldPrepareStart = subTipModel.templateContent.state == YcoreRecognitionStateNull;
        switch (type) {
            case YcoreTipTemplateTypeText_FaceCheck:
            {
                chouldStart = chouldStart && [self.tipManager isVoiceContentPlayed];
                shouldPrepareStart = shouldPrepareStart && [self.tipManager isVoiceContentPlayed];
            }
                break;
                
            default:
                chouldStart = NO;
                shouldPrepareStart = NO;
                break;
        }
        
        if (shouldPrepareStart) {
            self.prepareFaceCheckBlock([self executeClientType], subTipModel);
        }
    }
    
    if (chouldStart) {
        [self startFaceCheck];
    }
}

/** 开始人脸认证（的人脸采集） */
- (void)startFaceCheck {
    YcoreSubTipModel *subTipModel = self.tipManager.subTipModel;
    if (self.prepareFaceCheckBlock) self.prepareFaceCheckBlock([self executeClientType], subTipModel);
    if (self.faceCheckBlock) {
        self.isFaceCheck = YES;
        subTipModel.captureState = YcoreRecognitionStateDoing;
        self.faceCheckBlock([self executeClientType], self.tipManager.subTipModel.templateContent.cardName, self.tipManager.subTipModel.templateContent.cardId, self.tipManager.subTipModel);
    }
}

#pragma mark -------------------- 人脸检测
- (void)chouldStartFaceLocation {
    if ([YcoreConfiguration sharedInstance].versionType != YcoreRecordSDKVersionType_Integrity)
        return;
    YcoreSubTipModel *subTipModel = self.tipManager.subTipModel;
    // 当前节点已完成
    if (self.tipManager.subTipModel.endTime)
        return;
    
    [self startFaceLocation];
}

/** 开启人脸检测 */
- (void)startFaceLocation {
    YcoreSubTipModel *subTipModel = self.tipManager.subTipModel;
    if (subTipModel.faceLocation.isOpen && !self.isFaceLocation) {
        self.isFaceLocation = YES;
        [self updatePreviewRequireFaceNum];
        if (self.startFaceLocationBlock) self.startFaceLocationBlock();
    }
    else if (!subTipModel.faceLocation.isOpen) {
        [self stopFaceLocation];
    }
}

- (void)stopFaceLocation {
    self.isFaceLocation = NO;
    if (self.stopFaceLocationBlock) self.stopFaceLocationBlock();
}

/** 更新各端人脸要求数量 */
- (void)updatePreviewRequireFaceNum {
    
    YcoreSubTipModel *subTipModel = self.tipManager.subTipModel;
    NSInteger requiredLocalFaceNum = subTipModel.faceLocation.localFaceNumber;///业务员端要求的同框人脸数量
    NSInteger requiredRtcLocalFaceNumber = subTipModel.faceLocation.rtcLocalFaceNumber;///投保人端要求的同框人脸数量
    NSInteger requiredRtcDistalFaceNumber = subTipModel.faceLocation.rtcDistalFaceNumber;///被保人端要求的同框人脸数量
    
    YcoreRTCUserModel *localUser = [[YcoreRTCUserManager sharedInstance] getLocalUser];
    YcoreRTCUserModel *policyholder = [[YcoreRTCUserManager sharedInstance] getUserByClientType:YcoreRTCIdentityType_Policyholder];
    YcoreRTCUserModel *insured = [[YcoreRTCUserManager sharedInstance] getUserByClientType:YcoreRTCIdentityType_Insured];
    
    switch ([YcoreRTCUserManager sharedInstance].sceneType) {
            /** 本地录制 */
        case YcoreRecordSceneType_Local:
            localUser.preview.requireFaceNum = requiredLocalFaceNum + requiredRtcLocalFaceNumber + requiredRtcDistalFaceNumber;
            break;
            
            /** 本人（即业务员）与投保人在一起 */
        case YcoreRecordSceneType_AgentAndPolicyholderAreTogether:
            localUser.preview.requireFaceNum = requiredLocalFaceNum + requiredRtcLocalFaceNumber;
            insured.preview.requireFaceNum = requiredRtcDistalFaceNumber;
            break;
            
            /** 本人（即业务员）与被保人在一起 */
        case YcoreRecordSceneType_AgentAndInsuredAreTogether:
            localUser.preview.requireFaceNum = requiredLocalFaceNum + requiredRtcDistalFaceNumber;
            policyholder.preview.requireFaceNum = requiredRtcLocalFaceNumber;
            break;
            
            /** 投保人与被保人在一起（或为同一人） */
        case YcoreRecordSceneType_PolicyholderAndInsuredAreTogether:
            localUser.preview.requireFaceNum = requiredLocalFaceNum;
            policyholder.preview.requireFaceNum = requiredRtcLocalFaceNumber + requiredRtcDistalFaceNumber;
            break;
            
            /** 三者均不在一起  */
        case YcoreRecordSceneType_AllNotTogether:
            localUser.preview.requireFaceNum = requiredLocalFaceNum;
            policyholder.preview.requireFaceNum = requiredRtcLocalFaceNumber;
            insured.preview.requireFaceNum = requiredRtcDistalFaceNumber;
            break;
            
        default:
            break;
    }
}

- (BOOL)isCompletedOfCurrentSubTipModel {
    return [self.tipManager isCompletedOfCurrentSubTipModel];
}
- (BOOL)canSkip {
    if ([YcoreConfiguration sharedInstance].isDebug) return YES;
    return self.tipManager.subTipModel.canSkip;
}

#pragma mark -------------------- 自动打开超链
- (void)chouldAutoLoadFirstLink {
    
    YcoreSubTipModel *subTipModel = self.tipManager.subTipModel;
    
    ///满足以上两个条件，才可弹出PDF
    if ([subTipModel shouldAutoShowFirstLink]) {
        self.isShowAutoOPenLink = YES;
        [self textLinkHandler:[subTipModel.templateContent.firstLinkModel yy_modelToJSONString]];
    }
}


#pragma mark -------------------- 处理远端识别消息
- (void)dealReceiveMessage:(YcoreIMReceiveMessage *)message {
    YcoreSubTipModel *subTipModel = self.tipManager.subTipModel;
    
    ///接收到定位消息的回调
    if ([message isKindOfClass:[YcoreIMImageReceiveLocationMessage class]]) {
        YcoreIMImageReceiveLocationMessage *mes = (YcoreIMImageReceiveLocationMessage *)message;
        dispatch_async(dispatch_get_main_queue(), ^{
            YcoreRTCUserModel *user = [[YcoreRTCUserManager sharedInstance] getUserById:message.fromUserId];
            if (user) {
                user.preview.locationAddress = [mes address];
            }
        });
    }
    
    Ycore_WeakSelf(self)
    NSString *groupInfo = message.groupInfo;
    ///接收到消息后，更新相关UI的执行方法
    void(^updateUIBlock)(void) = nil;
    
    // 签字取消
    if ([message isKindOfClass:[YcoreIMSignCancelMessage class]]) {
        subTipModel.isRemoteSigning = NO;
        
        updateUIBlock = ^{
            if (weakself.closePopViewBlock) weakself.closePopViewBlock();
            [weakself reloadTipListView];
        };
    }
    
    ///远端签字完成
    if ([message isKindOfClass:[YcoreIMSignEndMessage class]]) {
        YcoreIMSignEndMessage *mes = (YcoreIMSignEndMessage *)message;
        
        NSError *error = nil;
        subTipModel.isRemoteSigning = NO;
        if ([mes isSuccess]) {
            NSString *url = [mes signImageUrl];
            NSData *data = [[NSData alloc] initWithContentsOfURL:[NSURL URLWithString:url] options:NSDataReadingUncached error:&error];
            UIImage *image = [UIImage imageWithData:data];
            subTipModel.signImage = image;
            subTipModel.signImageUrl = url;
        }
        
        updateUIBlock = ^{
            if (![mes isSuccess]) {
                [weakself showAlertMessage:@"远端用户签字失败，请重试！"];
            }
            else if (error) {
                [weakself showAlertMessage:@"下载签字图片失败"];
            }
            else {
                if (weakself.closePopViewBlock) weakself.closePopViewBlock();
            }
            [weakself reLoadSignImage];
            
            NSString *fileId = [mes signId];
            if (fileId)
                [weakself addSnapshotWithFileName:[NSString stringWithFormat:@"%@-%@-签字", subTipModel.templateDesc, subTipModel.templateContent.executeName] type:YcoreRecordSnapshotFileType_photo fileId:fileId snapshotImage:nil];
        };
    }
    
    ///远端截图完成（即OCR完成，包括身份证识别）
    else if ([message isKindOfClass:[YcoreIMSnapshotEndMessage class]]) {
        YcoreIMSnapshotEndMessage *mes = (YcoreIMSnapshotEndMessage *)message;
        
        NSError *error = nil;
        NSString *url = [mes snapshotImageUrl];
        NSData *data = [[NSData alloc] initWithContentsOfURL:[NSURL URLWithString:url] options:NSDataReadingUncached error:&error];
        UIImage *image = [UIImage imageWithData:data];
        subTipModel.faceImageBase64String = [image yc_base64String];
        
        updateUIBlock = ^{
            if (subTipModel.templateType == YcoreTipTemplateTypeText_IdCard_Recognize) {
                NSString *cardName = [mes name];
                NSString *cardId = [mes idNumber];
                NSString *issuedOrganization = [mes issuedOrganization];
                NSString *issuedAt = [mes issuedAt];
                NSString *expiredAt = [mes expiredAt];
                BOOL result  = [mes isSuccess];
                if ([subTipModel isFrontOfIdCardRecognize])
                    result = [cardId isEqualToString:subTipModel.templateContent.cardId] && [cardName isEqualToString:subTipModel.templateContent.cardName];
                
                YcoreRecognitionState state = result ? YcoreRecognitionStateSuccess : YcoreRecognitionStateFail;
                
                [weakself idCardRecognizeFinishedWithResult:state
                                          recognizeCardName:cardName
                                           recognizeCardNum:cardId
                                recognizeIssuedOrganization:issuedOrganization
                                          recognizeIssuedAt:issuedAt
                                         recognizeExpiredAt:expiredAt errorMsg:nil];
            }
            else if (subTipModel.templateType == YcoreTipTemplateTypeText_Seal_Recognize) {
                NSString *sealContent = [mes sealContent];
                BOOL result  = [sealContent containsString:subTipModel.templateContent.sealContent];
                
                subTipModel.templateContent.state = result ? YcoreRecognitionStateSuccess : YcoreRecognitionStateFail;
                [weakself sealRecognizeFinishedWithResult:subTipModel.templateContent.state recognizeSealContent:sealContent];
            }
            else if (subTipModel.templateType == YcoreTipTemplateTypeText_OCR) {
                NSString *textContent = [mes sealContent];
                BOOL result  = [textContent containsString:subTipModel.templateContent.textContent];
                
                subTipModel.templateContent.state = result ? YcoreRecognitionStateSuccess : YcoreRecognitionStateFail;
                [weakself ocrFinishedWithResult:subTipModel.templateContent.state recognizeTextContent:textContent];
            }
            [weakself reloadTipListView];
        };
    }
    
    ///阅读条款-翻页
    else if ([message isKindOfClass:[YcoreIMClauseReadingTurnPageMessage class]]) {
        YcoreIMClauseReadingTurnPageMessage *mes = (YcoreIMClauseReadingTurnPageMessage *)message;
        
        updateUIBlock = ^{
            [[NSNotificationCenter defaultCenter] postNotificationName:YcoreRecordPDFTurnPageNotification object:@([mes currentPage])];
        };
    }
    
    
    ///阅读条款完成
    else if ([message isKindOfClass:[YcoreIMClauseReadingEndMessage class]]) {
        updateUIBlock = ^{
            [weakself showAlertMessage:@"客户已阅读完毕。"];
            [weakself pdfBrowseFinished:YES];
        };
    }
    
    ///证件展示完成
    else if ([message isKindOfClass:[YcoreIMCardShowEndMessage class]]) {
        updateUIBlock = ^{
            [weakself showAlertMessage:@"远端用户查看证件结束"];
            [weakself updateSubTipModelChoose];
        };
    }
    
    ///语音识别开始
    else if ([message isKindOfClass:[YcoreIMImageReceiveASRMessage class]]) {
        YcoreIMImageReceiveASRMessage *msg = (YcoreIMImageReceiveASRMessage *)message;
        YcoreRecognitionState state = YcoreRecognitionStateNull;
        if ([msg isASR]) {
            state = YcoreRecognitionStateDoing;
        }
        else {
            state = [message isSuccess] ? YcoreRecognitionStateSuccess : YcoreRecognitionStateFail;
        }
        
        updateUIBlock = ^{
            NSString *keyword = [msg keyword];
            switch (state) {
                case YcoreRecognitionStateDoing:
                    [weakself reloadTipListView];
                    break;
                case YcoreRecognitionStateFail:
                case YcoreRecognitionStateSuccess:
                    [weakself asrFinishedWithResult:state keyword:keyword errorMsg:nil];
                    [weakself reloadTipListView];
                    break;
                    
                default:
                    break;
            }
        };
    }
            
    ///抄录完成
    else if ([message isKindOfClass:[YcoreIMImageAuthorizationAndDeclarationEndMessage class]]) {
        updateUIBlock = ^{
            subTipModel.isAuthorizationAndDeclaration = [message isSuccess];
            if (weakself.closePopViewBlock) weakself.closePopViewBlock();
            [weakself showAlertMessage:subTipModel.isAuthorizationAndDeclaration ? @"远端用户已完成抄录" : @"远端用户已取消抄录"];
        };
    }
    
    dispatch_async(dispatch_get_main_queue(), ^{
        if ([groupInfo isEqualToString:weakself.tipManager.subTipModel.groupInfo] &&
            ![weakself isCompletedOfCurrentSubTipModel] && //如果当前节点已完成，不再处理对应的消息
            updateUIBlock) updateUIBlock();
    });
}

- (void)sendMessage:(YcoreIMSendMessage *)message {
    
    YcoreRTCUserModel *localUser = [[YcoreRTCUserManager sharedInstance] getLocalUser];
    if ([message.toUserId isEqualToString:localUser.userId]) {
        NSLog(@"消息接收者是本人，可以不发送");
        return;
    }
    
    // 判断当前消息是否已被添加到数组中，如果已添加，不再加了。(定位消息单独重发，不用添加。)
    __block BOOL isContain = message.type == YcoreIMMessageType_location;
    [self.sendMessageList enumerateObjectsUsingBlock:^(YcoreIMSendMessage * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        if ([obj.toUserId isEqualToString:message.toUserId] && obj.type == message.type) {
            *stop = YES;
            isContain = YES;
        }
    }];
    if (!isContain) [self.sendMessageList addObject:message];
    
    YcoreSubTipModel *subTipModel = [self.tipManager getSubTipModelByGroupInfo:[message groupInfo]];
    
    Ycore_WeakSelf(self)
    [self.imManager sendMessage:message completion:^(NSError * _Nullable error) {
        if (![weakself isCurrentSubTipModel:subTipModel] || !self.isStartRecord) return;
        if (error) {
            [weakself showAlertMessage:[NSString stringWithFormat:@"发送消息失败：code=%ld，%@。", error.code, error.localizedDescription]];
        }
        else {
            switch (message.type) {
                case YcoreIMMessageType_sign:
                    subTipModel.isRemoteSigning = YES;
                    [weakself reloadTipListView];
                    break;
                case YcoreIMMessageType_AuthorizationAndDeclaration_start:
                    [weakself showAlertMessage:@"已通知远端用户抄录"];
                    break;
                    
                default:
                    break;
            }
        }
    }];
}

#pragma mark -------------------- 快照
/** 截图 */
- (void)snapShot {
    if (self.snapShotBlock)self.snapShotBlock([self executeClientType]);
}

- (void)addSnapshotWithFileName:(NSString *)fileName type:(YcoreRecordSnapshotFileType)fileType fileId:(NSString *)fileId snapshotImage:(UIImage *)image {
    YcoreRecordSnapShotFileModel *file = [[YcoreRecordSnapShotFileModel alloc] init];
    file.fileName = fileName;
    file.type = fileType;
    file.fileId = fileId;
    if (image) {
        file.imgBase64Str = [image yc_base64String];
        [self uploadSnapShotFile:file infoModel:self.currentSubTipSnapInfoModel];
    }
    else {
        file.isUploaded = YES;
        [self.currentSubTipSnapInfoModel updateOrInsertFile:file];
    }
}

/** 上传截图快照文件 */
- (void)uploadSnapShotFile:(YcoreRecordSnapShotFileModel *)file infoModel:(YcoreRecordSnapShotInfoModel *)infoModel {
    Ycore_WeakSelf(self)
    [[YCOHttpManager sharedInstance] uploadImageWithBase64Str:file.imgBase64Str objectId:file.fileId success:^(NSDictionary * _Nonnull responseObject) {
        file.imgBase64Str = nil;
        file.isUploaded = YES;
        [infoModel updateOrInsertFile:file];
    } failure:^(YCOBaseError * _Nonnull error) {
        file.uploadTryCount++;
        if (file.uploadTryCount <= 1)
            [weakself uploadSnapShotFile:file infoModel:infoModel];
    }];
}
/** 获取播放话术内容 */
- (void)getSpeechContent:(NSString *)url completion:(void (^)(NSString * speechContent))completion{
    [[YCOHttpManager sharedInstance] getTipSpeechContent:url success:^(NSDictionary * _Nonnull responseObject) {
        NSString *content = [responseObject valueForKey:@"content"];
        NSString *info = [content valueForKey:@"info"];
        if (info) {
            dispatch_async(dispatch_get_main_queue(), ^{
                completion(info);
            });
        }
    } failure:^(YCOBaseError * _Nonnull error) {
        ;
    }];
}

#pragma mark -------------------- other
/** 取消重录 */
- (void)cancelRerecord {
    _currentSubTipRecordInfoModel = nil;
    YcoreTipModel *tipModel = [self.tipManager getTipModelAtIndex:_rerecordTipIndex];
    YcoreSubTipModel *subTipModel = [YcoreSubTipModel yy_modelWithDictionary:_rerecordTipDic];
    if (tipModel && subTipModel) {
        NSMutableArray *arr = [NSMutableArray arrayWithArray:tipModel.tipsList];
        [arr replaceObjectAtIndex:_rerecordSubTipIndex withObject:subTipModel];
        tipModel.tipsList = [arr copy];
        [self selectLastTip];
    }
    
    _currentSubTipSnapInfoModel = nil;
}

/** 完成重录 */
- (void)finishRerecord {
    [self selectLastTip];
}

/** 设置最后一个话术未当前话术（用于重录取消或完成之后） */
- (void)selectLastTip {
    NSInteger lastTipIndex = self.tipList.count - 1;
    NSInteger lastSubTipIndex = 0;
    if ([self.tipManager chouldSelectedTipAtIndex:lastTipIndex subTipAtIndex:lastSubTipIndex]) {
        YcoreTipModel *tipModel = [self.tipManager getTipModelAtIndex:lastTipIndex];
        lastSubTipIndex = tipModel.tipsList.count - 1;
    }
    if ([self.tipManager chouldSelectedTipAtIndex:lastTipIndex subTipAtIndex:lastSubTipIndex]) {
        [self.tipManager selectedTipAtIndex:lastTipIndex subTipAtIndex:lastSubTipIndex];
    }
}

/** pdf浏览完成 */
- (void)pdfBrowseFinished:(BOOL)isBrowsed {
    YcoreSubTipModel *subTipModel = self.tipManager.subTipModel;
    if (!subTipModel.isPDFBrowsed)
        subTipModel.isPDFBrowsed = isBrowsed;
    
    if (self.closePopViewBlock) self.closePopViewBlock();
    [self reloadTipListView];
}

/** 更新话术的勾选状态 */
- (void)updateSubTipModelChoose {
    YcoreSubTipModel *subTipModel = self.tipManager.subTipModel;
    if (subTipModel.isAutoChoose) {
        if ([self.tipManager isSpeechContentChoosableWithIsAutoChoose:YES]) {
            subTipModel.speechContentChoosed = YES;
        }
        if ([self.tipManager isSignSpeechContentChoosableWithIsAutoChoose:YES]) {
            subTipModel.signSpeechContentChoosed = YES;
        }
        
        if (!self.isSkiping &&///手动跳过时，不自动进入下一步
            !self.isRerecord &&///重录时，不自动进入下一步
            [self.tipManager isCompletedOfCurrentSubTipModel] &&///未完成时，不自动进入下一步
            ![self.tipManager isLastSubTipOfAll]) {///后一个话术时，不自动进入下一步
            [self reloadTipListView];
            Ycore_WeakSelf(self)
            // 延时自动进入下一步，以便完整展示识别结果后的UI
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                if ([weakself isCurrentSubTipModel:subTipModel] && [self.tipManager isCompletedOfCurrentSubTipModel] && weakself.todoNextActionBlock)
                    weakself.todoNextActionBlock();
            });
        }
    }
}

/** 保存子节点录制结果信息 */
- (void)saveSubTipRecordInfo {
    if (self.currentSubTipRecordInfoModel && self.currentSubTipRecordInfoModel.startTime != -1) {
        YcoreSubTipModel *subTipModel = self.tipManager.subTipModel;
        
        self.currentSubTipRecordInfoModel.endTime = self.duration;
        [self.currentSubTipRecordInfoModel updateWithTipModel:self.tipManager.tipModel subTipModel:subTipModel];
        
        Ycore_WeakSelf(self)
        // 移除旧的节点录制信息
        [[self.recordTimeList copy] enumerateObjectsUsingBlock:^(YcoreTipRecordInfoModel *  _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
            if ([obj.groupInfo isEqualToString:weakself.currentSubTipRecordInfoModel.groupInfo])
                [weakself.recordTimeList removeObjectAtIndex:idx];
        }];
        // 加入新的节点录制信息
        [self.recordTimeList addObject:self.currentSubTipRecordInfoModel];
        self.currentSubTipRecordInfoModel = nil;
        
        
        [self.snapShotFileList addObject:self.currentSubTipSnapInfoModel];
        self.currentSubTipSnapInfoModel = nil;
        
        if (subTipModel.speechContentChoosed && subTipModel.signSpeechContentChoosed)
            subTipModel.endTime = self.duration;
    }
}

/**
 结束当前节点。更新相关的状态标识
 @param isBackAction 结束当前节点的动作是否为‘“上一步”。YES：是，由“上一步”触发当前节点结束；NO：不是，由“下一步”触发当前节点结束。
 */
- (void)stopCurrentTip:(BOOL)isBackAction {
    self.linkModel = nil;
    self.ttsTextType = YcoreRecordTTSTextTypeNull;
    
    if (self.isASR) {
        [self asrFinishedWithResult:YcoreRecognitionStateFail keyword:nil errorMsg:@"手动跳过"];
    }
    
    if (self.isOCR) {
        [self ocrFinishedWithResult:YcoreRecognitionStateFail];
    }
    
    if (self.isIdCardRecognize) {
        [self idCardRecognizeFinishedWithResult:YcoreRecognitionStateFail recognizeCardName:nil recognizeCardNum:nil recognizeIssuedOrganization:nil recognizeIssuedAt:nil recognizeExpiredAt:nil errorMsg:nil];
    }
    
    if (self.isSealRecognize)
        [self sealRecognizeFinishedWithResult:YcoreRecognitionStateFail recognizeSealContent:nil];
    
    if (self.isFaceCheck) {
        [self faceCehckFinishedWithResult:YcoreRecognitionStateFail errorMsg:nil];
    }
    
    if (isBackAction) {
        [self.tipManager backAction];
    }
    else {
        [self saveSubTipRecordInfo];
        [self.tipManager nextAction];
    }
}

/** 签字web页地址 */
- (NSString *)getSyncScreenUrlWithType:(YcoreSyncSreenH5Type)type {
    return [self getSyncScreenUrlWithType:type isRemote:NO];
}
- (NSString *)getSyncScreenUrlWithType:(YcoreSyncSreenH5Type)type isRemote:(BOOL)isRemote {
    
    YcoreSubTipModel *subTipModel = self.tipManager.subTipModel;
    NSMutableString *url = [NSMutableString string];
    NSMutableDictionary *param = [NSMutableDictionary dictionary];
    
    switch (type) {
        
        case YcoreSyncSreenH5Type_PDF:
        {
            if (self.linkModel.cutdown > 0)
                [param setObject:@(self.linkModel.cutdown) forKey:@"cutdown"];
            [param setObject:Ycore_SafeString(subTipModel.pdfDownloadUrl) forKey:@"url"];
        }
            break;
            
        case YcoreSyncSreenH5Type_Sign:
        {
            if (!Ycore_ValidString(subTipModel.signId))
                subTipModel.signId = [YcoreStringUtil uuidStr];
            [param setObject:subTipModel.signId forKey:@"id"];
            [param setObject:Ycore_SafeString(subTipModel.templateContent.executeName) forKey:@"name"];
            NSString *phoneNumber = [self wanaPhone];
            NSString *insuranceNo = [YcoreTransactionDAO getInsuranceNo:self.transactionId];
            NSString *isGedai = [self wanaIsGedai];
            NSString *url = [NSString stringWithFormat:@"%@/caSign/index.html#/?id=%@&name=%@&phoneNumber=%@&insuranceNo=%@&isGedai=%@",[YcoreUserManager sharedInstance].baseUrl,subTipModel.signId,subTipModel.templateContent.executeName,phoneNumber,insuranceNo,isGedai];
            return  url;
        }
            break;
            
        case YcoreSyncSreenH5Type_Copy:
            [param setObject:@"true" forKey:@"onlycopy"];
            break;
            
        default:
            break;
    }
    
    if (isRemote) {
        if (Ycore_ValidString(subTipModel.remote_syncScreenUrl))
            [url appendString:subTipModel.remote_syncScreenUrl];
    }
    else {
        if (Ycore_ValidString(subTipModel.agent_syncScreenUrl))
            [url appendString:subTipModel.agent_syncScreenUrl];
    }
    
    for (NSString *key in param.allKeys) {
        
        [url appendString:[url containsString:@"?"] ? @"&" : @"?"];
        
        [url appendFormat:@"%@=%@", key, param[key]];
    }
    return subTipModel.pdfDownloadUrl;
}


//获取渠道是否是个贷
- (NSString *)wanaIsGedai {
    YcoreTransactionBean *bean = [YcoreTransactionDAO getTransactionById:self.transactionId];
    NSArray *transactionMetas = [NSArray yc_arrayWithJsonString:bean.transactionMeta];
    NSString *isGedai = @"";
    for(NSDictionary *dic in transactionMetas) {
        if ([[dic valueForKey:@"key"] isEqualToString:@"channelName"]) {
            NSString *channelId = [dic valueForKey:@"channelId"];
            if ([channelId isEqualToString:@"Personal"]) {
                isGedai = @"1";
            }
        }
    }
    return isGedai;
}

//获取电话号码
- (NSString *)wanaPhone {
    YcoreTransactionBean *bean = [YcoreTransactionDAO getTransactionById:self.transactionId];
    NSArray *transactionMetas = [NSArray yc_arrayWithJsonString:bean.transactionMeta];
    NSString *phoneNumber = @"";
    for(NSDictionary *dic in transactionMetas) {
        if ([[dic valueForKey:@"key"] isEqualToString:@"appntPhone"]) {
            phoneNumber = [dic valueForKey:@"value"];
        }
    }
    return phoneNumber;
}

/** 响应超链的web地址 */
- (NSString *)getLinkWebUrl {
    return [self.linkModel.fileCode stringByAppendingString:[YcoreUserManager sharedInstance].token];
}

- (BOOL)isRecognizeLocal {
    BOOL res = YES;
    if (self.isRTC) {
        res = [self executeClientType] == YcoreRTCIdentityType_Agent;
    }
    return res;
}

- (YcoreRTCIdentityType)executeClientType {
    
    YcoreRTCUserModel *user = [self excuteUser];
    
    YcoreRTCIdentityType type = user.clientType;
    if (!self.isRTC) {
        type = YcoreRTCIdentityType_Agent;
    }
    return type;
}

- (YcoreRTCUserModel *)excuteUser {
    YcoreSubTipModel *subTipModel = self.tipManager.subTipModel;
    
    YcoreRTCUserModel *user = [[YcoreRTCUserManager sharedInstance] getUserContainRoleType:subTipModel.templateContent.executeRoleType];
    return user;
}

- (NSInteger)duration {
    return self.startDuration + self.currentDuration;
}

/** 重置当前节点的识别参数 */
- (void)resetActionParamOfCurrentSubTipModel {
    YcoreSubTipModel *subTipModel = self.tipManager.subTipModel;
    subTipModel.templateContent.state = YcoreRecognitionStateNull;
    subTipModel.templateContent.errorMsg = nil;
    
    /*-----语音识别-----*/
    /** 语音识别失败次数 */
    subTipModel.asrFailureCount = 0;
    /** 识别到的关键字 */
    subTipModel.keyword = nil;

    /*-----身份证识别-----*/
    /** 是否开启采集。只针对本地识别（本地身份证识别，需要先点击采集按钮，才可开始识别） */
    subTipModel.isOpenCapture = NO;
    /** 识别到的姓名 */
    subTipModel.recognizeCardName = nil;
    /** 识别到的号码 */
    subTipModel.recognizeCardNum = nil;

    /*-----人脸认证-----*/
    /** 人脸图片base64字符串 */
    subTipModel.faceImageBase64String = nil;
    /** 人脸采集状态 */
    subTipModel.captureState = YcoreRecognitionStateNull;
}

#pragma mark -------------------- Notification
- (void)addNotification {
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(willEnterForeground) name:UIApplicationWillEnterForegroundNotification object:nil];
}

- (void)removeNotification {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (void)willEnterForeground {
    [self stopBackgroundTaskIfNeed];
}



#pragma mark - 懒加载
- (YcoreIMManager *)imManager {
    if (!_imManager) {
        _imManager = [[YcoreIMManager alloc] init];
        
        Ycore_WeakSelf(self)
        
        ///接收消息的回调
        _imManager.receiveMessageBlock = ^(YcoreIMReceiveMessage * _Nonnull message) {
            dispatch_async(dispatch_get_global_queue(0, 0), ^{
                [weakself dealReceiveMessage:message];
            });
        };
    }
    return _imManager;
}

- (NSArray<NSString *> *)notices {
    return @[@"1.在录制结束前，请勿退出流程，否则视频将被删除。\n2.请确保全程同框。\n3.请不要使用耳机，请使用外放。\n4.请注意录制签字动作。\n5.双录中将会使用语音识别技术，对客户回答进行录制。建议先检查设备录音功能是否可以正常使用。"];
}

@end
