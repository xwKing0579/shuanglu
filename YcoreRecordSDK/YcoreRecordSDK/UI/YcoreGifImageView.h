//
//  YcoreGifImageView.h
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/29.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface YcoreGifImageView : UIImageView

- (void)loadGifWithUrl:(NSURL *)url;

- (void)loadGifWithUrl:(NSURL *)url animationDuration:(NSTimeInterval)animationDuration;

@end

NS_ASSUME_NONNULL_END
