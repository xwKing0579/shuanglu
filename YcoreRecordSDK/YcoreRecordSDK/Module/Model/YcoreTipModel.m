//
//  YcoreTipModel.m
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/13.
//

#import "YcoreTipModel.h"
#import "YcoreEncryptUtil.h"

@implementation YcoreTipModel

+ (NSDictionary *)modelContainerPropertyGenericClass {
    
    return @{@"tipsList":[YcoreSubTipModel class]};
}

@end

@implementation YcoreSubTipModel

+ (NSDictionary<NSString *,id> *)modelCustomPropertyMapper
{
    return @{@"temp":@[@"template"]};
}

+ (instancetype)new {
    YcoreSubTipModel *subTipModel = [super new];
    if (subTipModel) {
        subTipModel.selectable = YES;
    }
    return subTipModel;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        _selectable = YES;
    }
    return self;
}

- (double)totalBuckleScore {
    double totalBuckleScore = 0;
    if (self.templateContent) {
        totalBuckleScore += self.templateContent.finalBuckScore;
    }
    if (self.faceLocation) {
        totalBuckleScore += self.faceLocation.finalBuckScore;
    }
    return totalBuckleScore;
}

- (BOOL)shouldFaceLocation {
    return self.faceLocation.isOpen;
}

- (BOOL)shouldShowPDF {
    BOOL should = NO;
    switch (self.templateType) {
        case YcoreTipTemplateTypeText_PDF:
        case YcoreTipTemplateTypeText_PDF_ASR:
        case YcoreTipTemplateTypeText_PDF_Sign:
        case YcoreTipTemplateTypeText_PDF_RiskMarkCopySign:
            should = YES;
            break;
            
        default:
            break;
    }
    return should;
}

- (BOOL)shouldShowRiskAssessment {
    BOOL should = NO;
    switch (self.templateType) {
        case YcoreTipTemplateTypeText_RiskAssessment:
            should = YES;
            break;
            
        default:
            break;
    }
    return should;
}

- (BOOL)shouldShowAuthorizationAndDeclaration {
    BOOL should = NO;
    switch (self.templateType) {
        case YcoreTipTemplateTypeText_AuthorizationAndDeclaration:
            should = YES;
            break;
            
        default:
            break;
    }
    return should;
}

- (BOOL)shouldShowAgentLicense {
    BOOL should = NO;
    switch (self.templateType) {
        case YcoreTipTemplateTypeText_AgentLicense:
            should = YES;
            break;
            
        default:
            break;
    }
    return should;
}

- (BOOL)shouldSign {
    BOOL should = NO;
    switch (self.templateType) {
        case YcoreTipTemplateTypeText_Sign:
        case YcoreTipTemplateTypeText_Sign_ASR:
        case YcoreTipTemplateTypeText_PDF_Sign:
        case YcoreTipTemplateTypeText_PDF_RiskMarkCopySign:
            should = YES;
            break;
            
        default:
            break;
    }
    return should;
}

- (BOOL)shouldASR {
    BOOL should = NO;
    switch (self.templateType) {
        case YcoreTipTemplateTypeText_ASR:
        case YcoreTipTemplateTypeText_PDF_ASR:
        case YcoreTipTemplateTypeText_Sign_ASR:
        case YcoreTipTemplateTypeText_IsUrl:
            should = YES;
            break;
            
        default:
            break;
    }
    return should;
}

- (BOOL)shouldOCR {
    BOOL should = NO;
    switch (self.templateType) {
        case YcoreTipTemplateTypeText_OCR:
            should = YES;
            break;
            
        default:
            break;
    }
    return should;
}

- (BOOL)shouldIdCardRecognize {
    BOOL should = NO;
    switch (self.templateType) {
        case YcoreTipTemplateTypeText_IdCard_Recognize:
            should = YES;
            break;
            
        default:
            break;
    }
    return should;
}

- (BOOL)shouldSealRecognize {
    BOOL should = NO;
    switch (self.templateType) {
        case YcoreTipTemplateTypeText_Seal_Recognize:
            should = YES;
            break;
            
        default:
            break;
    }
    return should;
}

