//
//  YcoreWebViewController.h
//  YcoreRecordSDK
//
//  Created by glw on 2021/4/22.
//

#import "YcoreBaseViewController.h"

typedef NS_ENUM(NSUInteger, YcoreWebUrlType) {
    YcoreWebUrlType_Null = 0,
    /** 更新内容 */
    YcoreWebUrlType_UpdateContent,
//    /** 双录规则 */
//    YcoreWebUrlType_RecordRule,
    /** 常见问题 */
    YcoreWebUrlType_Question,
    /** 隐私策略 */
    YcoreWebUrlType_Protocol,
};

NS_ASSUME_NONNULL_BEGIN

@interface YcoreWebViewController : YcoreBaseViewController

@property (nonatomic,assign) YcoreWebUrlType type;
/** 一下两个属性只有在type == YcoreWebUrlType_Null时，才会生效 */
@property (nonatomic,copy) NSString *url;
@property (nonatomic,copy) NSString *title;

@end

NS_ASSUME_NONNULL_END
