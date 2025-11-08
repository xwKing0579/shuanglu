//
//  YcoreLoginInputView.h
//  YcoreRecordSDK
//
//  Created by glw on 2020/12/28.
//

#import "YcoreBaseView.h"
#import "YcoreButton.h"

NS_ASSUME_NONNULL_BEGIN

@interface YcoreLoginInputView : YcoreBaseView

@property (nonatomic,weak) id<UITextFieldDelegate> delegate;
@property (nonatomic,strong) UIImage *leftImage;
@property (nonatomic,assign) BOOL secureTextEntry;
@property (nonatomic,copy) NSString *placeholder;
@property (nonatomic,copy) NSString *text;

@end

NS_ASSUME_NONNULL_END
