//
//  YcoreTipTextView.m
//  YcoreRecordSDK
//
//  Created by glw on 2021/5/19.
//

#import "YcoreTipTextView.h"

@implementation YcoreTipTextView

- (BOOL)pointInside:(CGPoint)point withEvent:(UIEvent *)event
{
    UITextPosition *position = [self closestPositionToPoint:point];
    if (!position) {
        return NO;
    }
    UITextRange *range = [self.tokenizer rangeEnclosingPosition:position
                                                withGranularity:UITextGranularityCharacter
                                                    inDirection:UITextLayoutDirectionLeft];
    if (!range) {
        return NO;
    }

    NSInteger startIndex = [self offsetFromPosition:self.beginningOfDocument
                                         toPosition:range.start];
    return [self.attributedText attribute:NSLinkAttributeName
                                  atIndex:startIndex
                           effectiveRange:nil] != nil;
}

-(UITextRange*)selectedTextRange{
    return nil;
}
/** 禁用长按按钮事件（复制、剪切、选择等） */
- (BOOL)canPerformAction:(SEL)action withSender:(id)sender {
//    ///选择
//    if (action == @selector(select:)) {
//        return YES;
//    }
    return NO;
}

/** 禁用长按手势 */
- (BOOL)gestureRecognizerShouldBegin:(UIGestureRecognizer *)gestureRecognizer {
    if ([gestureRecognizer isKindOfClass:[UITapGestureRecognizer class]]) {
        UITapGestureRecognizer *tapGesture = (UITapGestureRecognizer *)gestureRecognizer;
        NSInteger num = tapGesture.numberOfTapsRequired;
        return num == 1;
    }
    return NO;
}

@end
