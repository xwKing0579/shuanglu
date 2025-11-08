//
//  YcoreConfiguration+URL.m
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/20.
//

#import "YcoreConfiguration+URL.h"

#import "YcoreUserManager.h"

@implementation YcoreConfiguration (URL)

- (NSInteger)appCheckVersionNo {
    return 1;
}

- (NSString *)baseUrl {
    NSString *url = [YcoreUserManager sharedInstance].baseUrl;
    
    if (url.length == 0)
        url = @"https://vcsai.yuancore.com/vcs";
    
    return url;
}

- (NSString *)urlScheme {
    return @"recordapp";
}

- (NSString *)loginUrl {
    return [[YcoreConfiguration sharedInstance].baseUrl stringByAppendingString:@"/api/user/_login"];
}

- (NSString *)checkToken {
    return [[YcoreConfiguration sharedInstance].baseUrl stringByAppendingString:@"/api/user/checkToken"];
}


- (NSString *)tipsUrl {
    return [[YcoreConfiguration sharedInstance].baseUrl stringByAppendingString:@"/api/tips"];
}

- (NSString *)transactionWebUrl {
    return [[self baseUrl] stringByAppendingString:@"/client/index.html"];
}

- (NSString *)transactionbusiPageUrl {
    return [[self baseUrl] stringByAppendingString:@"/client/index.html#/busiPage"];
}

- (NSString *)rejectedTransactionWebUrl {
    return [[self baseUrl] stringByAppendingString:@"/reject/index.html"];
}

- (NSString *)updateContentWebUrl {
    return [[self baseUrl] stringByAppendingString:@"/client/index.html#/updateDetails"];
}

- (NSString *)recordRuleWebUrl {
    return [[self baseUrl] stringByAppendingString:@"/client/index.html#/ruleTips"];
}

- (NSString *)commonQuestionWebUrl {
    return [[self baseUrl] stringByAppendingString:@"/client/faq/faq.html"];
}

- (NSString *)protocolWebUrl {
    return [[self baseUrl] stringByAppendingPathComponent:@"/protocol/index.html"];
}

- (NSString *)signBoardWebUrl {
    return @"http://118.31.185.45:7081/vcs/caSign/index.html#/";//[[self baseUrl] stringByAppendingString:@"/caSign/index.html#/"];
}

-(NSString *)rtcSignUrl {
    return [[self baseUrl] stringByAppendingString:@"/api/secret/livePush"];
}

- (NSString *)showAddressUrl {
    return [[self baseUrl] stringByAppendingString:@"/api/order/check/location"];
}

-(NSString *)rtcLocationUrl {
    switch (self.enType) {
        case YcoreRecordEvironmentType_Ycore:
            return @"http://39.100.69.242:8080/vcs/api/secret/getLocation";
            break;
            
        default:
            return nil;
            break;
    }
}

-(NSString *)rtcLeaveRoomUrl {
    switch (self.enType) {
        case YcoreRecordEvironmentType_Ycore:
            return @"http://39.100.69.242:8080/vcs//api/secret/updateRoomState";
            break;
            
        default:
            return nil;
            break;
    }
}

- (NSString *)getAgentLicenseFileUrl {
    return [[self baseUrl] stringByAppendingString:@"/api/user/getLicense"];
}

/** PDF文件下载地址 */
- (NSString *)getPDFFileUrl {
    return [[self baseUrl] stringByAppendingString:@"/api/tippdf/getPdfOrImgAddress/"];
}

/** 查询免责条款语音播报话术地址 */
- (NSString *)getPDFVoiceContentUrl {
    return [[self baseUrl] stringByAppendingString:@"/api/tippdf/content/"];
}

/** 检查签名结果 */
- (NSString *)checkSignUrl {
    return [[self baseUrl] stringByAppendingString:@"/api/sign/download/"];
}

/** 检查签名结果地址 */
- (NSString *)checkAppVersionUrl {
    return [[self baseUrl] stringByAppendingString:@"/api/client/version?type=IOS"];
}

- (NSString *)getBannerUrl {
    return [[self baseUrl] stringByAppendingString:@"/api/client-banner/list"];
}

- (NSString *)deleteToDoTransactionUrl {
    return [[self baseUrl] stringByAppendingString:@"/api/transaction-todo/del/"];
}

- (NSString *)getConfigUrl {
    return [[self baseUrl] stringByAppendingString:@"/api/client/config"];
}

- (NSString *)commitTransactionToVCSUrl {
    return [[self baseUrl] stringByAppendingString:@"/api/transaction/commit/app"];
}

- (NSString *)getSetMenuListUrl {
    return [[self baseUrl] stringByAppendingString:@"/api/client-setup-menu/app/list"];
}

- (NSString *)getDetectIdcardUrl {
    return [[self baseUrl] stringByAppendingString:@"/api/baidu/idcard"];
}

- (NSString *)detectSealUrl {
    return [[self baseUrl] stringByAppendingString:@"/api/baidu/sealOcr"];
}

- (NSString *)detectTextUrl {
    return [[self baseUrl] stringByAppendingString:@"/api/baidu/textOcr"];
}

- (NSString *)getFaceCheckUrl {
    return [[self baseUrl] stringByAppendingString:@"/api/baidu/personVerify"];
}

- (NSString *)checkPrepareInfoOfRecordUrl {
    return [[self baseUrl] stringByAppendingString:@"/api/client/power"];
}

- (NSString *)getTransactionInfoUrl {
    return [[self baseUrl] stringByAppendingString:@"/api/transaction-todo/details"];
}

- (NSString *)downloadCertificatesImageListUrl {
    return [[self baseUrl] stringByAppendingString:@"/api/userCardFile/getUserCardFileByAccount"];
}

- (NSString *)saveOrUpdateCertificateInfoUrl {
    return [[self baseUrl] stringByAppendingString:@"/api/userCardFile/saveOrUpdateByAccount"];
}

- (NSString *)uploadcertificatesImageUrl {
    return [[self baseUrl] stringByAppendingString:@"/api/uploadFile/imgUpload"];
}

- (NSString *)cutOutIdcardUrl {
    return [[self baseUrl] stringByAppendingString:@"/api/baidu/card/verifyCut"];
}

- (NSString *)uploadImageUrl {
    return [[self baseUrl] stringByAppendingString:@"/api/sign/upload"];
}

- (NSString *)syncScreenH5Url {
    return [[self baseUrl] stringByAppendingString:@"/api/transaction/syncScreenH5"];
}

@end
