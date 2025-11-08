//
//  YcoreRejectedTransactionViewController.m
//  YcoreVideoCapture
//
//  Created by glw on 2020/11/5.
//  Copyright © 2020 兰维杰. All rights reserved.
//

#import "YcoreRejectedTransactionViewController.h"
#import <Masonry/Masonry.h>
#import <WebKit/WebKit.h>
#import "YcLogTool.h"
#import <JavaScriptCore/JavaScriptCore.h>
#import <WKWebViewJavascriptBridge.h>

#import "YcoreConfiguration+URL.h"

///manager
#import "YcoreResourcesBundleUtil.h"

///view
#import "YcoreMessageAlert.h"

///vc
#import "YcoreTransactionViewController.h"
#import "YcoreTransactionInfoViewController.h"

@interface YcoreRejectedTransactionViewController ()<UIViewControllerTransitioningDelegate,WKNavigationDelegate>

@property (nonatomic,strong) WKWebView *webView;
@property(nonatomic,strong)WKWebViewJavascriptBridge *bridge;

@end

@implementation YcoreRejectedTransactionViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    [self clearWebViewCache];
    [self setupView];
}

-(void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    YcLogInfo(@"驳回单界面WillAppear");
}

-(void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    YcLogInfo(@"驳回单界面WillDisappear");
}

- (void)pushToTransactionViewController {
    switch (self.transaction.getInsuranceTypeValue) {
        case YcoreInsuranceType_System:
        {
            YcoreTransactionInfoViewController *vc = [[YcoreTransactionInfoViewController alloc] init];
            vc.transactionId = self.transaction.transactionId;
            [self.navigationController pushViewController:vc animated:YES];
        }
            break;
            
        default:
        {
            YcoreTransactionViewController *vc = [[YcoreTransactionViewController alloc] init];
            vc.transaction = self.transaction;
            vc.isEditing = YES;
            [self.navigationController pushViewController:vc animated:YES];
        }
            break;
    }
}


#pragma mark — 初始化页面
- (void)setupView
{
    self.title = @"驳回单视频播放";
    self.view.backgroundColor = [UIColor whiteColor];
    
    [self.webView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.view);
    }];
    
    if (@available(iOS 9.0, *)) {
        self.webView.customUserAgent = @"iphone";
    }
    self.webView.navigationDelegate = self;
    
    [WKWebViewJavascriptBridge enableLogging];
    _bridge = [WKWebViewJavascriptBridge bridgeForWebView:self.webView];
    [_bridge setWebViewDelegate:self];
    
    __weak typeof(self) weakSelf = self;
    
    [_bridge registerHandler:@"waitDealsInfo" handler:^(id data, WVJBResponseCallback responseCallback) {
        [weakSelf pushToTransactionViewController];
    }];
    
    NSURL *url = [NSURL URLWithString:[[YcoreConfiguration sharedInstance] rejectedTransactionWebUrl]];
    NSURLRequest *request = [NSURLRequest requestWithURL:url];
    [self.webView loadRequest:request];
    
    [self.bridge callHandler:@"initWaitDealVideo" data:self.transaction.businessKey responseCallback:^(id responseData) {
        
    }];
}


-(void)webView:(WKWebView *)webView didReceiveAuthenticationChallenge:(NSURLAuthenticationChallenge *)challenge completionHandler:(void (^)(NSURLSessionAuthChallengeDisposition, NSURLCredential * _Nullable))completionHandler {
    if ([challenge.protectionSpace.authenticationMethod isEqualToString:NSURLAuthenticationMethodServerTrust]) {
        NSURLCredential *card = [[NSURLCredential alloc]initWithTrust:challenge.protectionSpace.serverTrust];
        completionHandler(NSURLSessionAuthChallengeUseCredential,card);
    }
}

- (void)webView:(WKWebView *)webView didFailNavigation:(WKNavigation *)navigation withError:(NSError *)error {
    NSString *errMsg = [NSString stringWithFormat:@"加载业务单失败:%@",error.localizedDescription];
    [YcoreMessageAlert alert].title(@"提示").message(errMsg).cancelAction(@"确定", ^{
        
    }).showAction();
}
//-(void)webView:(WKWebView *)webView didCommitNavigation:(WKNavigation *)navigation {
//    
//}


-(void)clearWebViewCache {
    
    if (@available(iOS 9.0, *)) {
        NSSet *websiteDataTypes = [WKWebsiteDataStore allWebsiteDataTypes];
        NSDate *dateFrom = [NSDate dateWithTimeIntervalSince1970:0];
        [[WKWebsiteDataStore defaultDataStore] removeDataOfTypes:websiteDataTypes modifiedSince:dateFrom completionHandler:^{

        }];
    }
    NSString *libraryDir = NSSearchPathForDirectoriesInDomains(NSLibraryDirectory,NSUserDomainMask, YES)[0];
    NSString *bundleId  =  [[[NSBundle mainBundle] infoDictionary] objectForKey:@"CFBundleIdentifier"];
    NSString *webkitFolderInLib = [NSString stringWithFormat:@"%@/WebKit",libraryDir];
    NSString *webKitFolderInCaches = [NSString stringWithFormat:@"%@/Caches/%@/WebKit",libraryDir,bundleId];
    NSString *webKitFolderInCachesfs = [NSString stringWithFormat:@"%@/Caches/%@/fsCachedData",libraryDir,bundleId];
    NSError *error;
    /* iOS8.0 WebView Cache的存放路径 */
    [[NSFileManager defaultManager] removeItemAtPath:webKitFolderInCaches error:&error];
    [[NSFileManager defaultManager] removeItemAtPath:webkitFolderInLib error:nil];
    /* iOS7.0 WebView Cache的存放路径 */
    [[NSFileManager defaultManager] removeItemAtPath:webKitFolderInCachesfs error:&error];
}

#pragma mark - 懒加载
- (WKWebView *)webView {
    if (!_webView) {
        _webView = [[WKWebView alloc] init];
        [self.view addSubview:_webView];
    }
    return _webView;
}

@end
