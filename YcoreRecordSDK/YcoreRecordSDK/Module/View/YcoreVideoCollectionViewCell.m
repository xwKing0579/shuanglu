//
//  YcoreVideoCollectionViewCell.m
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/4.
//

#import "YcoreVideoCollectionViewCell.h"
#import "YcoreButton.h"
#import "YcorePresentationLabel.h"

///util
#import "YcoreFileUtil.h"
#import "YcoreDateUtil.h"
#import "YcoreStringUtil.h"
#import "YcoreResourcesBundleUtil.h"

@interface YcoreVideoCollectionViewCell ()

@property (nonatomic,strong) UIView *bgView;

/** 视频缩略图 */
@property (nonatomic,strong) UIImageView *posterImageView;
/** 播放 */
@property (nonatomic,strong) YcoreButton *playerBtn;
/** 续录 */
@property (nonatomic,strong) UIButton *continueRecordBtn;
/** 删除 */
@property (nonatomic,strong) UIButton *deleteBtn;
/** 视频时长 */
@property (nonatomic,strong) YcorePresentationLabel *durationLab;
/** 视频文件大小 */
@property (nonatomic,strong) YcorePresentationLabel *fileSizeLab;
/** 录制时间 */
@property (nonatomic,strong) YcorePresentationLabel *recordTimeLab;

@end

@implementation YcoreVideoCollectionViewCell

+ (CGFloat)cellHeight {
    return [self posterImageViewTop] + [self posterImageViewHeight] + [self posterImageViewAndDeleteBtnMargin] + [self deleteBtnHeight] + [self deleteBtnBottom];
}

+ (CGFloat)posterImageViewTop {
    return 12;//Ycore_Height(12);
}

+ (CGFloat)posterImageViewHeight {
    return Ycore_Height(60);
}

+ (CGFloat)posterImageViewAndDeleteBtnMargin {
    return 12;//Ycore_Height(13);
}

+ (CGFloat)deleteBtnHeight {
    return Ycore_Height(25);
}

+ (CGFloat)deleteBtnBottom {
    return 12;//Ycore_Height(13);
}


- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self setupView];
    }
    return self;
}

- (void)setFile:(YcoreFileBean *)file {
    
    ///缩略图
    NSString *thumbImagePath = [file getFullPosterPath];
    UIImage *thumbImage = [UIImage imageWithContentsOfFile:thumbImagePath];
    if (thumbImage) {
        self.posterImageView.image = thumbImage;
    }
    else {
        self.posterImageView.image = [[YcoreResourcesBundleUtil sharedInstance] imageNamed:@"ycore_video_default_thumb"];
    }
    
    self.durationLab.detailLab.text = [YcoreStringUtil stringFromTimeInterval:file.videoDuration];
    self.fileSizeLab.detailLab.text = [NSByteCountFormatter stringFromByteCount:file.fileSize countStyle:NSByteCountFormatterCountStyleFile];;
    self.recordTimeLab.detailLab.text = [[YcoreDateUtil sharedInstance] stringFromDate:file.videoStartTime formatter:YcoreDateFormatterTypeDefault];
}

- (void)setShouldContinue:(BOOL)shouldContinue {
    _shouldContinue = shouldContinue;
    self.continueRecordBtn.hidden = !shouldContinue;
}

- (void)playerBtnClicked {
    if (self.playerBlock) self.playerBlock();
}

- (void)deleteBtnClicked {
    if (self.deleteBlock) self.deleteBlock();
}

- (void)continueRecordBtnClicked {
    if (self.continueRecordBlock) self.continueRecordBlock();
}

#pragma mark — 初始化页面
- (void)setupView
{
    [self.bgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.and.centerY.and.height.equalTo(self.contentView);
        make.left.mas_equalTo(8);
    }];
    
    [self.posterImageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo([[self class] posterImageViewTop]);
        make.left.mas_equalTo(18);
        make.height.mas_equalTo([[self class] posterImageViewHeight]);
        make.width.equalTo(self.posterImageView.mas_height);
    }];
    
    [self.playerBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.posterImageView);
    }];
    
    [self.durationLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.posterImageView);
        make.left.equalTo(self.posterImageView.mas_right).offset(18);
        make.right.mas_equalTo(-18);
    }];
    
    [self.fileSizeLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.posterImageView);
        make.left.and.right.equalTo(self.durationLab);
    }];
    
    [self.recordTimeLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(self.posterImageView);
        make.left.and.right.equalTo(self.durationLab);
    }];
    
    [self.deleteBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(self.durationLab);
        make.bottom.mas_equalTo(-[[self class] deleteBtnBottom]);
        make.width.equalTo(self.deleteBtn.mas_height).multipliedBy(2.0);
        make.height.mas_equalTo([[self class] deleteBtnHeight]);
    }];
    
    [self.continueRecordBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.height.centerY.equalTo(self.deleteBtn);
        make.right.equalTo(self.deleteBtn.mas_left).offset(-15);
    }];
}

#pragma mark - 懒加载
- (UIView *)bgView {
    if (!_bgView) {
        _bgView = [[UIView alloc] init];
        _bgView.backgroundColor = [UIColor whiteColor];
        [self.contentView addSubview:_bgView];
    }
    return _bgView;
}

