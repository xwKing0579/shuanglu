//
//  YcoreTextNoticeView.m
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/5.
//

#import "YcoreTextNoticeView.h"

@interface YcoreTextNoticeView ()

@property (nonatomic,strong) UILabel *titleLab;
@property (nonatomic,strong) UITextView *noticeView;

@end

@implementation YcoreTextNoticeView

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self setupView];
    }
    return self;
}

- (void)setTitle:(NSString *)title {
    _title = title;
    self.titleLab.text = title;
}

- (void)setNotice:(NSAttributedString *)notice{
    _notice = notice;
    self.noticeView.attributedText = notice;
}

#pragma mark — 初始化页面
- (void)setupView
{
    [self.titleLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(15);
        make.left.mas_equalTo(4);
        make.centerX.equalTo(self);
    }];
    
    [self.noticeView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.titleLab.mas_bottom).offset(15);
        make.bottom.equalTo(self);
        make.left.and.right.equalTo(self.titleLab);
    }];
    
    [self.noticeView setContentHuggingPriority:UILayoutPriorityFittingSizeLevel forAxis:UILayoutConstraintAxisVertical];
    [self.noticeView setContentCompressionResistancePriority:UILayoutPriorityFittingSizeLevel forAxis:UILayoutConstraintAxisVertical];
}

#pragma mark - 懒加载
- (UILabel *)titleLab {
    if (!_titleLab) {
        _titleLab = [[UILabel alloc] init];
        _titleLab.font = [YcoreFont systemFontOfSize:14];
        _titleLab.textColor = Ycore_MainColor;
        _titleLab.textAlignment = NSTextAlignmentCenter;
        [self addSubview:_titleLab];
    }
    return _titleLab;
}

- (UITextView *)noticeView {
    if (!_noticeView) {
        _noticeView = [[UITextView alloc] init];
        _noticeView.font = [YcoreFont systemFontOfSize:12];
        _noticeView.backgroundColor = [UIColor clearColor];
        _noticeView.textColor = Ycore_TextColor_SubContent;
        _noticeView.editable = NO;
        _noticeView.showsVerticalScrollIndicator = NO;
        [self addSubview:_noticeView];
    }
    return _noticeView;
}
@end
