//
//  YcoreRecordTipPDFCollectionViewCell.m
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/11.
//

#import "YcoreRecordTipPDFCollectionViewCell.h"
#import "YcoreNotificationConfig.h"
#import "YcoreDeviceUtil.h"
#import "YcorePDFView.h"
#import <WebKit/WebKit.h>
#import <JavaScriptCore/JavaScriptCore.h>
#import <WKWebViewJavascriptBridge.h>

@interface YcoreRecordTipPDFCollectionViewCell ()

@property (nonatomic,strong) YcorePDFView *pdfView;
@property(nonatomic,strong) WKWebViewJavascriptBridge *bridge;
@property (nonatomic,strong) WKWebView *webView;
@property (nonatomic,strong) UIButton *refreshBtn;
@property (nonatomic,strong) UIButton *playBtn;
/** webView的contentsize */
@property (nonatomic,assign) CGSize contentSize;
/** pdfView是否滑动到底部 */
@property (nonatomic,assign) BOOL isScrollBottom;
/**
 是否为手动翻页
 *翻页方式有两种：1.手动滑动pdf翻页；2.代码执行翻页；
 */
@property (nonatomic,assign) BOOL isManualTurnPage;


/** 播报结束回调 */
@property (nonatomic,copy, readonly) void(^playFinishBlock)(void);

/** 刷新按钮点击回调 */
@property (nonatomic,copy) void(^refreshBlock)(void);
/** 播报按钮点击回调 */
@property (nonatomic,copy) void(^playBlock)(void);
/** 浏览完成回调 */
@property (nonatomic,copy) void(^browsedBlock)(BOOL isScrollBottom);
/** 翻页回调 */
@property (nonatomic,copy) void(^pageNoChangeBlock)(NSInteger currentPageNo);

@end

@implementation YcoreRecordTipPDFCollectionViewCell
{
    YcoreRecordTipPDFCollectionViewCellModel *_model;
}

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self setupView];
    }
    return self;
}

- (void)dealloc {
    [self removeNotification];
}

- (void)setModel:(YcoreRecordTipPDFCollectionViewCellModel *)model {
    [super setModel:model];
    if (![model isMemberOfClass:[YcoreRecordTipPDFCollectionViewCellModel class]]) {
        return;
    }
    _model = model;
    self.isScrollBottom = NO;
    self.isManualTurnPage = YES;
    [self updateBtn];
    self.refreshBlock = model.refreshBlock;
    self.playBlock = model.playBlock;
    self.browsedBlock = model.browsedBlock;
    self.pageNoChangeBlock = model.pageNoChangeBlock;
    
    self.pdfView.hidden = YES;
    self.webView.hidden = YES;
//    if ([[NSFileManager defaultManager] fileExistsAtPath:model.filePath]) {
//        self.pdfView.hidden = NO;
//        NSURL *url = [[NSURL alloc] initFileURLWithPath:model.filePath];
//        self.pdfView.url = url;
//    }
//    else if (Ycore_ValidString(model.webUrl)) {
//        self.webView.hidden = NO;
//        [self.webView loadRequest:[NSURLRequest requestWithURL:[NSURL URLWithString:model.webUrl]]];
//    }
    
    self.pdfView.hidden = NO;
    NSURL *url = [NSURL URLWithString:model.webUrl];
    self.pdfView.url = url;
    [self removeNotification];
    [self addNotification];
}




- (void)updateBtn {
    self.refreshBtn.hidden = !_model.refreshable;
    self.playBtn.hidden = !_model.playable;
    
    NSString *playImageName = _model.isTTS ? @"ycore_record_pop_pause" : @"ycore_record_pop_player";
    UIImage *playImage = [[YcoreResourcesBundleUtil sharedInstance] imageNamed:playImageName];
    UIImage *refreshImage = [[YcoreResourcesBundleUtil sharedInstance] imageNamed:@"ycore_record_pop_refresh"];
    
    [self.refreshBtn setImage:refreshImage forState:UIControlStateNormal];
    [self.playBtn setImage:playImage forState:UIControlStateNormal];
}

- (void)refreshBtnClicked {
    _model.isTTS = YES;
    [self updateBtn];
    if (self.refreshBlock) self.refreshBlock();
}

- (void)playBtnClicked {
    _model.isTTS = !_model.isTTS;
    [self updateBtn];
    if (self.playBlock) self.playBlock();
}

- (void)playStateChanged:(NSNotification *)notif {
    _model.isTTS = [notif.object boolValue];
    [self updateBtn];
}

