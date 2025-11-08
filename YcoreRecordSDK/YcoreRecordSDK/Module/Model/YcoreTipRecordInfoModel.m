//
//  YcoreTipRecordInfoModel.m
//  YcoreRecordSDK
//
//  Created by glw on 2021/3/4.
//

#import "YcoreTipRecordInfoModel.h"

@implementation YcoreTipRecordInfoModel

+ (NSDictionary *)modelContainerPropertyGenericClass {
    
    return @{@"preCheckItemList":[YcoreTipRecordPreCheckItemModel class]};
}

- (instancetype)init {
    self = [super init];
    if (self) {
        _startTime = -1;
        _endTime = -1;
    }
    return self;
}

- (void)updateWithTipModel:(YcoreTipModel *)tipModel subTipModel:(YcoreSubTipModel *)subTipModel {
    self.templateResult = YES;
    self.mainTitle = tipModel.mainTitle;
    self.mainNode = tipModel.mainNode;
    self.mainName = tipModel.mainName;
    self.groupInfo = subTipModel.groupInfo;
    self.subTitle = subTipModel.subTitle;
    self.templateDesc = subTipModel.templateDesc;
    self.templateType = [NSString stringWithFormat:@"%ld", subTipModel.templateType];
    self.preCheckItemList = [subTipModel preCheckItemList];
    
    
    ///语音识别
    if ([subTipModel shouldASR])
        self.templateResult = self.templateResult && [subTipModel isCompletedASR];
    
    ///签字
    if ([subTipModel shouldSign])
        self.templateResult = self.templateResult && [subTipModel isCompletedSign];
    
    ///PDF
    if ([subTipModel shouldShowPDF])
        self.templateResult = self.templateResult && [subTipModel isCompletedPDF];
    
    ///人脸核验
    if ([subTipModel shouldFaceCheck])
        self.templateResult = self.templateResult && [subTipModel isCompletedFaceCheck];
    
    ///身份证识别
    if ([subTipModel shouldIdCardRecognize])
        self.templateResult = self.templateResult && [subTipModel isCompletedIdCardRecognize];
    
    ///证件展示
    if ([subTipModel shouldShowAgentLicense])
        self.templateResult = self.templateResult && [subTipModel isCompletedAgentLicense];
    
    ///授权声明
    if ([subTipModel shouldShowAuthorizationAndDeclaration])
        self.templateResult = self.templateResult && [subTipModel isCompletedAuthorizationAndDeclaration];
    
    self.intelBuckleScore = [NSString stringWithFormat:@"%lf", subTipModel.templateContent.finalBuckScore];
    
    ///人脸同框
    if ([subTipModel shouldFaceLocation]) {
        self.faceBuckleScore = [NSString stringWithFormat:@"%lf", subTipModel.faceLocation.finalBuckScore];
        self.faceResult = subTipModel.faceLocation.state == YcoreRecognitionStateSuccess;
    }
}

@end
