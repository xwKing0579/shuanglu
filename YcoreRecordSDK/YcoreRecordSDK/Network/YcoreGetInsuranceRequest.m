//
//  YcoreGetInsuranceRequest.m
//  YcoreVideoCapture
//
//  Created by glw on 2020/11/4.
//  Copyright © 2020 兰维杰. All rights reserved.
//

#import "YcoreGetInsuranceRequest.h"

#import "YcLogTool.h"

@interface YcoreGetInsuranceRequest ()
/** 需要更新或保存的保单号，其他的直接删除 */
@property (nonatomic,strong) NSMutableArray *needSaveOrUpdateBusinessKeys;

@end

@implementation YcoreGetInsuranceRequest

-(NSString *)requestUrl {
    NSString *baseUrl = [YcoreConfiguration sharedInstance].baseUrl;
    return [NSString stringWithFormat:@"%@%@", baseUrl, YcoreURL_GetInsurance];
}

-(void)getInsuranceListWithCompletion:(void (^)(NSError * _Nullable))completion {
    [super requestWithCompletion:^(NSError * _Nullable error, id  _Nullable responseObject) {
        if (error) {
            YcLogError(@"getInsuranceListWithCompletion error == %@", error);
            
            if (completion) completion(error);
        }
        else {
            
//            YcLogInfo(@"getInsuranceListWithCompletion responseObject == %@", [responseObject yy_modelToJSONString]);
            
            Ycore_WeakSelf(self)
            dispatch_async(dispatch_get_global_queue(0, 0), ^{
                weakself.needSaveOrUpdateBusinessKeys = [NSMutableArray array];
                
                ///待办单
                NSArray *waitingList = responseObject[@"insuranceAppSearchesWaiting"];
                [weakself dealData:waitingList state:YcoreGetInsuranceResponseDataTypeWaiting];
                
//                ///驳回单
              NSArray *rejectedList = responseObject[@"insuranceAppSearchesRejected"];
              [weakself dealData:rejectedList state:YcoreGetInsuranceResponseDataTypeRejected];
                
                ///已上传
                NSArray *uploadedList = responseObject[@"insuranceAppSearchesUploaded"];
                [weakself dealData:uploadedList state:YcoreGetInsuranceResponseDataTypeUploaded];
                
                ///终止
                NSArray *terminationList = responseObject[@"insuranceAppSearchesTermination"];
                [weakself dealData:terminationList state:YcoreGetInsuranceResponseDataTypeTermination];
                
                [weakself deleteNotNeedTransaction];
                dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                    if (completion) completion(nil);
                });
//                dispatch_async(dispatch_get_main_queue(), ^{
//                    if (completion) completion(nil);
//                });
            });
        }
    }];
}

///删除后台没有返回，但是本地数据存在的保单
- (void)deleteNotNeedTransaction {
    NSString *currentUserName = [YcoreUserManager sharedInstance].agentCode;
    NSArray *allTransaction = [YcoreTransactionDAO getAllTransactionByUserName:currentUserName];
   
    [allTransaction enumerateObjectsUsingBlock:^(YcoreTransactionBean *  _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        if (!Ycore_ValidString(obj.businessKey) || ![self.needSaveOrUpdateBusinessKeys containsObject:obj.businessKey]) {
            YcLogInfo(@"删除后台没有返回，但是本地数据存在的保单, transactionId == %@", obj.transactionId);
            [obj deleteAllRelatedInfo];
            [YcoreTransactionDAO deleteTransaction:obj];
        }
    }];
}

-(void)dealData:(NSArray *)data state:(YcoreGetInsuranceResponseDataType)dataType {
    NSArray *list = [NSArray yy_modelArrayWithClass:[YcoreTransactionModel class] json:data];
    
    NSMutableArray *mutArr = [NSMutableArray array];
    [list enumerateObjectsUsingBlock:^(YcoreTransactionModel *  _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        YcoreTransactionBean *bean = [[self class] transactionBeanFromModel:obj dataType:dataType];
        [mutArr addObject:bean];
        ///更新单子数据
        if (Ycore_ValidString(bean.businessKey)) [self.needSaveOrUpdateBusinessKeys addObject:bean.businessKey];
    }];
    
    ///同步更新本地数据库
    if (Ycore_ValidArray(mutArr)) [YcoreTransactionDAO insertOrReplaceTransactions:mutArr];
    
}

