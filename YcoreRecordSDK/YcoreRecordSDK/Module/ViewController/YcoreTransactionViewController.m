//
//  YcoreTransactionViewController.m
//  YcoreVideoCapture
//
//  Created by 苟欣 on 2017/12/20.
//  Copyright © 2017年 苟欣. All rights reserved.
//

#import "YcoreTransactionViewController.h"
#import <WebKit/WebKit.h>
#import <WKWebViewJavascriptBridge.h>
#import "YcoreBaseNavigationController.h"
#import "YcoreMessageAlert.h"
#import "HMScannerController.h"
#import "YcoreReachability.h"
#import <Masonry/Masonry.h>
#import "YcLogTool.h"
#import "YcoreTransactionDAO.h"
#import <JavaScriptCore/JavaScriptCore.h>
#import "YcoreResourcesBundleUtil.h"
#import "YcoreRecordSDKDef.h"
#import "YcoreUserManager.h"
#import "YcoreTransactionUtils.h"
#import "NSArray+YcoreAdd.h"

#import "YcoreRecordSDKDef.h"
#import "YcoreNotificationConfig.h"
#import "YcoreConfiguration+URL.h"

///view
#import "YcoreMessageAlert.h"

///vc
#import "YcoreMediaManagerViewController.h"

//http
#import "YcoreGetInsuranceRequest.h"

@interface YcoreTransactionViewController () <UIViewControllerTransitioningDelegate,WKNavigationDelegate>
@property(nonatomic,strong)WKWebView *transactionWebView;
@property(nonatomic,strong)UIButton *errBtn;
@property(nonatomic,strong)UIView *errContainerView;
@property(nonatomic,strong)WKWebViewJavascriptBridge *bridge;
@property(nonatomic,strong)YcoreReachability *reachability;
@property (nonatomic,strong) YcoreGetInsuranceRequest *request;

@end

@implementation YcoreTransactionViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    _reachability = [YcoreReachability reachabilityWithHostName:kReachilityHostName];
    [YcoreDeviceUtil clearWebViewCache];
    [self setupView];
    self.view.backgroundColor = [UIColor whiteColor];
    
    self.navigationItem.title = _isEditing == YES ? @"编辑业务单(1/2)":@"新建业务单(1/2)";
    
    self.request = [[YcoreGetInsuranceRequest alloc] init];
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

-(void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    YcLogInfo(@"业务单界面WillAppear");
}

-(void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    YcLogInfo(@"业务单界面WillDisappear");
}

#pragma mark - protocol
-(NSString *)nameForNextBtn {
    return @"下一步";
}

-(void)handleReternedTransactionWithBusinessKey:(NSString *)businessKey {
    
    [self.hud loadingWithMessage:@"更新保单数据中..."];
    Ycore_WeakSelf(self)
    [self.request getInsuranceListWithCompletion:^(NSError * _Nullable error) {
        NSString *errorMsg = nil;
        if (error) errorMsg = error.localizedDescription;
        
        // 该保单号最新的保单信息
        YcoreTransactionBean *transaction = [YcoreTransactionDAO getTransactionByBusinessKey:businessKey userName:[YcoreUserManager sharedInstance].agentCode];
        
        if (!transaction)
            errorMsg = @"没有查询到该业务单数据";
        else if (weakself.transaction.uploadState == YcoreUploadStateUploaded)
            errorMsg = @"该业务单无法进行录制";
        else {
            transaction.updateTime = [NSDate date];
            [YcoreTransactionDAO insertOrReplaceTransaction:transaction];
            
            weakself.transaction = transaction;
            [weakself jumpToMediaManagerVC];
            
        }
        
        if (errorMsg)
            [weakself.hud warningWithMessaege:errorMsg];
        else
            [weakself.hud dismiss];
        
    }];
    
}