- (BOOL)shouldFaceCheck {
    BOOL should = NO;
    switch (self.templateType) {
        case YcoreTipTemplateTypeText_FaceCheck:
            should = YES;
            break;
            
        default:
            break;
    }
    return should;
}

- (BOOL)shouldAutoShowFirstLink {
    BOOL should = self.templateContent.firstLinkModel;
    
    ///2.话术播报完毕
    should = should && [self isCompletedVoiceContentPlay] && !self.speechContentChoosed;
    
    return should;
}

- (BOOL)isASROfSpeechContent {
    return self.templateType == YcoreTipTemplateTypeText_ASR || self.templateType == YcoreTipTemplateTypeText_PDF_ASR || self.templateType == YcoreTipTemplateTypeText_IsUrl;
}

- (BOOL)isASROfSignSpeechContent {
    return self.templateType == YcoreTipTemplateTypeText_Sign_ASR;
}

- (BOOL)isDrawingBoardSign {
    if (self.templateContent.executeRoleType != YcoreRTCIdentityType_Agent && [YcoreRTCUserManager sharedInstance].isRTC) {
        return YES;
    }
    return [self.templateContent.signType isEqualToString:@"kanban"];
}

- (BOOL)isQrcodeSign {
    ///二维码签字，只限本地签字
    if (self.templateContent.executeRoleType != YcoreRTCIdentityType_Agent && [YcoreRTCUserManager sharedInstance].isRTC) {
        return NO;
    }
    return [self.templateContent.signType isEqualToString:@"qrcode"];
}

- (BOOL)isFrontOfIdCardRecognize {
    return [self.templateContent.cardSide isEqualToString:@"front"];
}

- (NSString *)recognizeResultOfIdCardRecognize {
    return self.templateDesc;
    NSString *str = nil;
    if ([self isFrontOfIdCardRecognize])
        str = [NSString stringWithFormat:@"姓名：%@\n身份证号：%@", Ycore_SafeString(self.recognizeCardName), Ycore_SafeString(self.recognizeCardNum)];
    else
        str = [NSString stringWithFormat:@"签发机关：%@\n有效期限：%@-%@", Ycore_SafeString(self.recognizeIssuedOrganization), Ycore_SafeString(self.recognizeIssuedAt), Ycore_SafeString(self.recognizeExpiredAt)];
    
    return str;
}

- (BOOL)isCompletedVoiceContentPlay {
    BOOL res = YES;
    if (self.canPlayVoice && Ycore_ValidString(self.templateContent.voiceContent)) {
        res = self.voiceContentPlayed;
    }
    return res;
}

- (BOOL)isCompletedSignVoiceContentPlay {
    BOOL res = YES;
    if (self.canPlayVoice && Ycore_ValidString(self.templateContent.signVoiceContent)) {
        res = self.signVoiceContentPlayed;
    }
    return res;
}

- (BOOL)isCompletedAgentLicense {
    BOOL res = YES;
    if (self.templateType == YcoreTipTemplateTypeText_AgentLicense) {
        res = [self.agentLicenseImage isKindOfClass:[UIImage class]];
    }
    return res;
}

- (BOOL)isCompletedFaceLocation {
    BOOL res = YES;
    if (self.faceLocation.isOpen) {
        res = self.faceLocation.state == YcoreRecognitionStateSuccess;
    }
    return res;
}

- (BOOL)isCompletedPDF {
    BOOL res = YES;
    if ([self shouldShowPDF]) {
        res = self.isPDFBrowsed;
        if (self.isPDFBroadcast) {
            res = res && self.PDFVoiceContentPlayed;
        }
    }
    return res;
}

- (BOOL)isCompletedRiskAssessment {
    BOOL res = YES;
    if ([self shouldShowRiskAssessment]) {
        res = res && self.isRiskAssessment;
    }
    return res;
}

- (BOOL)isCompletedAuthorizationAndDeclaration {
    BOOL res = YES;
    if ([self shouldShowAuthorizationAndDeclaration]) {
        res = res && self.isAuthorizationAndDeclaration;
    }
    return res;
}

- (BOOL)isCompletedSign {
    BOOL res = YES;
    if ([self shouldSign]) {
        res = [self.signImage isKindOfClass:[UIImage class]];
    }
    return res;
}

