//
//  YcoreResourcesBundleUtil.m
//  YcoreRecordSDK
//
//  Created by glw on 2020/12/22.
//

#import "YcoreResourcesBundleUtil.h"

@interface YcoreResourcesBundleUtil ()

@property (nonatomic,strong) NSBundle *bundle;

@end

@implementation YcoreResourcesBundleUtil

/// 单例对象
+ (instancetype)sharedInstance {
    static YcoreResourcesBundleUtil *_sharedSingleton = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        //不能再使用alloc方法
        //因为已经重写了allocWithZone方法，所以这里要调用父类的分配空间的方法
        _sharedSingleton = [[super allocWithZone:NULL] init];
    });
    return _sharedSingleton;
}

// 防止外部调用alloc 或者 new
+ (instancetype)allocWithZone:(struct _NSZone *)zone {
    return [YcoreResourcesBundleUtil sharedInstance];
}

// 防止外部调用copy
- (id)copyWithZone:(nullable NSZone *)zone {
    return [YcoreResourcesBundleUtil sharedInstance];
}

// 防止外部调用mutableCopy
- (id)mutableCopyWithZone:(nullable NSZone *)zone {
    return [YcoreResourcesBundleUtil sharedInstance];
}

-(UIImage *)imageNamed:(NSString *)imageName {
    
    return [UIImage imageNamed:imageName inBundle:self.bundle compatibleWithTraitCollection:nil];
}

- (NSURL *)urlForResource:(NSString *)name withExtension:(NSString *)ext {
    return [self.bundle URLForResource:name withExtension:ext];
}

- (instancetype)init {
    self = [super init];
    if (self) {
        [self getResourcePath];
    }
    return self;
}

#pragma mark — Private
- (void)getResourcePath
{
    if(self.bundle == nil){
        NSBundle *frameworkBundle = [NSBundle mainBundle];
        NSString *path = [frameworkBundle pathForResource:@"YcoreResourceBundle" ofType:@"bundle"];
        self.bundle = [NSBundle bundleWithPath:path];
    }
}

//{
//
//    NSString *moduleName = @"YcoreRecordSDK";
//
//    ///pod 中没有使用use_frameworks
//    NSURL *url = [[NSBundle mainBundle] URLForResource:moduleName withExtension:@"bundle"];
//    if (url) {
//        self.bundle = [NSBundle bundleWithURL:url];
//        return;
//    }
//
//    ///pod 中使用use_frameworks
//    NSURL *associateBundleURL = [[NSBundle mainBundle] URLForResource:@"Frameworks" withExtension:nil];
//    associateBundleURL = [associateBundleURL URLByAppendingPathComponent:moduleName];
//    associateBundleURL = [associateBundleURL URLByAppendingPathExtension:@"framework"];
//    if (associateBundleURL) {
//        NSBundle *associateBunle = [NSBundle bundleWithURL:associateBundleURL];
//        associateBundleURL = [associateBunle URLForResource:moduleName withExtension:@"bundle"];
//        if (associateBundleURL) {
//            self.bundle = [NSBundle bundleWithURL:associateBundleURL];
//        }
//    }
//}

@end
