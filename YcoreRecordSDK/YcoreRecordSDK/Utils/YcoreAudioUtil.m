//
//  YcoreAudioUtil.m
//  YcoreRecordSDK
//
//  Created by glw on 2021/5/19.
//

#import "YcoreAudioUtil.h"

@implementation YcoreAudioUtil

/**
 转换音频数据格式为采样率16k的单声道数据，满足百度ASR要求
 @param pcmData 原始音频数据
 @param channels 原始音频声道数
 */
+ (NSData *)audioData48KTo16K:(NSData *)pcmData channels:(NSInteger)channels
{
    NSData *singleChnnelData = pcmData;
    ///1.将双声道转换为单声道数据
    if (channels == 2) {
        Byte *dataByte = (Byte *)pcmData.bytes;
        Byte *newByte = malloc(pcmData.length);
        int j = 0;
        for (int i = 0; i < pcmData.length; i = i + 4, j = j + 2) {
            newByte[j] = dataByte[i];
            newByte[j+1] = dataByte[i+1];
        }
        singleChnnelData = [[NSData alloc] initWithBytes:newByte length:j];
        free(newByte);
    }
    
    ///2.降低采样率
    Byte *dataByte = (Byte *)singleChnnelData.bytes;
    Byte *newByte = malloc(singleChnnelData.length);
    int j = 0;
    for (int i = 0; i < singleChnnelData.length; i = i + 3, j++) {
        newByte[j] = dataByte[i];
    }
    NSData *newData = [[NSData alloc] initWithBytes:newByte length:j];
    free(newByte);
    return newData;
}

@end
