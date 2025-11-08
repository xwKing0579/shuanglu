//
//  YcoreUserModel.h
//  YcoreVideoCapture
//
//  Created by Denny on 2019/12/12.
//  Copyright © 2019 苟欣. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface YcoreUserModel : NSObject
@property(nonatomic,copy)NSString *Id;
@property(nonatomic,copy)NSString *account;
@property(nonatomic,copy)NSString *userName;
@property(nonatomic,copy)NSString *vcsToken;
@property(nonatomic,copy)NSString *orgId;
@property(nonatomic,copy)NSString *channelId;

@end

NS_ASSUME_NONNULL_END
