//
//  YcoreAgreementView.h
//  YcoreRecordSDK
//
//  Created by glw on 2022/11/9.
//

#import "YcoreBaseView.h"

NS_ASSUME_NONNULL_BEGIN

@interface YcoreAgreementView : YcoreBaseView

@property (nonatomic,assign) BOOL isSelected;
@property (nonatomic,copy) void(^selectedStateDidChangedBlock)(BOOL isSelected);
@property (nonatomic,copy) void(^textClickedBlock)(void);///点击文本，跳转查看详情

@end

NS_ASSUME_NONNULL_END
