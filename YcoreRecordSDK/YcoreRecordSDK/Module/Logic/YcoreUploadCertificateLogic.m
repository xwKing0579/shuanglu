//
//  YcoreUploadCertificateLogic.m
//  YcoreRecordSDK
//
//  Created by glw on 2022/11/29.
//

#import "YcoreUploadCertificateLogic.h"

#import "YcoreUserManager.h"

#import "YcoreConfiguration+URL.h"


@implementation YcoreUploadCertificateLogic

- (YcoreCertificateModel *)getModelAtIndex:(NSInteger)index {
    if (Ycore_ValidArrayCountGreaterNum(self.dataSource, index))
        return self.dataSource[index];
    return nil;
}

- (void)downloadCertificateWithCompletion:(void (^)(YCOBaseError * _Nullable))completion {
    Ycore_WeakSelf(self)
    [[YCOHttpManager sharedInstance] downloadCertificatesImageListWithSuccess:^(NSDictionary * _Nonnull responseObject) {
        [weakself dealDownloadResult:responseObject[YcoreResponseContentKey]];
        if (completion) completion(nil);
    } failure:completion];
}

- (void)uploadCertificateImage:(UIImage *)image model:(YcoreCertificateModel *)model completion:(void (^)(NSString * _Nullable, NSString * _Nullable, YCOBaseError * _Nullable))completion {
    if(![image isKindOfClass:[UIImage class]]) {
        completion(nil, nil, [[YCOBaseError alloc] initWithErrorType:YcoreBaseErrorType_Null localizedDesc:@"图片为空"]);
        return;
    }
    
    [[YCOHttpManager sharedInstance] uploadCertificatesImage:image success:^(NSDictionary * _Nonnull responseObject) {
        
        NSDictionary *content = responseObject[YcoreResponseContentKey];
        NSString *msg = nil;
        NSString *objId = nil;
        NSString *url = nil;
        if (Ycore_ValidDictionary(content)) {
            objId = content[@"objId"];
            url = content[@"url"];
            if (Ycore_ValidString(objId) && Ycore_ValidString(url)) {
                if (completion) completion(objId, url, nil);
            }
            else {
                msg = @"返回数据缺失";
            }
        }
        else
            msg = @"返回数据格式错误";
        
        if (msg && completion) {
            completion(nil, nil, [[YCOBaseError alloc] initWithErrorType:YcoreBaseErrorType_Null localizedDesc:msg]);
        }
        else if (completion) {
            completion(objId, url, nil);
        }
            
        
    } failure:^(YCOBaseError * _Nonnull error) {
        if (completion) completion(nil, nil, error);
    }];
}

- (void)saveOrUdpateCertificateWithObjectId:(NSString *)objectId url:(NSString *)url model:(YcoreCertificateModel *)model completion:(void (^)(YCOBaseError * _Nullable))completion {
    
    [[YCOHttpManager sharedInstance] saveOrUpdateCertificatesInfoWithObjId:objectId type:model.type success:^(NSDictionary * _Nonnull responseObject) {
        model.url = url;
        if (completion) completion(nil);
        
    } failure:completion];
}

#pragma mark — Private
/** 解析已上传的证件图片数据 */
- (void)dealDownloadResult:(NSDictionary *)content {
    NSString *idCardFront = content[@"idCardFront"];
    NSString *idCardBack = content[@"idCardBack"];
    NSString *acquisitionCard = content[@"acquisitionCard"];
    
    [self.dataSource enumerateObjectsUsingBlock:^(YcoreCertificateModel * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        switch (obj.type) {
            case YcoreCertificateType_IdCardFront:
                obj.url = idCardFront;
                break;
            case YcoreCertificateType_IdCardBack:
                obj.url = idCardBack;
                break;
            case YcoreCertificateType_AcquisitionCard:
                obj.url = acquisitionCard;
                break;
                
            default:
                break;
        }
    }];
}


#pragma mark - 懒加载
- (NSArray<YcoreCertificateModel *> *)dataSource {
    if (!_dataSource) {
        NSMutableArray *arr = [NSMutableArray array];
        NSArray *types = @[@(YcoreCertificateType_IdCardFront),
                           @(YcoreCertificateType_IdCardBack),
                           @(YcoreCertificateType_AcquisitionCard)];
        for (NSInteger i = 0; i < types.count; i++) {
            YcoreCertificateModel *model = [[YcoreCertificateModel alloc] init];
            model.type = (YcoreCertificateType)[types[i] integerValue];
            [arr addObject:model];
        }
        
        _dataSource = [arr copy];
    }
    return _dataSource;
}

@end
