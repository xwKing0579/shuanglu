//
//  YcoreCertificateListTableViewCell.m
//  YcoreRecordSDK
//
//  Created by glw on 2022/11/24.
//

#import "YcoreCertificateListTableViewCell.h"

#import <SDWebImage.h>

@interface YcoreCertificateListTableViewCell ()

@property (nonatomic,strong) UIImageView *imgView;
@property (nonatomic,strong) UIImageView *cameraImgView;
@property (nonatomic,strong) UILabel *lab;

@end

@implementation YcoreCertificateListTableViewCell

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        [self setupView];
    }
    return self;
}

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

- (void)setModel:(YcoreCertificateModel *)model {
    _model = model;
    
    CGFloat wRate = 228/360.0;// imgView与cell的宽度比
    CGFloat hwRate = 147/228.0;// imgView的高宽比
    
    NSString *title = nil;
    NSString *placeholderImgName = nil;
    switch (model.type) {
        case YcoreCertificateType_IdCardFront:
            title = @"身份证人像面";
            placeholderImgName = @"ycore_certificate_list_id_card_face";
            break;
            
        case YcoreCertificateType_IdCardBack:
            title = @"身份证国徽面";
            placeholderImgName = @"ycore_certificate_list_id_card_emblem";
            break;
            
        case YcoreCertificateType_AcquisitionCard:
            wRate = 162/360.0;
            hwRate = 251/162.0;
            title = @"展业证件";
            placeholderImgName = @"ycore_certificate_list_acquisition";
            break;
            
        default:
            break;
    }
    
    self.lab.text = title;
    
    NSURL *url = nil;
    if (Ycore_ValidString(model.url)) url = [NSURL URLWithString:model.url];
    self.cameraImgView.hidden = url != nil;
    [self.imgView sd_setImageWithURL:url placeholderImage:[[YcoreResourcesBundleUtil sharedInstance] imageNamed:placeholderImgName]];
    
    [self.imgView mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(Ycore_Height(55));
        make.centerX.equalTo(self.contentView);
        make.width.equalTo(self.contentView).multipliedBy(wRate);
        make.height.equalTo(self.imgView.mas_width).multipliedBy(hwRate);
    }];
}

#pragma mark — 初始化页面
- (void)setupView
{
    CGFloat wRate = 228/360.0;// imgView与cell的宽度比
    CGFloat hwRate = 147/228.0;// imgView的高宽比
    [self.imgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(Ycore_Height(55));
        make.centerX.equalTo(self.contentView);
        make.width.equalTo(self.contentView).multipliedBy(wRate);
        make.height.equalTo(self.imgView.mas_width).multipliedBy(hwRate);
    }];
    
    [self.cameraImgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.centerY.equalTo(self.imgView);
        make.width.height.mas_equalTo(Ycore_Height(40));
    }];
    
    [self.lab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.left.bottom.equalTo(self.contentView);
        make.top.equalTo(self.imgView.mas_bottom).offset(15);
    }];
}

#pragma mark - 懒加载
- (UIImageView *)imgView {
    if (!_imgView) {
        _imgView = [[UIImageView alloc] init];
        _imgView.contentMode = UIViewContentModeScaleAspectFit;
        [self.contentView addSubview:_imgView];
    }
    return _imgView;
}

- (UIImageView *)cameraImgView {
    if (!_cameraImgView) {
        _cameraImgView = [[UIImageView alloc] init];
        _cameraImgView.contentMode = UIViewContentModeScaleAspectFit;
        _cameraImgView.image = [[YcoreResourcesBundleUtil sharedInstance] imageNamed:@"ycore_certificate_camera"];
        [self.contentView addSubview:_cameraImgView];
    }
    return _cameraImgView;
}

- (UILabel *)lab {
    if (!_lab) {
        _lab = [[UILabel alloc] init];
        _lab.textColor = Ycore_TextColor_Title;
        _lab.font = [YcoreFont systemFontOfSize:15];
        _lab.textAlignment = NSTextAlignmentCenter;
        [self.contentView addSubview:_lab];
    }
    return _lab;
}

@end
