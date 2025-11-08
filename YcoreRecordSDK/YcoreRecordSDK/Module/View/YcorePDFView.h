//
//  YcorePDFView.h
//  YcoreRecordSDK
//
//  Created by glw on 2021/7/6.
//

#import <UIKit/UIKit.h>
#import <PDFKit/PDFKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface YcorePDFView : UIView

@property (nonatomic,strong) NSURL *url;
@property (nonatomic,assign, readonly) NSInteger currentPageNo;
@property (nonatomic,copy) void(^didScrollBlock)(CGSize contentSize, CGPoint offset);
@property (nonatomic,copy) void(^didChangeCurrentPageNoBlock)(NSInteger currentPageNo);
@property (nonatomic,copy) void(^didPageChangedCompletion)(NSInteger currentPageNo,YcorePDFView*pdfView);


- (void)goToPage:(NSInteger)pageNo;

@end

NS_ASSUME_NONNULL_END
