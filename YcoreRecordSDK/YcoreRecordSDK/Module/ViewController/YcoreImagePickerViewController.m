//
//  YcoreImagePickerViewController.m
//  YcoreRecordSDK
//
//  Created by glw on 2021/8/12.
//

#import "YcoreImagePickerViewController.h"
#import "YcoreAuthorizationUtil.h"

@interface YcoreImagePickerViewController ()<UIImagePickerControllerDelegate, UINavigationControllerDelegate>

@property (nonatomic,assign) YcoreImagePickerSourceType sourceType;

@property (nonatomic,copy) YcoreImagePickerBlock block;

@property (nonatomic,strong) UIViewController *viewContoller;

@end

@implementation YcoreImagePickerViewController


/// 单例对象
+ (instancetype)sharedInstance {
    static YcoreImagePickerViewController *_sharedSingleton = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        //不能再使用alloc方法
        //因为已经重写了allocWithZone方法，所以这里要调用父类的分配空间的方法
        _sharedSingleton = [[super allocWithZone:NULL] init];
    });
    return _sharedSingleton;
}

- (void)imagePickerWithPresentViewController:(UIViewController *)viewContoller
                                          sourceType:(YcoreImagePickerSourceType)sourceType
                                          completion:(YcoreImagePickerBlock)completion {
    Ycore_WeakSelf(self)
    [YcoreAuthorizationUtil handleVideoAuthorizationWithCompletion:^(YcoreAuthorizationStatus status) {
        
        NSError *error = [[weakself class] availableForSourceType:sourceType];
        if (!error) {
            weakself.sourceType = sourceType;
            weakself.block = completion;
            weakself.viewContoller = viewContoller;
            [weakself startImagePicker];
        }
        else {
            if (completion) completion(nil, error);
        }
        
    }];
}

+ (NSError *)availableForSourceType:(YcoreImagePickerSourceType)type {
    BOOL avaialbe = YES;
    NSString *msg = nil;
    UIImagePickerControllerSourceType sourceType = UIImagePickerControllerSourceTypePhotoLibrary;
    
    switch (type) {
        case YcoreImagePickerSourceTypeCamera:
        {
            sourceType = UIImagePickerControllerSourceTypeCamera;
            avaialbe = [UIImagePickerController isCameraDeviceAvailable:UIImagePickerControllerCameraDeviceRear] || [UIImagePickerController isCameraDeviceAvailable:UIImagePickerControllerCameraDeviceRear];
            if (![YcoreAuthorizationUtil isAvailableVideo]) {
                avaialbe = NO;
                msg = @"未授权开启摄像头";
            }
        }
            break;
            
        default:
            break;
    }
    
    avaialbe = avaialbe && [UIImagePickerController isSourceTypeAvailable:sourceType];
    if (!avaialbe && !msg) msg = @"设备不支持此模式";
    
    if (msg) {
        return [NSError errorWithDomain:NSStringFromClass([self class]) code:0 userInfo:@{NSLocalizedDescriptionKey : msg}];
    }
    else {
        return nil;
    }
}

- (void)startImagePicker {
    
    UIImagePickerControllerSourceType type = UIImagePickerControllerSourceTypeCamera;
    switch (self.sourceType) {
        case YcoreImagePickerSourceTypePhotoLibrary:
            type = UIImagePickerControllerSourceTypePhotoLibrary;
            break;
            
        default:
            break;
    }
    
    UIImagePickerController *pic = [[UIImagePickerController alloc] init];
    pic.sourceType = type;
    pic.modalPresentationStyle = UIModalPresentationFullScreen;
    pic.delegate = self;
    [self.viewContoller presentViewController:pic animated:YES completion:nil];
}

- (void)imagePickerHandler:(UIImage *)image error:(NSError *)error {
    if (self.block) self.block(image, error);
}

#pragma mark — UIImagePickerControllerDelegate
-(void)imagePickerController:(UIImagePickerController *)picker didFinishPickingMediaWithInfo:(NSDictionary<NSString *,id> *)info {
    UIImage *originImage = info[UIImagePickerControllerOriginalImage];
    [self imagePickerHandler:originImage error:nil];
    [picker dismissViewControllerAnimated:YES completion:nil];
}

///取消
- (void)imagePickerControllerDidCancel:(UIImagePickerController *)picker {
    [self imagePickerHandler:nil error:nil];
    [picker dismissViewControllerAnimated:YES completion:nil];
}

@end
