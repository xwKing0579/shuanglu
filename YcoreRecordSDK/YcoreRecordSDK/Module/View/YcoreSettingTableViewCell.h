//
//  YcoreSettingTableViewCell.h
//  YcoreRecordSDK
//
//  Created by glw on 2020/12/29.
//

#import "YcoreBaseTableViewCell.h"

@class YcoreSettingTableViewCellModel;

/** cell样式 */
typedef NS_ENUM(NSUInteger, YcoreSettingTableViewCellStyle) {
    /** 尾部为>图片 */
    YcoreSettingTableViewCellStyleNext = 0,
    /** 尾部为switch控件 */
    YcoreSettingTableViewCellStyleSwitch,
    /** 尾部为detail的label */
    YcoreSettingTableViewCellStyleDetail,
};

typedef void(^YcoreSettingTableViewCellSwitchBlock)(BOOL isOn);

NS_ASSUME_NONNULL_BEGIN

@interface YcoreSettingTableViewCell : YcoreBaseTableViewCell

@property (nonatomic,strong) YcoreSettingTableViewCellModel *model;

@end

@interface YcoreSettingTableViewCellModel : NSObject

@property (nonatomic,assign) YcoreSettingTableViewCellStyle cellStyle;

/** 图片地址 */
@property (nonatomic,copy) NSString *imageUrl;
/** 图片名称 */
@property (nonatomic,copy) NSString *imageName;
/** 标题 */
@property (nonatomic,copy) NSString *title;
/** 详情 */
@property (nonatomic,copy) NSString *detail;
/** web页的地址 */
@property (nonatomic,copy) NSString *skipUrl;
/** switch开关状态 */
@property (nonatomic,assign) BOOL isOn;
/** switch开关回调 */
@property (nonatomic,copy) YcoreSettingTableViewCellSwitchBlock switchBlock;

@end

NS_ASSUME_NONNULL_END