- (BOOL)isCompletedASR {
    BOOL res = YES;
    if ([self shouldASR]) {
        res = self.templateContent.state == YcoreRecognitionStateSuccess;
    }
    return res;
}

- (BOOL)isCompletedOCR {
    BOOL res = YES;
    if ([self shouldOCR]) {
        res = self.templateContent.state == YcoreRecognitionStateSuccess;
    }
    return res;
}

- (BOOL)isCompletedIdCardRecognize {
    BOOL res = YES;
    if ([self shouldIdCardRecognize]) {
        res = self.templateContent.state == YcoreRecognitionStateSuccess;
    }
    return res;
}

- (BOOL)isCompletedSealRecognize {
    BOOL res = YES;
    if ([self shouldSealRecognize]) {
        res = self.templateContent.state == YcoreRecognitionStateSuccess;
    }
    return res;
}

- (BOOL)isCompletedFaceCheck {
    BOOL res = YES;
    if ([self shouldFaceCheck]) {
        res = self.templateContent.state == YcoreRecognitionStateSuccess;
    }
    return res;
}

- (NSString *)positiveVoiceParam {
    return self.templateContent.voiceParam;
}

- (NSString *)negativeVoiceParam {
    return self.templateContent.notVoiceParam;
}

- (NSArray<YcoreTipRecordPreCheckItemModel *> *)preCheckItemList {
    NSMutableArray *list = [NSMutableArray array];
    
    // pdf展示
    if ([self shouldShowPDF]) {
        YcoreTipRecordPreCheckItemModel *item = [[YcoreTipRecordPreCheckItemModel alloc] init];
        item.type = YcorePreCheckItemType_PDF;
        item.isCompleted = [self isCompletedPDF];
        [list addObject:item];
    }
    
    // 风险问答
    if ([self shouldShowRiskAssessment]) {
        YcoreTipRecordPreCheckItemModel *item = [[YcoreTipRecordPreCheckItemModel alloc] init];
        item.type = YcorePreCheckItemType_RiskAssessment;
        item.isCompleted = [self isCompletedRiskAssessment];
        [list addObject:item];
    }
    
    // 授权声明
    if ([self shouldShowAuthorizationAndDeclaration]) {
        YcoreTipRecordPreCheckItemModel *item = [[YcoreTipRecordPreCheckItemModel alloc] init];
        item.type = YcorePreCheckItemType_AuthorizationAndDeclaration;
        item.isCompleted = [self isCompletedAuthorizationAndDeclaration];
        [list addObject:item];
    }
    
    // 证件展示
    if ([self shouldShowAgentLicense]) {
        YcoreTipRecordPreCheckItemModel *item = [[YcoreTipRecordPreCheckItemModel alloc] init];
        item.type = YcorePreCheckItemType_AgentLicense;
        item.isCompleted = [self isCompletedAgentLicense];
        [list addObject:item];
    }
    
    // 签名
    if ([self shouldSign]) {
        YcoreTipRecordPreCheckItemModel *item = [[YcoreTipRecordPreCheckItemModel alloc] init];
        item.type = YcorePreCheckItemType_Sign;
        item.isCompleted = [self isCompletedSign];
        [list addObject:item];
    }
    
    // 语音识别
    if ([self shouldASR]) {
        YcoreTipRecordPreCheckItemModel *item = [[YcoreTipRecordPreCheckItemModel alloc] init];
        item.type = YcorePreCheckItemType_ASR;
        item.isCompleted = [self isCompletedASR];
        [list addObject:item];
    }
    
    // 文字识别
    if ([self shouldOCR]) {
        YcoreTipRecordPreCheckItemModel *item = [[YcoreTipRecordPreCheckItemModel alloc] init];
        item.type = YcorePreCheckItemType_OCR;
        item.isCompleted = [self isCompletedOCR];
        [list addObject:item];
    }
    
    // 身份证识别
    if ([self shouldIdCardRecognize]) {
        YcoreTipRecordPreCheckItemModel *item = [[YcoreTipRecordPreCheckItemModel alloc] init];
        item.type = YcorePreCheckItemType_IdCardRecognize;
        item.isCompleted = [self isCompletedIdCardRecognize];
        [list addObject:item];
    }
    
    // 印章识别
    if ([self shouldSealRecognize]) {
        YcoreTipRecordPreCheckItemModel *item = [[YcoreTipRecordPreCheckItemModel alloc] init];
        item.type = YcorePreCheckItemType_SealRecognize;
        item.isCompleted = [self isCompletedSealRecognize];
        [list addObject:item];
    }
    
    // 人脸识别
    if ([self shouldFaceCheck]) {
        YcoreTipRecordPreCheckItemModel *item = [[YcoreTipRecordPreCheckItemModel alloc] init];
        item.type = YcorePreCheckItemType_FaceCheck;
        item.isCompleted = [self isCompletedFaceCheck];
        [list addObject:item];
    }
    
    // 人脸同框检测
    if ([self shouldFaceLocation]) {
        YcoreTipRecordPreCheckItemModel *item = [[YcoreTipRecordPreCheckItemModel alloc] init];
        item.type = YcorePreCheckItemType_FaceLocation;
        item.isCompleted = [self isCompletedFaceLocation];
        [list addObject:item];
    }
    
    return [list copy];
}

