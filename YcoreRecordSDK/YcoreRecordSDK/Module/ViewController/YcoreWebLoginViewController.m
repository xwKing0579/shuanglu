//
//  YcoreWebLoginViewController.m
//  YcoreRecordSDK
//
//  Created by glw on 2021/4/27.
//

#import "YcoreWebLoginViewController.h"
#import <WebKit/WebKit.h>
#import <WKWebViewJavascriptBridge.h>

@interface YcoreWebLoginViewController ()<WKNavigationDelegate>

@property (nonatomic,strong) WKWebView *webView;
@property(nonatomic,strong)WKWebViewJavascriptBridge *bridge;

@end

@implementation YcoreWebLoginViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    
    NSString *url = @"weblogin";
    NSURLRequest *reqest = [NSURLRequest requestWithURL:[NSURL URLWithString:url]];
    [self.webView loadRequest:reqest];
}

-(void)webView:(WKWebView *)webView didReceiveAuthenticationChallenge:(NSURLAuthenticationChallenge *)challenge completionHandler:(void (^)(NSURLSessionAuthChallengeDisposition, NSURLCredential * _Nullable))completionHandler {
    if ([challenge.protectionSpace.authenticationMethod isEqualToString:NSURLAuthenticationMethodServerTrust]) {
        NSURLCredential *card = [[NSURLCredential alloc]initWithTrust:challenge.protectionSpace.serverTrust];
        completionHandler(NSURLSessionAuthChallengeUseCredential,card);
    }
}

- (void)webView:(WKWebView *)webView didFailNavigation:(WKNavigation *)navigation withError:(NSError *)error {
    NSString *errMsg = [NSString stringWithFormat:@"加载业web页失败:%@",error.localizedDescription];
    [self.hud warningWithMessaege:errMsg];
}


#pragma mark - 懒加载
- (WKWebView *)webView {
    if (!_webView) {
        _webView = [[WKWebView alloc] init];
        [self.view addSubview:_webView];
        [_webView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self.view);
        }];
        
        [WKWebViewJavascriptBridge enableLogging];
        _bridge = [WKWebViewJavascriptBridge bridgeForWebView:_webView];
        [_bridge setWebViewDelegate:self];
        
        __weak typeof(self) weakSelf = self;
        ///
        [_bridge registerHandler:@"_commitSign" handler:^(id data, WVJBResponseCallback responseCallback) {
            
        }];
        
    }
    return _webView;
}

@end
