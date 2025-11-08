//
//  YcoreDefaultPagesView.m
//  YcoreRecordSDK
//
//  Created by glw on 2020/12/29.
//

#import "YcoreDefaultPagesView.h"
#import "YcoreButton.h"

@interface YcoreDefaultPagesView ()

@property (nonatomic,strong) YcoreButton *contentView;

@end

@implementation YcoreDefaultPagesView

-(instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        self.backgroundColor = [UIColor clearColor];
        self.contentView.backgroundColor = [UIColor clearColor];
        [self.contentView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self);
        }];
    }
    return self;
}

#pragma mark - 懒加载
- (YcoreButton *)contentView
{
    if (!_contentView) {
        _contentView = [[YcoreButton alloc] init];
        _contentView.imageSize = CGSizeMake(Ycore_Width(140), Ycore_Width(140));
        _contentView.glw_font = [YcoreFont systemFontOfSize:15];
        _contentView.aligmentType = YcoreButtonContentAligmentTypeCenter;
        _contentView.layoutType = YcoreButtonContentLayoutTypeTopImage;
        [_contentView setTitle:@"暂无内容" forState:UIControlStateNormal];
        [_contentView setTitleColor:[UIColor blackColor] forState:UIControlStateNormal];
        _contentView.userInteractionEnabled = NO;
        [self addSubview:_contentView];
    }
    return _contentView;
}

-(void)setTitle:(NSString *)title
{
    [self.contentView setTitle:title forState:UIControlStateNormal];
}

-(void)setImage:(UIImage *)image
{
    _image = image;
    [self.contentView setImage:image forState:UIControlStateNormal];
}


@end
