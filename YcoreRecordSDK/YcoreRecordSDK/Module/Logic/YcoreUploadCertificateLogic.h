//
//  YcoreUploadCertificateLogic.h
//  YcoreRecordSDK
//
//  Created by glw on 2022/11/29.
//

#import "YcoreBaseLogic.h"

#import "YCOHttpManager.h"

// model
#import "YcoreCertificateModel.h"

NS_ASSUME_NONNULL_BEGIN

@interface YcoreUploadCertificateLogic : YcoreBaseLogic

@property (nonatomic,strong) NSArray<YcoreCertificateModel *> *dataSource;

- (YcoreCertificateModel *)getModelAtIndex:(NSInteger)index;

/**
 下载证件
 @param completion  回调
 */
- (void)downloadCertificateWithCompletion:(void(^)(YCOBaseError * _Nullable error))completion;


/**
 上传证件图片
 @param image 证件图片
 @param model 证件模型
 @param completion 回调
 */
- (void)uploadCertificateImage:(UIImage *)image model:(YcoreCertificateModel *)model completion:(void(^)(NSString * _Nullable objectId, NSString * _Nullable url, YCOBaseError * _Nullable error))completion;

/**
 保存或更新用户证件信息
 @param objectId    证件上传成功后返回的objectId
 @param url 证件上传成功后返回的url
 @Param model   关联的证件模型
 @param completion 回调
 */
- (void)saveOrUdpateCertificateWithObjectId:(NSString *)objectId url:(NSString *)url model:(YcoreCertificateModel *)model completion:(void(^)(YCOBaseError * _Nullable error))completion;

@end

NS_ASSUME_NONNULL_END