- (void)jumpToMediaManagerVC {
    
    __weak typeof(self) weakSelf = self;
    dispatch_async(dispatch_get_main_queue(), ^{
        YcoreMediaManagerViewController *mediaManageVc = [[YcoreMediaManagerViewController alloc] init];
        mediaManageVc.transactionId =  weakSelf.transaction.transactionId;
        mediaManageVc.isEditing = self.isEditing;
        [weakSelf.navigationController pushViewController:mediaManageVc animated:YES];
        [[NSNotificationCenter defaultCenter] postNotificationName:YcoreTransactionHomeListNeedUpdateFromServiceNotification object:nil];
    });
}

#pragma mark - 界面事件
-(void)backBtnClicked
{
    YcLogInfo(@"YcoreTransactionViewController:点击了业务单界面关闭按钮");
    [YcoreMessageAlert alert].title(@"提示").message(@"确定退出编辑吗？").confirmAction(@"确定", ^{
        [self.navigationController popToRootViewControllerAnimated:YES];
    }).cancelAction(@"取消", ^{
        
    }).showAction();
}

-(void)clickedRefreshBtn:(UIButton *)sender {
    if([self.reachability isReachable]){
        NSURL *url = [NSURL URLWithString:[YcoreConfiguration sharedInstance].transactionWebUrl];
        NSURLRequest *request = [NSURLRequest requestWithURL:url];
        [_transactionWebView loadRequest:request];
        NSString *transactionMeta = self.transaction.transactionMeta;
        if(transactionMeta != nil && ![transactionMeta isEqualToString:@""]){
            [self.bridge callHandler:@"initTransactionInfo" data:transactionMeta responseCallback:^(id responseData) {
                //NSLog(@"%@",responseData);
                //NSString *msg = [NSString stringWithFormat:@"%@",responseData];
                //[YcoreMessageAlertCenter showToastWith:msg];
            }];
        }
        [self.view sendSubviewToBack:_errContainerView];
    }else{
        [self.hud warningWithMessaege:@"请检查网络连接"];
        [_errBtn setTitle:@"请检查网络连接,点击刷新" forState:UIControlStateNormal];
    }
}


-(void)webView:(WKWebView *)webView didReceiveAuthenticationChallenge:(NSURLAuthenticationChallenge *)challenge completionHandler:(void (^)(NSURLSessionAuthChallengeDisposition, NSURLCredential * _Nullable))completionHandler {
    if ([challenge.protectionSpace.authenticationMethod isEqualToString:NSURLAuthenticationMethodServerTrust]) {
        NSURLCredential *card = [[NSURLCredential alloc]initWithTrust:challenge.protectionSpace.serverTrust];
        completionHandler(NSURLSessionAuthChallengeUseCredential,card);
    }
}

- (void)webView:(WKWebView *)webView didFailNavigation:(WKNavigation *)navigation withError:(NSError *)error {
    NSString *errMsg = [NSString stringWithFormat:@"加载业务单失败:%@",error.localizedDescription];
    [self.hud warningWithMessaege:errMsg];
}


#pragma mark — other
- (NSString *)getValueFromResult:(NSArray<NSDictionary *> *)result forKey:(NSString *)key {
    __block NSString *value = nil;
    [result enumerateObjectsUsingBlock:^(NSDictionary * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        if ([obj[@"key"] isEqualToString:key]) {
            if ([obj[@"value"] isKindOfClass:[NSArray class]]) {
                NSArray *arr = obj[@"value"];
                value = arr.firstObject;
            }
            else if ([obj[@"value"] isKindOfClass:[NSString class]]) {
                value = obj[@"value"];
            }
            if (Ycore_ValidString(value)) {
                *stop = YES;
            }
        }
    }];
    return value;
}

