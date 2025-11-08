//
//  YcoreVideoPlayerViewController.m
//  YcoreRecordSDK
//
//  Created by glw on 2020/12/31.
//

#import "YcoreVideoPlayerViewController.h"
#import <AVFoundation/AVFoundation.h>

@interface YcoreVideoPlayerViewController ()

@property(nonatomic,strong)UIView *topContainerView;
@property(nonatomic,strong)UIView *bottomContainerView;
@property(nonatomic,strong)UIButton *backBtn;
@property(nonatomic,strong)UILabel *titleLabel;
@property(nonatomic,strong)UIButton *startPauseBtn;
@property(nonatomic,strong)UILabel *currentTimeLabel;
@property(nonatomic,strong)UILabel *totalTimeLabel;
@property(nonatomic,strong)UISlider *slider;
@property(nonatomic,strong)UIButton *restartBtn;


@property(nonatomic,strong)id timerObserverReturnObject;
@property(nonatomic,strong)AVPlayerLayer *playerLayer;

@property(nonatomic,assign)float currentSecond;
@property(nonatomic,assign)float videoTotalSecond;

@property (nonatomic,assign) CGFloat sliderValue;
@property (nonatomic,assign) CGPoint startPoint;

@end

@implementation YcoreVideoPlayerViewController

-(void)setupPlayer {
    NSURL *fileUrl = [NSURL fileURLWithPath:_filePath];
    AVPlayerItem *playerItem = [[AVPlayerItem alloc] initWithURL:fileUrl];
    AVPlayer *player = [[AVPlayer alloc] initWithPlayerItem:playerItem];
    _playerLayer = [AVPlayerLayer playerLayerWithPlayer:player];
    CGFloat screenWidth  = [UIScreen mainScreen].bounds.size.width;
    CGFloat screenHeight = [UIScreen mainScreen].bounds.size.height;
    _playerLayer.frame = CGRectMake(0, 0, screenWidth, screenHeight);
    [self.view.layer insertSublayer:_playerLayer atIndex:0];
    [player play];
    [self addPlayerItemTimeObserver];
}





