//
//  YcorePDFView.m
//  YcoreRecordSDK
//
//  Created by glw on 2021/7/6.
//

#import "YcorePDFView.h"
#import <Masonry.h>

@interface YcorePDFView ()<PDFViewDelegate>

@property (nonatomic,assign) BOOL isAddObserve;
@property (nonatomic,assign) NSInteger yc_currentPageNo;
@property (nonatomic,strong) UIScrollView *scrollView;
@property (nonatomic,strong) PDFView *pdfView;
@property (nonatomic,strong) NSDate *startLoadDate;
@property (nonatomic,assign) CGFloat fistPageOffsetY;
@property (nonatomic,assign) bool isAdjustingContentOffset;
@end

@implementation YcorePDFView

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        
        [self setupView];
        
        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(pageChange) name:PDFViewPageChangedNotification object:nil];
    }
    return self;
}

- (void)dealloc {
    [self removeObserver];
}

#pragma mark — Public

- (void)setUrl:(NSURL *)url {
    _url = url;
    self.startLoadDate = [NSDate date];
    self.pdfView.document = [[PDFDocument alloc] initWithURL:url];
    self.pdfView.autoScales = YES;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [self calculateMaximumContentOffset];
    });
}

- (void)goToPage:(NSInteger)pageNo {
    self.startLoadDate = nil;
    PDFPage *page = [self.pdfView.document pageAtIndex:pageNo];
    
    if (page) {
        NSLog(@"跳转 page = %ld", pageNo);
        [self.pdfView goToPage:page];
    }
}

- (NSInteger)currentPageNo {
    NSInteger page = 0;
    if (self.pdfView.currentPage && self.pdfView.document) {
        page = [self.pdfView.document indexForPage:self.pdfView.currentPage];
    }
    return page;
}

#pragma mark — 初始化页面
- (void)setupView
{
    [self.pdfView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self);
    }];
}

#pragma mark — Private

///添加观察者
- (void)addObserver {
    _isAddObserve = YES;
    [self.scrollView addObserver:self forKeyPath:@"contentOffset" options:NSKeyValueObservingOptionNew context:nil];
}

///移除观察者
- (void)removeObserver {
    if (_isAddObserve && self.scrollView) {
        [self.scrollView removeObserver:self forKeyPath:@"contentOffset" context:nil];
    }
}

///观察结果
- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary<NSKeyValueChangeKey,id> *)change context:(void *)context {
    if ([keyPath isEqualToString:@"contentOffset"]) {
        CGPoint offset = [change[NSKeyValueChangeNewKey] CGPointValue];
        NSLog(@" offset == %lf,self.fistPageOffsetY = %f", offset.y,self.fistPageOffsetY);
        if (self.didScrollBlock) {
            self.didScrollBlock(self.scrollView.contentSize, offset);
        }
        
       
        NSInteger pageNo = self.currentPageNo;
        if (self.yc_currentPageNo != pageNo) {
            self.yc_currentPageNo = pageNo;
            if (self.didChangeCurrentPageNoBlock) self.didChangeCurrentPageNoBlock(pageNo);
        }
        
        if (self.startLoadDate) {
            NSTimeInterval interval = [[NSDate date] timeIntervalSinceDate:self.startLoadDate];
            NSLog(@" interval == %lf", interval);
            NSLog(@" offset.y  == %lf  fistPageOffsetY == %lf", offset.y ,self.fistPageOffsetY);
            if (interval < 6 && offset.y != 0 && pageNo == 0) {
                if (offset.y > self.fistPageOffsetY) {
                    if (!self.isAdjustingContentOffset) {
                        self.isAdjustingContentOffset = YES;
                        [self.scrollView setContentOffset:CGPointMake(0, self.fistPageOffsetY)];
                        self.isAdjustingContentOffset = NO;

                    }
                }
            }
        }
    }
}

- (void)pageChange {
    NSLog(@"current page no == %ld", self.currentPageNo);
   
    if (self.didPageChangedCompletion) {
        self.didPageChangedCompletion(self.currentPageNo,self);
    }
}

- (void)calculateMaximumContentOffset {
    PDFPage *firstPage = [self.pdfView.document pageAtIndex:0];
    if (!firstPage) return;

    // 获取第一页的PDF矩形框
    CGRect pdfRect = [firstPage boundsForBox:kPDFDisplayBoxMediaBox];

    // 获取PDFView的可见矩形框
    CGRect visibleRect = self.pdfView.bounds;

    // 获取第一页的PDF内容矩形框
    CGRect firstPageRect = [self.pdfView convertRect:pdfRect fromPage:firstPage];

    // 计算最大偏移量
    CGFloat maxXOffset = MAX(0, CGRectGetWidth(firstPageRect) - CGRectGetWidth(visibleRect));
    CGFloat maxYOffset = MAX(0, CGRectGetHeight(firstPageRect) - CGRectGetHeight(visibleRect) );
    self.fistPageOffsetY = maxYOffset;
    NSLog(@"Maximum X Offset: %f, Maximum Y Offset: %f", maxXOffset, maxYOffset);
}

///屏蔽pdf超链跳转
- (void)PDFViewWillClickOnLink:(PDFView *)sender withURL:(NSURL *)url {
    
}



#pragma mark - 懒加载
- (PDFView *)pdfView {
    if (!_pdfView) {
        _pdfView = [[PDFView alloc] init];
        _pdfView.delegate = self;
        [self addSubview:_pdfView];
        
        for (UIView *subView in _pdfView.subviews) {
            if ([subView isKindOfClass:NSClassFromString(@"PDFScrollView")]) {
                self.scrollView = (UIScrollView *)subView;
                [self addObserver];
                break;
            }
        }
    }
    return _pdfView;
}
@end