#pragma mark - 初始化
-(void)setupView {
    
    //**** webview ****
    _transactionWebView = [[WKWebView alloc] initWithFrame:self.view.bounds];

    if (@available(iOS 9.0, *)) {
        _transactionWebView.customUserAgent = @"iphone";
    }
    _transactionWebView.navigationDelegate = self;
    [self.view addSubview:_transactionWebView];
    [_transactionWebView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.view);
    }];
    
    [WKWebViewJavascriptBridge enableLogging];
    _bridge = [WKWebViewJavascriptBridge bridgeForWebView:_transactionWebView];
    [_bridge setWebViewDelegate:self];
    
    __weak typeof(self) weakSelf = self;
    [_bridge registerHandler:@"webCallOcr" handler:^(id data, WVJBResponseCallback responseCallback) {
        HMScannerController *scanner = [HMScannerController scannerWithCardName:@"扫码" avatar:nil completion:^(NSString *stringValue) {
            NSString *resultStr = [NSString stringWithFormat:@"%@",stringValue];
            NSLog(@"++++++扫码内容：%@", stringValue);
            NSLog(@"===webocr===");
            responseCallback(resultStr);
        }];
        scanner.modalPresentationStyle = UIModalPresentationFullScreen;
        [scanner setTitleColor:[UIColor whiteColor] tintColor:Ycore_MainColor];
        dispatch_async(dispatch_get_main_queue(), ^{
            [weakSelf presentViewController:scanner animated:YES completion:nil];
        });
        
        
    }];
    
    [_bridge registerHandler:@"nextStep" handler:^(id data, WVJBResponseCallback responseCallback) {
        NSArray *result = [NSArray yc_arrayWithJsonString:data];
        if(Ycore_ValidArray(result)){
            id resultDic = result;
            if(resultDic != nil && [resultDic isKindOfClass:[NSArray class]]){
                
                /** 从resultArray中获取投保单号 */
                NSString *businessKey = [weakSelf getValueFromResult:resultDic forKey:YcoreInsuranceNoKey];
                
                [weakSelf handleReternedTransactionWithBusinessKey:businessKey];
                YcLogError(@"YcoreTransactionViewController:submitTransactionInfo:success:%@",data);
            }else{
                YcLogError(@"YcoreTransactionViewController:submitTransactionInfo:无效的result");
            }
        }else {
            YcLogInfo(@"YcoreTransactionViewController:submitTransactionInfo:无效的responseData");
            [weakSelf.hud warningWithMessaege:@"无效的responseData"];
        }
    }];
    
    if([self.reachability isReachable]){
        NSString *transactionMeta = self.transaction.transactionMeta;
        if(transactionMeta != nil && ![transactionMeta isEqualToString:@""]){
            NSURL *url = [NSURL URLWithString:[YcoreConfiguration sharedInstance].transactionbusiPageUrl];
            NSURLRequest *request = [NSURLRequest requestWithURL:url];
            [_transactionWebView loadRequest:request];
            [self.bridge callHandler:@"webCallToken" data:[YcoreUserManager sharedInstance].token responseCallback:^(id responseData) {
                    NSLog(@"%@",responseData);
                }];
            [self.bridge callHandler:@"initTransactionInfo" data:transactionMeta responseCallback:^(id responseData) {
                //NSLog(@"%@",responseData);
                //NSString *msg = [NSString stringWithFormat:@"%@",responseData];
                //[YcoreMessageAlertCenter showToastWith:msg];
            }];
        }else{
            [self.bridge callHandler:@"webCallToken" data:[YcoreUserManager sharedInstance].token responseCallback:^(id responseData) {
                NSLog(@"%@",responseData);
            }];
            NSURL *url = [NSURL URLWithString:[YcoreConfiguration sharedInstance].transactionbusiPageUrl];
            NSURLRequest *request = [NSURLRequest requestWithURL:url];
            [_transactionWebView loadRequest:request];
        }
    }else{
        [self.hud warningWithMessaege:@"请检查网络连接"];
        [_errBtn setTitle:@"请检查网络连接,点击刷新" forState:UIControlStateNormal];
    }
    
}

@end