-(void)setupControllView {
    self.view.backgroundColor = [UIColor blackColor];
    
    _topContainerView = [[UIView alloc] init];
    _bottomContainerView = [[UIView alloc] init];
    [self.view addSubview:_topContainerView];
    [self.view addSubview:_bottomContainerView];
    [_topContainerView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(self.view);
        make.leading.mas_equalTo(self.view);
        make.trailing.mas_equalTo(self.view);
        make.height.mas_equalTo(44);
    }];
    [_bottomContainerView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.mas_equalTo(self.view).offset(-44);
        make.leading.mas_equalTo(self.view);
        make.trailing.mas_equalTo(self.view);
        make.height.mas_equalTo(44);
    }];
    
    UIImageView *topShadowView = [[UIImageView alloc] init];
    topShadowView.image = [[YcoreResourcesBundleUtil sharedInstance] imageNamed:@"player_top_shadow"];
    [_topContainerView addSubview:topShadowView];
    [topShadowView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.mas_equalTo(_topContainerView);
    }];
    
    UIImageView *bottomShadowView = [[UIImageView alloc] init];
    bottomShadowView.contentMode = UIViewContentModeScaleAspectFill;
    bottomShadowView.image = [[YcoreResourcesBundleUtil sharedInstance] imageNamed:@"player_bottom_shadow"];
    [_bottomContainerView addSubview:bottomShadowView];
    [bottomShadowView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.mas_equalTo(_bottomContainerView);
    }];
    
    _backBtn = [[UIButton alloc] init];
    [_backBtn addTarget:self action:@selector(clickedBackBtn:) forControlEvents:UIControlEventTouchUpInside];
    [_backBtn setImage:[[YcoreResourcesBundleUtil sharedInstance] imageNamed:@"player_back"] forState:UIControlStateNormal];
    [_topContainerView addSubview:_backBtn];
    [_backBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.leading.mas_equalTo(_topContainerView);
        make.top.mas_equalTo(_topContainerView);
        make.bottom.mas_equalTo(_topContainerView);
        make.width.mas_equalTo(60);
    }];
    
    _titleLabel = [[UILabel alloc] init];
    _titleLabel.text = _videoTitle;
    _titleLabel.textColor = [UIColor whiteColor];
    _titleLabel.font = [YcoreFont systemFontOfSize:15];
    [_topContainerView addSubview:_titleLabel];
    [_titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.leading.mas_equalTo(_backBtn.mas_trailing);
        make.trailing.mas_equalTo(_topContainerView);
        make.top.mas_equalTo(_topContainerView);
        make.bottom.mas_equalTo(_topContainerView);
    }];
    
    _startPauseBtn = [[UIButton alloc] init];
    [_startPauseBtn addTarget:self action:@selector(clickedStartPauseBtn:) forControlEvents:UIControlEventTouchUpInside];
    [_startPauseBtn setImage:[[YcoreResourcesBundleUtil sharedInstance] imageNamed:@"player_pause"] forState:UIControlStateNormal];
    [_bottomContainerView addSubview:_startPauseBtn];
    [_startPauseBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(_bottomContainerView);
        make.leading.mas_equalTo(_bottomContainerView);
        make.bottom.mas_equalTo(_bottomContainerView);
        make.width.mas_equalTo(44);
    }];
    
    _currentTimeLabel = [[UILabel alloc] init];
    _currentTimeLabel.textColor = [UIColor whiteColor];
    _currentTimeLabel.textAlignment = NSTextAlignmentCenter;
    _currentTimeLabel.font = [YcoreFont systemFontOfSize:14];
    [_bottomContainerView addSubview: _currentTimeLabel];
    [_currentTimeLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(_bottomContainerView);
        make.bottom.mas_equalTo(_bottomContainerView);
        make.leading.mas_equalTo(_startPauseBtn.mas_trailing);
        make.width.mas_equalTo(60);
    }];
    
    _totalTimeLabel = [[UILabel alloc] init];
    _totalTimeLabel.textColor = [UIColor whiteColor];
    _totalTimeLabel.textAlignment = NSTextAlignmentCenter;
    _totalTimeLabel.font = [YcoreFont systemFontOfSize:14];
    [_bottomContainerView addSubview: _totalTimeLabel];
    [_totalTimeLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(_bottomContainerView);
        make.bottom.mas_equalTo(_bottomContainerView);
        make.trailing.mas_equalTo(_bottomContainerView);
        make.width.mas_equalTo(60);
    }];
    
    _slider = [[UISlider alloc] init];
    [_bottomContainerView addSubview:_slider];
    _slider.tintColor = [UIColor whiteColor];
    [_slider setThumbImage:[[YcoreResourcesBundleUtil sharedInstance] imageNamed:@"player_slider"] forState:UIControlStateNormal];
    [_slider addTarget:self action:@selector(changedSliderValue:) forControlEvents:UIControlEventValueChanged];
    [_slider addTarget:self action:@selector(beginDragSlider:) forControlEvents:UIControlEventTouchDown];
    [_slider addTarget:self action:@selector(endDragSlider:) forControlEvents:UIControlEventTouchUpInside];
    [_slider addTarget:self action:@selector(endDragSlider:) forControlEvents:UIControlEventTouchDragOutside];
    [_slider addTarget:self action:@selector(endDragSlider:) forControlEvents:UIControlEventTouchDragExit];
    [_slider addTarget:self action:@selector(endDragSlider:) forControlEvents:UIControlEventTouchUpOutside];
    [_slider addTarget:self action:@selector(endDragSlider:) forControlEvents:UIControlEventTouchCancel];
    [_slider mas_makeConstraints:^(MASConstraintMaker *make) {
        make.leading.mas_equalTo(_currentTimeLabel.mas_trailing);
        make.trailing.mas_equalTo(_totalTimeLabel.mas_leading);
        make.top.mas_equalTo(_bottomContainerView);
        make.bottom.mas_equalTo(_bottomContainerView);
    }];
    ////初始化值
    NSURL *fileUrl = [NSURL fileURLWithPath:_filePath];
    AVURLAsset *asset = [AVURLAsset assetWithURL:fileUrl];
    float second = CMTimeGetSeconds(asset.duration);
    _videoTotalSecond = second;
    _totalTimeLabel.text = [self getReadableTimeFromSecond:second];
    
    _slider.maximumValue = second;
    _slider.minimumValue = 0.0;
    
    UITapGestureRecognizer *tapGesture =  [[UITapGestureRecognizer alloc] init];
    [tapGesture addTarget:self action:@selector(clickedScreen:)];
    [self.view addGestureRecognizer:tapGesture];
    
    UIPanGestureRecognizer *panGesture = [[UIPanGestureRecognizer alloc] init];
    [panGesture addTarget:self action:@selector(panScreen:)];
    [self.view addGestureRecognizer:panGesture];
    
    _restartBtn  = [UIButton buttonWithType:UIButtonTypeCustom];
    [_restartBtn setImage:[[YcoreResourcesBundleUtil sharedInstance] imageNamed:@"player_restart"] forState:UIControlStateNormal];
    [self.view addSubview:_restartBtn];
    [_restartBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.center.mas_equalTo(self.view);
        make.width.mas_equalTo(40);
        make.height.mas_equalTo(60);
    }];
    [_restartBtn addTarget:self action:@selector(clickedRestartBtn:) forControlEvents:UIControlEventTouchUpInside];
    _restartBtn.hidden = YES;
}
#pragma mark - 生命周期
- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    [self setupControllView];
}