@end

@implementation YcoreTipTemplateModel

+ (NSDictionary<NSString *,id> *)modelCustomPropertyMapper
{
    return @{@"executer":@[@"executeRole"]};
}


- (double)finalBuckScore {
    return self.state == YcoreRecognitionStateSuccess ? 0 : self.buckleScore;
}

- (NSString *)executeRole {
    return self.executer.roleDesc;
}

- (YcoreRTCIdentityType)executeRoleType {
    return self.executer.type;
}

@end

@implementation YcoreTipFaceLocationModel

- (double)finalBuckScore {
    double finalBuckScore = 0;
    if (self.isOpen) {
        finalBuckScore = self.state == YcoreRecognitionStateSuccess ? 0 : self.buckleScore;
    }
    return finalBuckScore;
}

@end

@implementation YcoreTipTextLinkModel

+(NSDictionary<NSString *,id> *)modelCustomPropertyMapper
{
    return @{@"typeStringValue":@[@"type"]};
}

- (void)setTypeStringValue:(NSString *)typeStringValue {
    _typeStringValue = typeStringValue;
    if ([typeStringValue isEqualToString:@"t001"]) {
        self.type = YcoreRecordPopContentTypePDFAndSign;
    }
    else if ([typeStringValue isEqualToString:@"t002"]) {
        self.type = YcoreRecordPopContentTypePDF;
    }
    else if ([typeStringValue isEqualToString:@"t003"]) {
        self.type = YcoreRecordPopContentTypeLicensed;
    }
    else if ([typeStringValue isEqualToString:@"t004"]) {
        self.type = YcoreRecordPopContentTypeRiskAssessment;
    }
    else if ([typeStringValue isEqualToString:@"t005"]) {
        self.type = YcoreRecordPopContentTypeDownloadImage;
    }
}

- (BOOL)shouldBroadcast {
    return [self.broadcast isEqualToString:@"Y"];
}

- (NSString *)fileCode {
    NSString *res = _fileCode;
    switch (self.type) {
            ///对下载地址中的特殊字符进行url编码处理
        case YcoreRecordPopContentTypeLicensed:
        case YcoreRecordPopContentTypeDownloadImage:
        {
            NSString *url = [YcoreEncryptUtil urlEncodeParamOfUrl:res];
            if (url)
                res = url;
        }
            break;
            
        default:
            break;
    }
    
    return res;
}
@end

@implementation YcoreExcuteRoleModel

- (YcoreRTCIdentityType)type {
    NSString *role = self.clientSign;
    YcoreRTCIdentityType type = YcoreRTCIdentityType_Agent;
    if ([role isEqualToString:@"sale"]) {
        type = YcoreRTCIdentityType_Agent;
    }
    else if ([role isEqualToString:@"policy"]) {
        type = YcoreRTCIdentityType_Policyholder;
    }
    else if ([role isEqualToString:@"insured"]) {
        type = YcoreRTCIdentityType_Insured;
    }
    return type;
}

@end
