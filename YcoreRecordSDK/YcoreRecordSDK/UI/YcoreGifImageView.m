//
//  YcoreGifImageView.m
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/29.
//

#import "YcoreGifImageView.h"

@implementation YcoreGifImageView

- (void)loadGifWithUrl:(NSURL *)url {
    [self loadGifWithUrl:url animationDuration:1.5];
}

- (void)loadGifWithUrl:(NSURL *)url animationDuration:(NSTimeInterval)animationDuration {
    if ([url isKindOfClass:[NSURL class]]) {
        CGImageSourceRef gifSource = CGImageSourceCreateWithURL((CFURLRef)url, NULL);
        size_t gifCount = CGImageSourceGetCount(gifSource);
        NSMutableArray *images = [NSMutableArray array];
        for (NSInteger i = 0; i < gifCount; i++) {
            CGImageRef imageRef = CGImageSourceCreateImageAtIndex(gifSource, i, NULL);
            UIImage *image = [UIImage imageWithCGImage:imageRef];
            if (image) [images addObject:image];
            CGImageRelease(imageRef);
        }
        
        self.animationImages = images;
        self.animationDuration = animationDuration;
        self.animationRepeatCount = 0;
    }
}

@end
