//
//  YcoreRecordTipListDrawingBoardCollectionViewCell.m
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/12.
//

#import "YcoreRecordTipListDrawingBoardCollectionViewCell.h"
#import <Foundation/Foundation.h>
#import <WebKit/WebKit.h>

static NSInteger YcoreSignDrawingBoardView_Btn_Tag = 100;

@interface YcoreRecordTipListDrawingBoardCollectionViewCell ()

@property (nonatomic,strong) YcoreSignDrawingBoardView *signView;///暂时使用webview替换了
@property (nonatomic,strong) WKWebView *webView;


@end

@implementation YcoreRecordTipListDrawingBoardCollectionViewCell

- (void)setModel:(YcoreRecordTipListDrawingBoardCollectionViewCellModel *)model {
    if (![model isMemberOfClass:[YcoreRecordTipListDrawingBoardCollectionViewCellModel class]]) {
        return;
    }
    self.signView.hidden = NO;
    self.signView.confirmAction = model.confirmAction;
    self.signView.clearAction = model.clearAction;
    self.signView.cancelAction = model.cancelAction;
    [self.signView addSignView:model.signView];
}

#pragma mark - 懒加载
- (YcoreSignDrawingBoardView *)signView {
    if (!_signView) {
        _signView = [[YcoreSignDrawingBoardView alloc] init];
        [self.contentView addSubview:_signView];
        [_signView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self.contentView);
        }];
    }
    return _signView;
}

- (WKWebView *)webView {
    if (!_webView) {
        _webView = [[WKWebView alloc] init];
        [self.contentView addSubview:_webView];
        [_webView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self.contentView);
        }];
    }
    return _webView;
}

@end

@implementation YcoreRecordTipListDrawingBoardCollectionViewCellModel

- (instancetype)init {
    self = [super init];
    if (self) {
        self.cellReuseIdentifier = @"YcoreRecordTipListDrawingBoardCollectionViewCell";
    }
    return self;
}

@end

@interface YcoreSignDrawingBoardView ()

@property (nonatomic,strong) UIView *boardView;
@property (nonatomic,strong) UIButton *sureBtn;
@property (nonatomic,strong) UIButton *clearBtn;
@property (nonatomic,strong) UIButton *cancelBtn;

@end

@implementation YcoreSignDrawingBoardView

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self setupView];
    }
    return self;
}

- (void)addSignView:(UIView *)signView {
    [self.boardView addSubview:signView];
    [signView mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(1);
        make.left.mas_equalTo(1);
        make.centerX.and.centerY.equalTo(self.boardView);
    }];
}

- (void)btnClicked:(UIButton *)sender {
    NSInteger tag = sender.tag - YcoreSignDrawingBoardView_Btn_Tag;
    switch (tag) {
            ///确认
        case 0:
            if (self.confirmAction) self.confirmAction();
            break;
            ///清屏
        case 1:
            if (self.clearAction) self.clearAction();
            break;
            ///取消
        case 2:
            if (self.cancelAction) self.cancelAction();
            break;
            
        default:
            break;
    }
}

#pragma mark — 初始化页面
- (void)setupView
{
    [self.boardView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(10);
        make.left.mas_equalTo(5);
        make.centerX.equalTo(self);
    }];
    
    [self.clearBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(self);
        make.width.mas_equalTo(Ycore_Width(50));
        make.height.mas_equalTo(Ycore_Height(25));
        make.bottom.mas_equalTo(-Ycore_Height(15));
        make.top.equalTo(self.boardView.mas_bottom).offset(Ycore_Height(15));
    }];
    
    [self.sureBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.and.width.and.height.equalTo(self.clearBtn);
        make.right.equalTo(self.clearBtn.mas_left).offset(-Ycore_Width(10));
    }];
    
    [self.cancelBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.and.width.and.height.equalTo(self.clearBtn);
        make.left.equalTo(self.clearBtn.mas_right).offset(Ycore_Width(10));
    }];
}

#pragma mark - 懒加载
- (UIView *)boardView {
    if (!_boardView) {
        _boardView = [[UIView alloc] init];
        _boardView.layer.borderColor = ycore_ColorHex(@"#C2C2C2").CGColor;
        _boardView.layer.borderWidth = 1.0;
        [self addSubview:_boardView];
    }
    return _boardView;
}

- (UIButton *)sureBtn {
    if (!_sureBtn) {
        _sureBtn = [self createBtn];
        _sureBtn.tag = YcoreSignDrawingBoardView_Btn_Tag;
        [_sureBtn setTitle:@"确定" forState:UIControlStateNormal];
    }
    return _sureBtn;
}

- (UIButton *)clearBtn {
    if (!_clearBtn) {
        _clearBtn = [self createBtn];
        _clearBtn.tag = YcoreSignDrawingBoardView_Btn_Tag + 1;
        [_clearBtn setTitle:@"清屏" forState:UIControlStateNormal];
    }
    return _clearBtn;
}

- (UIButton *)cancelBtn {
    if (!_cancelBtn) {
        _cancelBtn = [self createBtn];
        _cancelBtn.tag = YcoreSignDrawingBoardView_Btn_Tag + 2;
        [_cancelBtn setTitle:@"取消" forState:UIControlStateNormal];
    }
    return _cancelBtn;
}

- (UIButton *)createBtn {
    UIButton *btn = [UIButton buttonWithType:UIButtonTypeCustom];
    btn.titleLabel.font = [YcoreFont systemFontOfSize:14];
    btn.backgroundColor = ycore_ColorHex(@"#F48823");
    btn.layer.cornerRadius = 5;
    btn.layer.masksToBounds = YES;
    [btn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    [btn addTarget:self action:@selector(btnClicked:) forControlEvents:UIControlEventTouchUpInside];
    [self addSubview:btn];
    return btn;
}

@end
