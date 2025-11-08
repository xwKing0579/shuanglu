//
//  YcoreBaseViewController.h
//  YcoreRecordSDK
//
//  Created by glw on 2020/12/28.
//

#import <UIKit/UIKit.h>

#import <Masonry/Masonry.h>
#import <YcoreRecordSDK/YcoreRecordSDKDef.h>
#import <YcoreRecordSDK/YcoreConfiguration.h>
#import <YcoreRecordSDK/YcoreFileUtil.h>
#import <YcoreRecordSDK/YcoreDeviceUtil.h>
#import <YcoreRecordSDK/YcoreStringUtil.h>
#import <YcoreRecordSDK/YcoreResourcesBundleUtil.h>
#import "YcoreProgressHUD.h"


NS_ASSUME_NONNULL_BEGIN

@interface YcoreBaseViewController : UIViewController

/** 是否隐藏导航栏;YES:隐藏；NO:不隐藏。 默认为NO */
@property (nonatomic,assign, getter=isHiddenNaviBar) BOOL hiddenNaviBar;

/** 是否隐藏返回键，YES:隐藏；NO:不隐藏。默认为NO */
@property (nonatomic,assign, getter=isHiddenBackBtn) BOOL hiddenBackBtn;

@property (nonatomic,strong) YcoreProgressHUD *hud;

-(void)backBtnClicked;


#pragma mark — 添加导航栏按钮
/**
* 添加导航栏按钮(images)
* @param images 按钮图片
* @param onLeft YES:靠左排布;NO:靠右排布
* @parm target 按钮事件响应对象
* @param action 按钮事件
* @param tags 按钮的tag
*/
-(void)addNavigationItemWithImages:(NSArray<UIImage *> *)images onLeft:(BOOL)onLeft target:(id)target action:(SEL)action tags:(NSArray *)tags;

/**
* 添加导航栏按钮(titles)
* @param titles 按钮标题
* @param onLeft YES:靠左排布;NO:靠右排布
* @parm target 按钮事件响应对象
* @param action 按钮事件
* @param tags 按钮的tag
*/
-(void)addNavigationItemWithTitles:(NSArray<NSString *> *)titles onLeft:(BOOL)onLeft target:(id)target action:(SEL)action tags:(NSArray *)tags;

/**
* 添加导航栏按钮(images-selectedImages)
* @param images 按钮图片
* @param selectedImages 按钮选中状态图片
* @param onLeft YES:靠左排布;NO:靠右排布
* @parm target 按钮事件响应对象
* @param action 按钮事件
* @param tags 按钮的tag
*/
-(void)addNavigationItemWithImages:(NSArray<UIImage *> *)images selectedImages:(NSArray<UIImage *> *)selectedImages onLeft:(BOOL)onLeft target:(id)target action:(SEL)action tags:(NSArray *)tags;

/**
* 添加导航栏按钮(titles-selectedTitles)
* @param titles 按钮标题
* @param selectedTitles 按钮选中状态标题
* @param onLeft YES:靠左排布;NO:靠右排布
* @parm target 按钮事件响应对象
* @param action 按钮事件
* @param tags 按钮的tag
*/
-(void)addNavigationItemWithTitles:(NSArray<NSString *> *)titles selectedTitles:(NSArray<NSString *> *)selectedTitles onLeft:(BOOL)onLeft target:(id)target action:(SEL)action tags:(NSArray *)tags;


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
-(void)addNavigationItemWithImages:(NSArray *)images titles:(NSArray *)titles selectedImages:(NSArray *)selectedImages selectedTitles:(NSArray *)selectedTitles onLeft:(BOOL)onLeft target:(id)target action:(SEL)action tags:(NSArray *)tags;

/**
 * 添加导航栏按钮
 * @param customViews 自定义视图
 */
-(void)addNavigationItemWithCustomViews:(NSArray<UIView *> *)customViews onLfet:(BOOL)onLeft;

@end

NS_ASSUME_NONNULL_END
