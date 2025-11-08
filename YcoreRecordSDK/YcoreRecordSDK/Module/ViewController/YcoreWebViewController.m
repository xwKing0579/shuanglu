//
//  YcoreWebViewController.m
//  YcoreRecordSDK
//
//  Created by glw on 2021/4/22.
//

#import "YcoreWebViewController.h"
#import <WebKit/WebKit.h>
#import "YcoreConfiguration+URL.h"
#import "YcoreDeviceUtil.h"
#import <WKWebViewJavascriptBridge.h>

@interface YcoreWebViewController ()<WKNavigationDelegate, WKUIDelegate>

@property (nonatomic,strong) WKWebView *webView;

// 加载进度条
@property (nonatomic,strong) UIProgressView * progressView;
@property (nonatomic,assign) double lastProgress;

@end

@implementation YcoreWebViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    
    ///清除web缓存
    [YcoreDeviceUtil clearWebViewCache];
    
    NSString *url = nil;
    NSString *title = nil;
    switch (self.type) {
        case YcoreWebUrlType_UpdateContent:
            title = @"更新内容";
            url = [YcoreConfiguration sharedInstance].updateContentWebUrl;
            break;
//        case YcoreWebUrlType_RecordRule:
//            title = @"双录规则";
//            url = [YcoreConfiguration sharedInstance].recordRuleWebUrl;
//            break;
        case YcoreWebUrlType_Question:
            title = @"常见问题";
            url = [YcoreConfiguration sharedInstance].commonQuestionWebUrl;
            break;
        case YcoreWebUrlType_Protocol:
            title = @"隐私策略";
            url = [YcoreConfiguration sharedInstance].protocolWebUrl;
            break;
            
        default:
            title = self.title;
            url = self.url;
            break;
    }
    self.title = title;
    NSURLRequest *request = [NSURLRequest requestWithURL:[NSURL URLWithString:url]];
    [self.webView loadRequest:request];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self addObserver];
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    [self removeObserver];
}

- (void)backBtnClicked {
    [self.webView stopLoading];
    if ([self.webView canGoBack]) {
        [self.webView goBack];
    }else{
        [super backBtnClicked];
    }
}

- (void)addObserver {
    [self.webView addObserver:self forKeyPath:@"estimatedProgress" options:NSKeyValueObservingOptionNew context:nil];
}

- (void)removeObserver {
    [self.webView removeObserver:self forKeyPath:@"estimatedProgress"];
}

#pragma mark --进度条
-(void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary<NSKeyValueChangeKey,id> *)change context:(void *)context {
    [self updateProgress:_webView.estimatedProgress];
}
#pragma mark -  更新进度条
-(void)updateProgress:(double)progress{
    self.progressView.alpha = 1;
    if(progress > _lastProgress){
        [self.progressView setProgress:self.webView.estimatedProgress animated:YES];
    }else{
        [self.progressView setProgress:self.webView.estimatedProgress];
    }
    self.lastProgress = progress;
    if (progress >= 1) {
        Ycore_WeakSelf(self)
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            weakself.progressView.alpha = 0;
            [weakself.progressView setProgress:0];
            weakself.lastProgress = 0;
        });
    }
}

#pragma mark --navigation delegate
-(void)webView:(WKWebView *)webView didFinishNavigation:(WKNavigation *)navigation {
    NSLog(@"webView title = %@", webView.title);
}

- (void)webView:(WKWebView *)webView didFailNavigation:(WKNavigation *)navigation withError:(NSError *)error {
    NSLog(@"%@", error);
}

#pragma mark — UI delegate
-(WKWebView *)webView:(WKWebView *)webView createWebViewWithConfiguration:(WKWebViewConfiguration *)configuration forNavigationAction:(WKNavigationAction *)navigationAction windowFeatures:(WKWindowFeatures *)windowFeatures
{
    NSLog(@"createWebViewWithConfiguration");
    if (!navigationAction.targetFrame.isMainFrame) {
        [webView loadRequest:navigationAction.request];
    }
    return nil;
}

#pragma mark - 懒加载
- (WKWebView *)webView {
    if (!_webView) {
        _webView = [[WKWebView alloc] init];
        _webView.navigationDelegate = self;
        _webView.UIDelegate = self;
        [self.view addSubview:_webView];
        [_webView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self.view);
        }];
    }
    return _webView;
}

- (UIProgressView *)progressView {
    if (!_progressView) {
        _progressView = [[UIProgressView alloc]initWithProgressViewStyle:UIProgressViewStyleDefault];
        _progressView.tintColor = Ycore_MainColor;
        _progressView.trackTintColor = [UIColor clearColor];
        _progressView.frame = CGRectMake(0, 0, self.view.bounds.size.width, 3.0);
        [self.webView addSubview:_progressView];
    }
    return _progressView;
}
@end
