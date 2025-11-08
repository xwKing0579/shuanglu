//
//  YcoreStartRecordCollectionViewCell.m
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/4.
//

#import "YcoreStartRecordCollectionViewCell.h"
#import "YcoreButton.h"

@interface YcoreStartRecordCollectionViewCell ()

@property (nonatomic,strong) YcoreButton *startRecordBtn;

@end

@implementation YcoreStartRecordCollectionViewCell

+ (CGFloat)cellHeight {
    return [self imageHeight] + [self imageAndTextMargin] + [self textFont].lineHeight;
}

+ (CGFloat)imageHeight {
    return MIN(Ycore_ScreenWidth, Ycore_ScreenHeight) * 123/360.0;;
}

+ (CGFloat)imageAndTextMargin {
    return 35;
}

+ (UIFont *)textFont {
    return [YcoreFont systemFontOfSize:15];
}

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self setupView];
    }
    return self;
}

- (void)startRecordBtnClicked {
    if (self.startRecordBlock) {
        self.startRecordBlock();
    }
}

#pragma mark — 初始化页面
- (void)setupView
{
    [self.startRecordBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.contentView);
    }];
}

#pragma mark - 懒加载
- (YcoreButton *)startRecordBtn {
    if (!_startRecordBtn) {
        _startRecordBtn = [[YcoreButton alloc] init];
        CGFloat width = [[self class] imageHeight];
        _startRecordBtn.imageSize = CGSizeMake(width, width);
        _startRecordBtn.glw_font = [[self class] textFont];
        _startRecordBtn.margin = [[self class] imageAndTextMargin];
        _startRecordBtn.aligmentType = YcoreButtonContentAligmentTypeCenter;
        _startRecordBtn.layoutType = YcoreButtonContentLayoutTypeTopImage;
        [_startRecordBtn setTitle:@"点击录制按钮进行视频录制" forState:UIControlStateNormal];
        [_startRecordBtn setTitleColor:ycore_ColorHex(@"#727272") forState:UIControlStateNormal];
        [_startRecordBtn setImage:[[YcoreResourcesBundleUtil sharedInstance] imageNamed:@"ycore_media_start_record"] forState:UIControlStateNormal];
        [_startRecordBtn addTarget:self action:@selector(startRecordBtnClicked) forControlEvents:UIControlEventTouchUpInside];
        [self.contentView addSubview:_startRecordBtn];
    }
    return _startRecordBtn;
}

@end
