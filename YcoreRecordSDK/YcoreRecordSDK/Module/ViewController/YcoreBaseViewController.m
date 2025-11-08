//
//  YcoreBaseViewController.m
//  YcoreRecordSDK
//
//  Created by glw on 2020/12/28.
//

#import "YcoreBaseViewController.h"

#import "YcLogTool.h"

@interface YcoreBaseViewController ()

@end

@implementation YcoreBaseViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    self.hiddenBackBtn = NO;
    self.view.backgroundColor = Ycore_BGColor;
    
    
    YcLogInfo(@"%@ %@", NSStringFromClass([self class]), NSStringFromSelector(_cmd));
}

- (void)viewWillAppear:(BOOL)animated {
    YcLogInfo(@"%@ %@", NSStringFromClass([self class]), NSStringFromSelector(_cmd));
    [super viewWillAppear:animated];
}

- (void)viewDidAppear:(BOOL)animated {
    YcLogInfo(@"%@ %@", NSStringFromClass([self class]), NSStringFromSelector(_cmd));
    [super viewDidAppear:animated];
}

- (void)viewWillDisappear:(BOOL)animated {
    YcLogInfo(@"%@ %@", NSStringFromClass([self class]), NSStringFromSelector(_cmd));
    [super viewWillDisappear:animated];
}

- (void)viewDidDisappear:(BOOL)animated {
    YcLogInfo(@"%@ %@", NSStringFromClass([self class]), NSStringFromSelector(_cmd));
    [super viewDidDisappear:animated];
}

-(void)setHiddenBackBtn:(BOOL)hiddenBackBtn
{
    _hiddenBackBtn = hiddenBackBtn;
//    NSInteger VCCount = self.navigationController.viewControllers.count;
    if (!hiddenBackBtn) {
        [self addNavigationItemWithImages:@[[[YcoreResourcesBundleUtil sharedInstance] imageNamed:@"ycore_navi_back"]] titles:nil selectedImages:nil selectedTitles:nil onLeft:YES target:self action:@selector(backBtnClicked) tags:nil];
    }
    else
    {
        self.navigationItem.hidesBackButton = YES;
        self.navigationItem.leftBarButtonItems = nil;
    }
}

- (void)setHiddenNaviBar:(BOOL)hiddenNaviBar {
    _hiddenNaviBar = hiddenNaviBar;
    self.navigationController.navigationBarHidden = YES;
}

-(void)backBtnClicked
{
    NSInteger count = self.navigationController.viewControllers.count;
    if (count > 1) {
        [self.navigationController popViewControllerAnimated:YES];
    }
    else if (self.presentingViewController)
    {
        [self dismissViewControllerAnimated:YES completion:nil];
    }
}

- (YcoreProgressHUD *)hud {
    if (!_hud) {
        _hud = [[YcoreProgressHUD alloc] init];
        _hud.yc_superView = self.view;
    }
    return _hud;
}

#pragma mark — 添加导航栏按钮
/**
* 添加导航栏按钮(images)
* @param images 按钮图片
* @param onLeft YES:靠左排布;NO:靠右排布
* @parm target 按钮事件响应对象
* @param action 按钮事件
* @param tags 按钮的tag
*/
-(void)addNavigationItemWithImages:(NSArray<UIImage *> *)images onLeft:(BOOL)onLeft target:(id)target action:(SEL)action tags:(NSArray *)tags
{
    [self addNavigationItemWithImages:images selectedImages:nil onLeft:onLeft target:target action:action tags:tags];
}

/**
* 添加导航栏按钮(titles)
* @param titles 按钮标题
* @param onLeft YES:靠左排布;NO:靠右排布
* @parm target 按钮事件响应对象
* @param action 按钮事件
* @param tags 按钮的tag
*/
-(void)addNavigationItemWithTitles:(NSArray<NSString *> *)titles onLeft:(BOOL)onLeft target:(id)target action:(SEL)action tags:(NSArray *)tags
{
    [self addNavigationItemWithTitles:titles selectedTitles:nil onLeft:onLeft target:target action:action tags:tags];
}

/**
* 添加导航栏按钮(images-selectedImages)
* @param images 按钮图片
* @param selectedImages 按钮选中状态图片
* @param onLeft YES:靠左排布;NO:靠右排布
* @parm target 按钮事件响应对象
* @param action 按钮事件
* @param tags 按钮的tag
*/
-(void)addNavigationItemWithImages:(NSArray<UIImage *> *)images selectedImages:(NSArray<UIImage *> *)selectedImages onLeft:(BOOL)onLeft target:(id)target action:(SEL)action tags:(NSArray *)tags
{
    [self addNavigationItemWithImages:images titles:nil selectedImages:selectedImages selectedTitles:nil onLeft:onLeft target:target action:action tags:tags];
}

