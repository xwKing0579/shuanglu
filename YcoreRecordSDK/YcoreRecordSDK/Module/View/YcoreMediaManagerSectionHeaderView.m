//
//  YcoreMediaManagerSectionHeaderView.m
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/4.
//

#import "YcoreMediaManagerSectionHeaderView.h"
#import "UIColor+YcoreAdd.h"
#import "YcoreRecordSDKDef.h"
#import "YcoreResourcesBundleUtil.h"
#import <Masonry/Masonry.h>

@interface YcoreMediaManagerSectionHeaderView ()

@property (nonatomic,strong) UIImageView *imageView;
@property (nonatomic,strong) UILabel *titleLab;

@end

@implementation YcoreMediaManagerSectionHeaderView

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self setupView];
    }
    return self;
}

- (void)setTitle:(NSString *)title {
    self.titleLab.text = title;
}

#pragma mark — 初始化页面
- (void)setupView
{
    [self.imageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self);
        make.left.mas_equalTo(10);
        make.width.mas_equalTo(2);
        make.height.mas_equalTo(12);
    }];
    
    [self.titleLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self);
        make.left.mas_equalTo(20);
        make.right.mas_equalTo(-10);
    }];
    
    NSString *title = @"视频信息";
    NSString *detail = @"(必填)";
    NSMutableAttributedString *muStr = [[NSMutableAttributedString alloc] initWithString:[NSString stringWithFormat:@"%@%@", title, detail]];
    NSRange detailRange = [muStr.string rangeOfString:detail];
    if (detailRange.length) {
        [muStr addAttributes:@{NSFontAttributeName : [YcoreFont systemFontOfSize:8]} range:detailRange];
    }
    self.titleLab.attributedText = [muStr copy];
}

#pragma mark - 懒加载
-(UIImageView *)imageView {
    if (!_imageView) {
        _imageView = [[UIImageView alloc] initWithImage:[[YcoreResourcesBundleUtil sharedInstance] imageNamed:@"ycore_list_header_adorn"]];
        _imageView.contentMode = UIViewContentModeScaleAspectFit;
        [self addSubview:_imageView];
    }
    return _imageView;
}

- (UILabel *)titleLab {
    if (!_titleLab) {
        _titleLab = [[UILabel alloc] init];
        _titleLab.font = [YcoreFont systemFontOfSize:15];
        _titleLab.textColor = Ycore_TextColor_Title;
        [self addSubview:_titleLab];
    }
    return _titleLab;
}
@end