+ (YcoreTransactionBean *)transactionBeanFromModel:(YcoreTransactionModel *)model dataType:(YcoreGetInsuranceResponseDataType)dataType {
    
    // 保单的创建时间
    NSDate *createTime = [self createTimeWithModel:model];
    
    YcoreTransactionBean *bean = [YcoreTransactionDAO getTransactionByBusinessKey:model.insuranceNo userName:[YcoreUserManager sharedInstance].agentCode];
    if (bean == nil) {
        bean = [[YcoreTransactionBean alloc] init];
        bean = [[YcoreTransactionBean alloc] init];
        bean.uploadState = YcoreUploadStateNull;
    }
    else if (dataType == YcoreGetInsuranceResponseDataTypeRejected) {
        /** 验证驳回单的本地更新时间和远端的更新时间，哪个时间较新，以哪个为标准更新 */
        
        ///服务器中保单更新时间
        NSDate *serviceDate = createTime;
        ///本地数据库中保单更新时间
        NSDate *localDate = bean.updateTime;
        if (serviceDate && localDate) {
            ///服务器更新时间晚于本地数据库更新时间,删除本地已录视频，更新上传状态
            if ([serviceDate compare:localDate] == NSOrderedDescending) {
                bean.updateTime = [NSDate date];
                bean.uploadState = YcoreUploadStateNull;
                YcLogInfo(@"服务器更新时间晚于本地数据库更新时间,删除本地已录视频 success, transactionId == %@", bean.transactionId);
                [bean deleteAllRelatedInfo];
            }
        }
    }
    else if (dataType != YcoreGetInsuranceResponseDataTypeWaiting && bean.uploadState != YcoreUploadStateUploaded) {
        YcLogInfo(@"删除保单状态不是【待录制】的已录视频的保单, transactionId == %@", bean.transactionId);
        [bean deleteAllRelatedInfo];
    }
    
    switch (dataType) {
            ///待办单
        case YcoreGetInsuranceResponseDataTypeWaiting:
            if (bean.uploadState == YcoreUploadStateNull || bean.uploadState == YcoreUploadStateUploaded) bean.uploadState = YcoreUploadStateNotUpload;
            bean.rejectType = [self getRejectTypeWithString:model.rejectType];
            break;
            ///驳回单
        case YcoreGetInsuranceResponseDataTypeRejected:
            bean.rejectType = [self getRejectTypeWithString:model.rejectType];
            break;
            ///已上传
        case YcoreGetInsuranceResponseDataTypeUploaded:
            bean.uploadState = YcoreUploadStateUploaded;
            bean.rejectType = YcoreRejectTypeNull;
            break;
            ///终止
        case YcoreGetInsuranceResponseDataTypeTermination:
            bean.uploadState = YcoreUploadStateUploaded;
            bean.rejectType = YcoreRejectTypeNull;
            break;
        default:
            break;
    }
    
    bean.account = [YcoreUserManager sharedInstance].agentCode;
    bean.appntName = model.appntName;
    bean.businessKey = model.insuranceNo;
    if (bean.getInsuranceTypeValue == YcoreInsuranceType_Manual) bean.transactionMeta = model.riskParam;
    bean.transactionName = model.riskName;
    bean.insuranceType = model.insuranceType;
    bean.businessType = model.businessType;
    bean.policyNo = model.policyNo;
    
    ///更新保单创建时间
    if (createTime) {
        bean.createTime = createTime;
    }
    
    ///保单状态
    if (model.state) {
        bean.transactionState = [self getStateWithValue:model.state];
    }
    
    return bean;
}

/** 解析返回数据中的保单创建时间 */
+ (NSDate *)createTimeWithModel:(YcoreTransactionModel *)model {
    NSDate *createTime = nil;
    if (model.makeTime) {
        if (model.makeTime && [model.makeTime containsString:@"-"]) {
            createTime = [[YcoreDateUtil sharedInstance] dateFromString:model.makeTime formatter:YcoreDateFormatterTypeDefault];
        }
        else
        {
            createTime = [NSDate dateWithTimeIntervalSince1970:[model.makeTime doubleValue]/1000.0];
        }
    }
    return createTime;
}

+ (YcoreTransactionState)getStateWithValue:(NSString *)value
{
    YcoreTransactionState state = YcoreTransactionStateNull;
    if ([value isKindOfClass:[NSString class]]) {
        if ([value isEqualToString:YcoreTransactionStateReviewValue]) {
            state = YcoreTransactionStateReview;
        }
        else if ([value isEqualToString:YcoreTransactionStateWaitingValue]) {
            state = YcoreTransactionStateWaiting;
        }
        else if ([value isEqualToString:YcoreTransactionStateAuditingValue]) {
            state = YcoreTransactionStateAuditing;
        }
        else if ([value isEqualToString:YcoreTransactionStateGrabbedValue]) {
            state = YcoreTransactionStateGrabbed;
        }
        else if ([value isEqualToString:YcoreTransactionStateRejectValue]) {
            state = YcoreTransactionStateReject;
        }
        else if ([value isEqualToString:YcoreTransactionStatePassValue]) {
            state = YcoreTransactionStatePass;
        }
        else if ([value isEqualToString:YcoreTransactionStateExemptionValue]) {
            state = YcoreTransactionStateExemption;
        }
        else if ([value isEqualToString:YcoreTransactionStateTerminationValue]) {
            state = YcoreTransactionStateTermination;
        }
        else if ([value isEqualToString:YcoreTransactionStateSamplingFailedValue]) {
            state = YcoreTransactionStateSamplingFailed;
        }
        else if ([value isEqualToString:YcoreTransactionStateRejectAuditingValue]) {
            state = YcoreTransactionStateRejectAuditing;
        }
        else if ([value isEqualToString:YcoreTransactionStateRejectMakeupValue]) {
            state = YcoreTransactionStateRejectMakeup;
        }
        else if ([value isEqualToString:YcoreTransactionStateRejectReRecordValue]) {
            state = YcoreTransactionStateRejectReRecord;
        }
        else if ([value isEqualToString:YcoreTransactionStateTodoValue]) {
            state = YcoreTransactionStateTodo;
        }
        else if ([value isEqualToString:YcoreTransactionStateFailValue]) {
            state = YcoreTransactionStateFail;
        }
    }
    return state;
}

+ (YcoreRejectType)getRejectTypeWithString:(NSString *)string {
    YcoreRejectType type = YcoreRejectTypeNull;
    if ([string isEqualToString:YcoreRejectTypeNormalValue]) {
        type = YcoreRejectTypeNormal;
    }
    else if ([string isEqualToString:YcoreRejectTypeParameterValue]) {
        type = YcoreRejectTypeParameter;
    }
    else if ([string isEqualToString:YcoreRejectTypePhotoValue]) {
        type = YcoreRejectTypePhoto;
    }
    return type;
}

@end