/**
* 添加导航栏按钮(titles-selectedTitles)
* @param titles 按钮标题
* @param selectedTitles 按钮选中状态标题
* @param onLeft YES:靠左排布;NO:靠右排布
* @parm target 按钮事件响应对象
* @param action 按钮事件
* @param tags 按钮的tag
*/
-(void)addNavigationItemWithTitles:(NSArray<NSString *> *)titles selectedTitles:(NSArray<NSString *> *)selectedTitles onLeft:(BOOL)onLeft target:(id)target action:(SEL)action tags:(NSArray *)tags
{
    [self addNavigationItemWithImages:nil titles:titles selectedImages:nil selectedTitles:selectedTitles onLeft:onLeft target:target action:action tags:tags];
}

/**
 * 添加导航栏按钮(images-titles-selectedImages-selectedTitles)
 * @param images 按钮图片
 * @param titles 按钮标题
 * @param selectedImages 按钮选中状态图片
 * @param selectedTitles 按钮选中状态标题
 * @param onLeft YES:靠左排布;NO:靠右排布
 * @parm target 按钮事件响应对象
 * @param action 按钮事件
 * @param tags 按钮的tag
 */
-(void)addNavigationItemWithImages:(NSArray *)images titles:(NSArray *)titles selectedImages:(NSArray *)selectedImages selectedTitles:(NSArray *)selectedTitles onLeft:(BOOL)onLeft target:(id)target action:(SEL)action tags:(NSArray *)tags
{
    NSMutableArray *buttons = [NSMutableArray array];
    for (NSInteger i= 0; i < MAX(images.count, titles.count); i++) {
        UIButton *btn = [UIButton buttonWithType:UIButtonTypeCustom];
        btn.titleLabel.font = [YcoreFont systemFontOfSize:15];
        [btn addTarget:target action:action forControlEvents:UIControlEventTouchUpInside];
        
        ///normal状态
        if (Ycore_ValidArrayCountGreaterNum(images, i)) {
            [btn setImage:images[i] forState:UIControlStateNormal];
        }
        if (Ycore_ValidArrayCountGreaterNum(titles, i)) {
            [btn setTitle:titles[i] forState:UIControlStateNormal];
        }
        
        ///selected状态
        if (Ycore_ValidArrayCountGreaterNum(selectedImages, i)) {
            [btn setImage:selectedImages[i] forState:UIControlStateNormal];
        }
        if (Ycore_ValidArrayCountGreaterNum(selectedTitles, i)) {
            [btn setTitle:selectedTitles[i] forState:UIControlStateSelected];
        }
        
        ///tag值
        if (Ycore_ValidArrayCountGreaterNum(tags, i)) {
            btn.tag = [tags[i] integerValue];
        }
        
        [btn setTitleColor:[UIColor colorWithRed:51/255.0 green:51/255.0 blue:51/255.0 alpha:1/1.0] forState:UIControlStateNormal];
        
        [buttons addObject:btn];
    }
    
    [self addNavigationItemWithCustomViews:buttons onLfet:onLeft];
}

-(void)addNavigationItemWithCustomViews:(NSArray<UIView *> *)customViews onLfet:(BOOL)onLeft
{
    if (!Ycore_ValidArray(customViews)) {
        return;
    }
    
    NSMutableArray *items = [NSMutableArray array];
    
    for (UIView *btn in customViews) {
        [btn sizeToFit];
        if (onLeft && customViews.count == 1 && btn.frame.size.width < 40) {
            btn.frame = CGRectMake(0, 0, 40, btn.frame.size.height);
        }
        UIBarButtonItem *item = [[UIBarButtonItem alloc] initWithCustomView:btn];
        [items addObject:item];
    }
    
    //配置返回键距离屏幕边缘的距离
    UIBarButtonItem *spaceItem = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemFixedSpace target:nil action:nil];
    spaceItem.width = -10.0f;
    if (onLeft) {
//        [items insertObject:spaceItem atIndex:0];
        self.navigationItem.leftBarButtonItems = items;
    }
    else
    {
//        [items insertObject:spaceItem atIndex:items.count];
        self.navigationItem.rightBarButtonItems = items;
    }
}

#pragma mark -  屏幕旋转
-(UIInterfaceOrientationMask)supportedInterfaceOrientations
{
    //当前支持的旋转类型
    return UIInterfaceOrientationMaskPortrait;
}

- (BOOL)shouldAutorotate
{
    // 是否支持旋转
    return YES;
}

-(UIInterfaceOrientation)preferredInterfaceOrientationForPresentation
{
    // 默认进去类型
    return   UIInterfaceOrientationPortrait;
}
@end