- (void)turnPage:(NSNotification *)notif {
    self.isManualTurnPage = NO;
    NSInteger pageNo = [notif.object integerValue];
    [self.pdfView goToPage:pageNo];
}

- (void)addNotification {
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(playStateChanged:) name:YcoreRecordPDFVoiceContentPlayStateDidChangedNotification object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(turnPage:) name:YcoreRecordPDFTurnPageNotification object:nil];
}

- (void)removeNotification {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (void)updateIsScrollBottomWithContentSize:(CGSize)contentSize offset:(CGPoint)offset {
    CGSize size = self.pdfView.bounds.size;
    NSLog(@"self.pdfView.currentPageNo = %ld",(long)self.pdfView.currentPageNo);
//    if(!self.isUserAllowedToChangePage) {
//        [self.pdfView goToPage:1];
//        retu
//    }
    if (!self.isScrollBottom) {
        self.isScrollBottom = (floor(offset.y + size.height) >= floor(contentSize.height)) && contentSize.height > 0;
        if (self.isScrollBottom) {
            if (self.browsedBlock) self.browsedBlock(self.isScrollBottom);
        }
    }
}

#pragma mark — 初始化页面
- (void)setupView
{
    [self.pdfView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.contentView);
    }];
    
    [self.webView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.contentView);
    }];
    
    NSArray *btns = @[self.playBtn, self.refreshBtn];
    UIView *pre = self.contentView;
    for (NSInteger i = 0; i < btns.count; i++) {
        UIButton *btn = btns[i];
        [btn mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.width.and.height.mas_equalTo(Ycore_Height(30));
            make.top.mas_equalTo(10);
            if (i == 0) {
                make.left.equalTo(pre.mas_left).offset(10);
            }
            else {
                make.left.equalTo(pre.mas_right).offset(10);
            }
        }];
        pre = btn;
    }
}


#pragma mark - 懒加载
- (YcorePDFView *)pdfView {
    if (!_pdfView) {
        _pdfView = [[YcorePDFView alloc] init];
        [self.contentView addSubview:_pdfView];
        
        Ycore_WeakSelf(self)
        _pdfView.didScrollBlock = ^(CGSize contentSize, CGPoint offset) {
            [weakself updateIsScrollBottomWithContentSize:contentSize offset:offset];
        };
        
        _pdfView.didChangeCurrentPageNoBlock = ^(NSInteger currentPageNo) {
            if (weakself.pageNoChangeBlock && self.isManualTurnPage) {
                weakself.pageNoChangeBlock(currentPageNo);
                NSLog(@"PDF current page == %ld", currentPageNo);
            }
            weakself.isManualTurnPage = YES;
        };

    }
    return _pdfView;
}

- (WKWebView *)webView {
    if (!_webView) {
        _webView = [[WKWebView alloc] init];
        [self.contentView addSubview:_webView];
        
        [WKWebViewJavascriptBridge enableLogging];
        _bridge = [WKWebViewJavascriptBridge bridgeForWebView:_webView];
        [_bridge setWebViewDelegate:self];
        
        __weak typeof(self) weakSelf = self;
        ///关闭对话框
        [_bridge registerHandler:@"confirm" handler:^(id data, WVJBResponseCallback responseCallback) {
            if (weakSelf.browsedBlock) weakSelf.browsedBlock(YES);
        }];
    }
    return _webView;
}

- (UIButton *)refreshBtn {
    if (!_refreshBtn) {
        _refreshBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        _refreshBtn.tintColor = [UIColor grayColor];
        [_refreshBtn addTarget:self action:@selector(refreshBtnClicked) forControlEvents:UIControlEventTouchUpInside];
        [self.contentView addSubview:_refreshBtn];
    }
    return _refreshBtn;
}

- (UIButton *)playBtn {
    if (!_playBtn) {
        _playBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        _playBtn.tintColor = [UIColor grayColor];
        [_playBtn addTarget:self action:@selector(playBtnClicked) forControlEvents:UIControlEventTouchUpInside];
        [self.contentView addSubview:_playBtn];
    }
    return _playBtn;
}
@end

@implementation YcoreRecordTipPDFCollectionViewCellModel

- (instancetype)init {
    self = [super init];
    if (self) {
        self.cellHeight = 200;
        self.cellReuseIdentifier = @"YcoreRecordTipPDFCollectionViewCell";
    }
    return self;
}

@end
