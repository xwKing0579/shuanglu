//
//  YcoreLoginInfoModel.m
//  YcoreRecordSDK
//
//  Created by glw on 2021/4/19.
//

#import "YcoreLoginInfoModel.h"

@implementation YcoreLoginInfoModel

+(NSDictionary<NSString *,id> *)modelCustomPropertyMapper
{
    return @{@"Id":@[@"id"]};
}

@end


@interface ycoreConfigModel ()

@property (nonatomic,assign) YcoreVideoQualityGradeType videoQualityGradeType;

@end
@implementation ycoreConfigModel

- (void)setVideoQualityGrade:(NSString *)videoQualityGrade {
    _videoQualityGrade = videoQualityGrade;
    NSArray *arr = @[@"low", @"mid", @"high", @"custom"];
    YcoreVideoQualityGradeType type = YcoreVideoQualityGradeType_Low;
    if (self.videoQualityGrade && [arr containsObject:self.videoQualityGrade])
        type = [arr indexOfObject:self.videoQualityGrade];
    
    _videoQualityGradeType = type;
}

- (NSInteger)keyFrameValue {
    switch (_videoQualityGradeType) {
        case YcoreVideoQualityGradeType_Low:
        case YcoreVideoQualityGradeType_Mid:
        case YcoreVideoQualityGradeType_high:
            return 15;
            break;
            
        default:
            return [self.keyFrame integerValue];
            break;
    }
}

- (CGFloat)rateValue {
    switch (_videoQualityGradeType) {
        case YcoreVideoQualityGradeType_Low:
            return 7.5;
        case YcoreVideoQualityGradeType_Mid:
            return 10.1;
        case YcoreVideoQualityGradeType_high:
            return 11.4;
            break;
            
        default:
            return [self.rate floatValue];
            break;
    }
}

@end

@implementation ycoreCloudConfigModel
@end

@implementation ycoreCMSConfigModel
@end