-(void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(willEnterBackground) name:UIApplicationDidEnterBackgroundNotification object:nil];
    [self setupPlayer];
}
-(void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
}
-(void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    //[self.navigationController setNavigationBarHidden:NO];
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

-(void)viewDidDisappear:(BOOL)animated {
    [super viewDidDisappear:animated];
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

#pragma mark — 横屏
-(BOOL)shouldAutorotate {
    return YES;
}

- (UIInterfaceOrientationMask)supportedInterfaceOrientations {
    return UIInterfaceOrientationMaskLandscapeRight;
}

- (UIInterfaceOrientation)preferredInterfaceOrientationForPresentation {
    return UIInterfaceOrientationLandscapeRight;
}



#pragma mark - 界面事件
-(void)clickedBackBtn:(UIButton *)sender {
    AVPlayer *player = _playerLayer.player;
    if(player != nil){
        player.rate = 0;
    }
    if(_timerObserverReturnObject != nil){
        [self removePlayerItemTimeObserver];
    }
    [self dismissViewControllerAnimated:YES completion:nil];
}

-(void)clickedStartPauseBtn:(UIButton *)sender {
    _restartBtn.hidden = YES;
    AVPlayer *player = _playerLayer.player;
    if(player != nil){
        if(player.rate == 0){
            if(_currentSecond >= _videoTotalSecond){
                [_playerLayer.player seekToTime:CMTimeMake(0, 1)];
            }
            player.rate = 1;
            [_startPauseBtn setImage:[[YcoreResourcesBundleUtil sharedInstance] imageNamed:@"player_pause"] forState:UIControlStateNormal];
        }else{
            player.rate = 0;
            [_startPauseBtn setImage:[[YcoreResourcesBundleUtil sharedInstance] imageNamed:@"player_play"] forState:UIControlStateNormal];
        }
    }
}

-(void)changedSliderValue:(UISlider *)sender {
    self.currentTimeLabel.text = [self getReadableTimeFromSecond:sender.value];
    CMTime time = CMTimeMake((int64_t)(sender.value), 1);
    AVPlayer *player = _playerLayer.player;
    [player cancelPendingPrerolls];
    [player seekToTime:time];
}

///开始拖动，停止播放
-(void)beginDragSlider:(UISlider *)sender {
    _playerLayer.player.rate = 0;
}

-(void)endDragSlider:(UISlider *)sender {
    AVPlayer *player = _playerLayer.player;
    if(player != nil){
        CMTime time = CMTimeMake((int64_t)(sender.value), 1);
        [player cancelPendingPrerolls];
        [player seekToTime:time];
        player.rate = 1.0;
    }
    ///结束后，又拖动进度条
    if(sender.value < _videoTotalSecond){
        _restartBtn.hidden = YES;
        [_startPauseBtn setImage:[[YcoreResourcesBundleUtil sharedInstance] imageNamed:@"player_pause"] forState:UIControlStateNormal];
    }
}

-(void)clickedScreen:(UIGestureRecognizer *)sender {
    CGPoint point = [sender locationInView:self.view];
    if(![self.topContainerView.layer containsPoint:point] && ![self.bottomContainerView.layer containsPoint:point]) {///点击在中间区域
        _topContainerView.hidden =  !_topContainerView.hidden;
        _bottomContainerView.hidden =  !_bottomContainerView.hidden;
    }
}

- (void)panScreen:(UIPanGestureRecognizer *)sender {
    CGPoint point = [sender locationInView:self.view];
    
    if (point.y > self.bottomContainerView.frame.origin.y) {
        
        _topContainerView.hidden =  YES;
        
        _bottomContainerView.hidden =  YES;
        
        return;
    }
    
    
    _topContainerView.hidden =  NO;
    
    _bottomContainerView.hidden =  NO;
    
    if (sender.state == UIGestureRecognizerStateBegan) {
        
        self.startPoint = point;
        self.sliderValue = self.slider.value;
        
        [self beginDragSlider:self.slider];
    }
    
    else if (sender.state == UIGestureRecognizerStateChanged) {
        
        CGFloat value = (point.x - self.startPoint.x)/self.slider.frame.size.width;
        value = self.sliderValue + value * self.slider.maximumValue;
        value = MAX(value, self.slider.minimumValue);
        value = MIN(value, self.slider.maximumValue);
        self.slider.value = value;
        
        [self changedSliderValue:self.slider];
        
    }
    
    else if (sender.state == UIGestureRecognizerStateEnded) {
        
        [self endDragSlider:self.slider];
        
    }
}


-(void)clickedRestartBtn:(UIButton *)sender {
    [_startPauseBtn setImage:[[YcoreResourcesBundleUtil sharedInstance] imageNamed:@"player_pause"] forState:UIControlStateNormal];
    _restartBtn.hidden = YES;
    [_playerLayer.player seekToTime:CMTimeMake(0, 1)];
    _playerLayer.player.rate = 1.0;
}



#pragma mark - 其他

-(NSString *)getReadableTimeFromSecond:(float)totalSecond {
    int total = (int)totalSecond;
    int hour = total/3600;
    int min  = (total%3600)/60;
    int second = total%60;
    if(hour != 0){
        return [NSString stringWithFormat:@"%d:%02d:%02d",hour,min,second];
    }
    return [NSString stringWithFormat:@"%02d:%02d",min,second];
}

-(void)addPlayerItemTimeObserver {
    AVPlayer *player = _playerLayer.player ;
    if(player != nil){
        __weak typeof(self) weakSelf = self;
        _timerObserverReturnObject = [player addPeriodicTimeObserverForInterval:CMTimeMake(1, 1) queue:nil usingBlock:^(CMTime time) {
            float totalSecond = CMTimeGetSeconds(time);
            weakSelf.currentTimeLabel.text =  [weakSelf getReadableTimeFromSecond:totalSecond];
            weakSelf.slider.value = totalSecond;
            weakSelf.currentSecond = totalSecond;
            ///时间到结尾了，更新播放状态
            if(weakSelf.currentSecond >= weakSelf.videoTotalSecond){
                weakSelf.restartBtn.hidden = NO;
                [weakSelf.startPauseBtn setImage:[[YcoreResourcesBundleUtil sharedInstance] imageNamed:@"player_play"] forState:UIControlStateNormal];
            }
            
        }];
    }
}

-(void)removePlayerItemTimeObserver {
    AVPlayer *player = _playerLayer.player ;
    if(player != nil){
        [player removeTimeObserver:_timerObserverReturnObject];
    }
}

#pragma mark - 通知
-(void)willEnterBackground {
    AVPlayer *player = self.playerLayer.player;
    if(player != nil){
        player.rate = 0;
        [_startPauseBtn setImage:[[YcoreResourcesBundleUtil sharedInstance] imageNamed:@"player_play"] forState:UIControlStateNormal];
    }
}


@end
