//
//  YcoreSignManager.m
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/15.
//

#import "YcoreSignManager.h"
//#import "SignAPI.h"
#import "YcoreConfiguration.h"
#import "YcoreRecordSDKDef.h"

@interface YcoreSignManager ()//<CASignAPIDelegate>

/**
 *  签名API
 */
//@property (nonatomic, strong) SignAPI *signApi;

@property (nonatomic,strong) UIViewController *signVC;

@end

@implementation YcoreSignManager

#pragma mark — getter
- (YcoreSignAction)confirmAction {
    return ^(){
//        [self.signApi saveScreen];
    };
}

- (YcoreSignAction)clearAction {
    return ^(){
//        [self.signApi clearScreen];
    };
}

- (YcoreSignAction)cancelAction {
    return ^(){
//        [self.signApi cancleScreen];
    };
}

#pragma mark — Public
/** 创建签字版 */
- (YCOBaseError *)createSignViewName:(NSString *)name
                              IDnumber:(NSString *)number
                         transactionId:(NSString *)transactionId
                               keyword:(NSString *)keyword{
//    if (!Ycore_ValidString(name)) {
//        return [[YCOBaseError alloc] initWithErrorType:YcoreBaseErrorType_Sign_BjcaSign_ParameterConfigurationError localizedDesc:@"签名人姓名为空"];
//    }
//    else if (!Ycore_ValidString(number)) {
//        return [[YCOBaseError alloc] initWithErrorType:YcoreBaseErrorType_Sign_BjcaSign_ParameterConfigurationError localizedDesc:@"签名人身份证号码为空"];
//    }
//    else if (!Ycore_ValidString(transactionId)) {
//        return [[YCOBaseError alloc] initWithErrorType:YcoreBaseErrorType_Sign_BjcaSign_ParameterConfigurationError localizedDesc:@"保单号为空"];
//    }
//
//    ///1.重置API
//    [self resetSign];
//
//    ///2.设置渠道号
//    int result =[self.signApi setChannel:[[YcoreConfiguration sharedInstance] signApiChannel]];
//    if (result != 1) {
//        NSLog(@"签名失败 code === %d", result);
//        return [[YCOBaseError alloc] initWithErrorType:YcoreBaseErrorType_Sign_BjcaSign_ParameterConfigurationError];
//    }
//
//    ///3.设置模板信息
//    result = [self setFormInformationWithTransactionId:transactionId];
//    ///模版配置失败
//    if (result != 1) {
//        NSLog(@"签名失败 code === %d", result);
//        return [[YCOBaseError alloc] initWithErrorType:YcoreBaseErrorType_Sign_BjcaSign_ParameterConfigurationError];
//    }
//
//    ///4.设置签字信息
//    result = [self setSignInformationWithName:name IDNumber:number keyword:keyword];
//    ///签名配置成功
//    if (result != 1) {
//        NSLog(@"签名失败 code === %d", result);
//        return [[YCOBaseError alloc] initWithErrorType:YcoreBaseErrorType_Sign_BjcaSign_ParameterConfigurationError];
//    }
//
//    self.signVC = [self.signApi showSignatureDialog:0];
    
    return nil;
    
}

- (UIViewController *)getSignViewController {
    return self.signVC;
}

/** 重置签名对象 */
- (void)resetSign {
    if (self.signVC) {
        [self.signVC removeFromParentViewController];
        self.signVC = nil;
    }
    
//    if (self.signApi) self.signApi = nil;
//    self.signApi = [[SignAPI alloc] init];
//    self.signApi.signAPIDelegate = self;
}

/**
 设置模板信息
 @return 返回签字配置结果。1:配置成功；其他的为错误码。
 */
- (BOOL)setFormInformationWithTransactionId:(NSString *)transactionId {
//    OrigialContentObj *origialObj = [[OrigialContentObj alloc]init];
//    [origialObj setBusinessId:transactionId];
//    [origialObj setDocStyleTid:@"123123"];
//    //设置上传原文的格式
//    [origialObj setContent_type:CONTENT_TPYE_PDF];
//    //设置是否开启签章
//    //    [self.origialContentObj setIsCachet:NO];
//    //设置加密方法（需项目经理指导）
//    [origialObj setServerEncType:EncType_RSA];
//    //从沙盒取出原文并转化为data数据
//    NSString *htmlStr= [[NSBundle mainBundle] pathForResource:@"2_new" ofType:@"html"];
//    NSData *orgdata=[NSData dataWithContentsOfFile:htmlStr];
//    //3.配置表单信息
//    int CLS = [self.signApi setOrigialContent:origialObj mydata:orgdata];
//    if (!CLS) {
//                NSLog(@"模版配置失败");
//    }else {
//                NSLog(@"模版配置成功");
//    }
//    return CLS;
    return NO;
}

/**
 设置签字信息
 @return 返回签字配置结果。1:配置成功；其他的为错误码。
 */
- (int)setSignInformationWithName:(NSString *)name IDNumber:(NSString *)number keyword:(NSString *)keyword {
//    SignCaptureObj *signInfo = [[SignCaptureObj alloc] init];
//    signInfo.index = 0;
//    //签名人信息：1.姓名 2.证件类型 3.证件号码
//    signInfo.signer.UName = name;
//    signInfo.signer.IDType = TYPE_IDENTITY_CARD;
//    signInfo.signer.IDNumber = number;
//    //签名规则：0关键字签名,1坐标,2Tid
//    signInfo.signRule.RuleType = @"0";
//    signInfo.signRule.KWRule.KW = keyword;
//    //决定在第几页搜寻关键字
//    signInfo.signRule.KWRule.Pageno = @"-1";
//    //搜寻当页的第几个关键字
//    signInfo.signRule.KWRule.KWIndex = @"1";
//    //如果使用了上面这组控制，则无需使用xoffset与yoffset，它们2组控制是互斥的
//    signInfo.signRule.KWRule.XOffset = @"";
////    self.signCaptureObj.signRule.KWRule.XOffset = [signs objectForKey:@"xOffset"];
////    self.signCaptureObj.signRule.KWRule.YOffset = [signs objectForKey:@"yOffset"];
//    [signInfo setStrokeColor:[UIColor blackColor]];
//    [signInfo setStrokeWidth:25];
//    [signInfo setSignImageSize:CGSizeMake(50, 40)];
////    [signInfo setScale:2.0];
//    //设置时间标签的方向，枚举：上、下、右下
////    [signInfo setPos:TIMRPOD_DOWN];
//    //设置时间标签格式，如果不想要时间标签，此处不给值
////    [signInfo setTimeFormat:@""];
//    [signInfo setIsViewMyself:true];
////    [signInfo setIsTss:@"true"];
//    signInfo.IsTSS = @"true";
//    int CLS=[self.signApi addSignCaptureObj:signInfo];
//    if (CLS != 1) {
//        NSLog(@"error %d",CLS);
//    }else {
//        NSLog(@"签名配置成功");
//    }
//    return CLS;
    return NO;
}

#pragma mark — CASignAPIDelegate
- (void)setOnSignatureResultListener:(NSDictionary *)result {
    if ([result isKindOfClass:[NSDictionary class]]) {
//        UIImage *image = result[@"signature"];
//        NSString *encryptString = [self.signApi genSignRequest];
//        if (image && self.getSignImageBlock) {
//            self.getSignImageBlock(image, encryptString);
//        }
    }
}

@end
