//
//  YcoreRecordTipLisWebCollectionViewCell.m
//  YcoreRecordSDK
//
//  Created by glw on 2021/4/25.
//

#import "YcoreRecordTipListWebCollectionViewCell.h"
#import <WebKit/WebKit.h>
#import <JavaScriptCore/JavaScriptCore.h>
#import <WKWebViewJavascriptBridge.h>
#import "YcoreEncryptUtil.h"

@interface YcoreRecordTipListWebCollectionViewCell ()<WKNavigationDelegate>

@property (nonatomic,strong) WKWebView *webView;
@property(nonatomic,strong) WKWebViewJavascriptBridge *bridge;
@property (nonatomic,copy) void(^signCompleteBlock)(NSString *signObjectId);
@property (nonatomic,copy) void(^commitSignBlock)(void);
@property (nonatomic,copy) void(^closeDialogBlock)(void);
@property (nonatomic,copy) void(^switchToNextBlock)(void);

@end

@implementation YcoreRecordTipListWebCollectionViewCell

- (void)setModel:(YcoreRecordTipListWebCollectionViewCellModel *)model {
    if (![model isKindOfClass:[YcoreRecordTipListWebCollectionViewCellModel class]]) {
        return;
    }
    [YcoreDeviceUtil clearWebViewCache];
    self.commitSignBlock = model.commitSignBlock;
    self.signCompleteBlock = model.signCompletionBlock;
    self.closeDialogBlock = model.closeDialogBlock;
    self.switchToNextBlock = model.switchToNextBlock;
    NSString *url = [YcoreEncryptUtil urlEncodeParamOfUrl:model.url];
    NSURLRequest *request = [NSURLRequest requestWithURL:[NSURL URLWithString:url]];
    [self.webView loadRequest:request];
}

#pragma mark — WKNavigationDelegate
-(void)webView:(WKWebView *)webView didReceiveAuthenticationChallenge:(NSURLAuthenticationChallenge *)challenge completionHandler:(void (^)(NSURLSessionAuthChallengeDisposition, NSURLCredential * _Nullable))completionHandler {
    if ([challenge.protectionSpace.authenticationMethod isEqualToString:NSURLAuthenticationMethodServerTrust]) {
        NSURLCredential *card = [[NSURLCredential alloc]initWithTrust:challenge.protectionSpace.serverTrust];
        completionHandler(NSURLSessionAuthChallengeUseCredential,card);
    }
}

-(void)webView:(WKWebView *)webView didFailLoadWithError:(NSError *)error {
    NSString *errMsg = [NSString stringWithFormat:@"web加载失败:%@",error.localizedDescription];
    NSLog(@"%@", errMsg);
//    [self.hud warningWithMessaege:errMsg];
}



#pragma mark - 懒加载
- (WKWebView *)webView {
    if (!_webView) {
        _webView = [[WKWebView alloc] init];
        [self.contentView addSubview:_webView];
        [_webView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self.contentView);
        }];
        
        [WKWebViewJavascriptBridge enableLogging];
        _bridge = [WKWebViewJavascriptBridge bridgeForWebView:_webView];
        [_bridge setWebViewDelegate:self];
        
        __weak typeof(self) weakSelf = self;
        ///关闭对话框
        [_bridge registerHandler:@"_commitSign" handler:^(id data, WVJBResponseCallback responseCallback) {
            if (weakSelf.commitSignBlock) weakSelf.commitSignBlock();
            else if (weakSelf.closeDialogBlock) weakSelf.closeDialogBlock();
        }];
        
        ///关闭对话框
        [_bridge registerHandler:@"signResult" handler:^(id data, WVJBResponseCallback responseCallback) {
            NSDictionary *dic = (NSDictionary *)data;
            if (weakSelf.signCompleteBlock && [dic valueForKey:@"signObjectId"]) {
                weakSelf.signCompleteBlock([dic valueForKey:@"signObjectId"]);
            }
            else if (weakSelf.closeDialogBlock) weakSelf.closeDialogBlock();
        }];
        
        ///关闭对话框
        [_bridge registerHandler:@"closeDialog" handler:^(id data, WVJBResponseCallback responseCallback) {
            if (weakSelf.closeDialogBlock) weakSelf.closeDialogBlock();
        }];
        
        ///关闭对话框并切换到下一个话术
        [_bridge registerHandler:@"switchToNext" handler:^(id data, WVJBResponseCallback responseCallback) {
            if (weakSelf.switchToNextBlock) weakSelf.switchToNextBlock();
        }];
        
    }
    return _webView;
}
@end

@implementation YcoreRecordTipListWebCollectionViewCellModel

- (instancetype)init {
    self = [super init];
    if (self) {
        self.cellHeight = 200;
        self.cellReuseIdentifier = @"YcoreRecordTipListWebCollectionViewCell";
    }
    return self;
}

@end