- (UIImageView *)posterImageView {
    if (!_posterImageView) {
        _posterImageView = [[UIImageView alloc] init];
        _posterImageView.backgroundColor = Ycore_BGColor;
        _posterImageView.contentMode = UIViewContentModeScaleAspectFill;
        _posterImageView.clipsToBounds = YES;
        [self.contentView addSubview:_posterImageView];
    }
    return _posterImageView;
}

- (YcoreButton *)playerBtn {
    if (!_playerBtn) {
        _playerBtn = [[YcoreButton alloc] init];
        _playerBtn.imageSize = CGSizeMake(Ycore_Height(15), Ycore_Height(15));
        _playerBtn.aligmentType = YcoreButtonContentAligmentTypeCenter;
        [_playerBtn setImage:[[YcoreResourcesBundleUtil sharedInstance] imageNamed:@"ycore_media_video_player"] forState:UIControlStateNormal];
        [_playerBtn addTarget:self action:@selector(playerBtnClicked) forControlEvents:UIControlEventTouchUpInside];
        [self.contentView addSubview:_playerBtn];
    }
    return _playerBtn;
}

- (UIButton *)continueRecordBtn {
    if (!_continueRecordBtn) {
        _continueRecordBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        _continueRecordBtn.backgroundColor = ycore_ColorHex(@"#FFF4F4");
        _continueRecordBtn.layer.borderColor = Ycore_MainColor.CGColor;
        _continueRecordBtn.layer.borderWidth = 1.0;
        _continueRecordBtn.titleLabel.font = [YcoreFont systemFontOfSize:10];
        [_continueRecordBtn setTitle:@"续录" forState:UIControlStateNormal];
        [_continueRecordBtn setTitleColor:Ycore_MainColor forState:UIControlStateNormal];
        [_continueRecordBtn addTarget:self action:@selector(continueRecordBtnClicked) forControlEvents:UIControlEventTouchUpInside];
        [self.contentView addSubview:_continueRecordBtn];
    }
    return _continueRecordBtn;
}

- (UIButton *)deleteBtn {
    if (!_deleteBtn) {
        _deleteBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        _deleteBtn.backgroundColor = ycore_ColorHex(@"#FFF4F4");
        _deleteBtn.layer.borderColor = Ycore_MainColor.CGColor;
        _deleteBtn.layer.borderWidth = 1.0;
        _deleteBtn.titleLabel.font = [YcoreFont systemFontOfSize:10];
        [_deleteBtn setTitle:@"删除" forState:UIControlStateNormal];
        [_deleteBtn setTitleColor:Ycore_MainColor forState:UIControlStateNormal];
        [_deleteBtn addTarget:self action:@selector(deleteBtnClicked) forControlEvents:UIControlEventTouchUpInside];
        [self.contentView addSubview:_deleteBtn];
    }
    return _deleteBtn;
}

- (YcorePresentationLabel *)durationLab {
    if (!_durationLab) {
        _durationLab = [[YcorePresentationLabel alloc] init];
        _durationLab.titleWidth = Ycore_Width(60);
        _durationLab.titleLab.font = [YcoreFont systemFontOfSize:10];
        _durationLab.detailLab.font = [YcoreFont systemFontOfSize:10];
        _durationLab.titleLab.textColor = ycore_ColorHex(@"#727272");
        _durationLab.detailLab.textColor = ycore_ColorHex(@"#262626");
        _durationLab.titleLab.text = @"录制时长：";
        _durationLab.detailLab.text = @"00:09:00";
        [self.contentView addSubview:_durationLab];
    }
    return _durationLab;
}

- (YcorePresentationLabel *)fileSizeLab {
    if (!_fileSizeLab) {
        _fileSizeLab = [[YcorePresentationLabel alloc] init];
        _fileSizeLab.titleWidth = Ycore_Width(60);
        _fileSizeLab.titleLab.font = [YcoreFont systemFontOfSize:10];
        _fileSizeLab.detailLab.font = [YcoreFont systemFontOfSize:10];
        _fileSizeLab.titleLab.textColor = ycore_ColorHex(@"#727272");
        _fileSizeLab.detailLab.textColor = ycore_ColorHex(@"#262626");
        _fileSizeLab.titleLab.text = @"文件大小：";
        _fileSizeLab.detailLab.text = @"304.0MB";
        [self.contentView addSubview:_fileSizeLab];
    }
    return _fileSizeLab;
}

- (YcorePresentationLabel *)recordTimeLab {
    if (!_recordTimeLab) {
        _recordTimeLab = [[YcorePresentationLabel alloc] init];
        _recordTimeLab.titleWidth = Ycore_Width(60);
        _recordTimeLab.titleLab.font = [YcoreFont systemFontOfSize:10];
        _recordTimeLab.detailLab.font = [YcoreFont systemFontOfSize:10];
        _recordTimeLab.titleLab.textColor = ycore_ColorHex(@"#727272");
        _recordTimeLab.detailLab.textColor = ycore_ColorHex(@"#262626");
        _recordTimeLab.titleLab.text = @"录制时间：";
        _recordTimeLab.detailLab.text = @"2021-01-21 12:12:12";
        [self.contentView addSubview:_recordTimeLab];
    }
    return _recordTimeLab;
}

@end
