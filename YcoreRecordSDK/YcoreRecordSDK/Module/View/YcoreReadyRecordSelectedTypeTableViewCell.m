//
//  YcoreReadyRecordSelectedTypeTableViewCell.m
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/4.
//

#import "YcoreReadyRecordSelectedTypeTableViewCell.h"
#import "YcoreButton.h"

static NSInteger ycoreRecordTypeBtn_tag = 100;

@interface YcoreReadyRecordSelectedTypeTableViewCell ()

@property (nonatomic,strong) UILabel *titleLab;

/** 不同录制模式按钮的标题 */
@property (nonatomic,strong) NSArray *btns;

@end

@implementation YcoreReadyRecordSelectedTypeTableViewCell

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        [self setupView];
    }
    return self;
}

- (void)setCurrentIndex:(NSInteger)currentIndex {
    if (_currentIndex == currentIndex) {
        return;
    }
    YcoreButton *currentBtn = [self.contentView viewWithTag:self.currentIndex + ycoreRecordTypeBtn_tag];
    if (currentBtn) {
        currentBtn.selected = NO;
    }
    
    YcoreButton *decBtn = [self.contentView viewWithTag:currentIndex + ycoreRecordTypeBtn_tag];
    if (decBtn) {
        decBtn.selected = YES;
    }
    _currentIndex = currentIndex;
}

- (void)btnClicked:(YcoreButton *)sender {
    NSInteger index = sender.tag - ycoreRecordTypeBtn_tag;
    if (self.currentIndex == index) {
        return;
    }
    
    YcoreButton *currentBtn = [self.contentView viewWithTag:self.currentIndex + ycoreRecordTypeBtn_tag];
    if (currentBtn) {
        currentBtn.selected = NO;
    }
    
    sender.selected = YES;
    
    _currentIndex = index;
    if (self.selectedBlock) {
        self.selectedBlock(index);
    }
}

#pragma mark — 初始化页面
- (void)setupView
{
    [self.titleLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(25);
        make.left.mas_equalTo(18);
        make.centerX.equalTo(self.contentView);
    }];
    
    [self addBtns];
}

- (void)addBtns {
    if (!self.btns.count) {
        NSArray *titles = @[@"本地录制（现场电子签约、现场纸质签约）", @"视频通话录制（远程电子签约）"];
        
        YcoreButton *preBtn = nil;
        self.currentIndex = 0;
        for (NSInteger i = 0; i < titles.count; i++) {
            YcoreButton *btn = [[YcoreButton alloc] init];
            btn.selected = self.currentIndex == i;
            btn.tag = ycoreRecordTypeBtn_tag + i;
            btn.imageSize = CGSizeMake(13, 13);
            btn.glw_font = [YcoreFont systemFontOfSize:14];
            [btn setTitle:titles[i] forState:UIControlStateNormal];
            [btn setTitleColor:ycore_ColorHex(@"#2A2A2A") forState:UIControlStateNormal];
            [btn setImage:[[YcoreResourcesBundleUtil sharedInstance] imageNamed:@"ycore_donut"] forState:UIControlStateNormal];
            [btn setImage:[[YcoreResourcesBundleUtil sharedInstance] imageNamed:@"ycore_donut_selected"] forState:UIControlStateSelected];
            [btn addTarget:self action:@selector(btnClicked:) forControlEvents:UIControlEventTouchUpInside];
            [self.contentView addSubview:btn];
            
            if (i == 0) {
                [btn mas_makeConstraints:^(MASConstraintMaker *make) {
                    make.top.equalTo(self.titleLab.mas_bottom).offset(25);
                    make.height.mas_equalTo(20);
                    make.left.mas_equalTo(18);
                }];
            }
            else {
                [btn mas_makeConstraints:^(MASConstraintMaker *make) {
                    make.height.equalTo(preBtn);
                    make.left.equalTo(preBtn.mas_left);
                    make.top.equalTo(preBtn.mas_bottom).mas_offset(15);
                    make.bottom.mas_equalTo(-25);

                }];
            }
            
            preBtn  =btn;
        }
    }
}

#pragma mark - 懒加载
- (UILabel *)titleLab {
    if (!_titleLab) {
        _titleLab = [[UILabel alloc] init];
        _titleLab.font = [YcoreFont systemFontOfSize:16];
        _titleLab.textColor = Ycore_MainColor;
        _titleLab.text = @"录制类型：";
        [self.contentView addSubview:_titleLab];
    }
    return _titleLab;
}

@end
