//
//  YcoreBaseError.m
//  YcoreCapture
//
//  Created by glw on 2020/7/20.
//  Copyright © 2020 yuancore. All rights reserved.
//

#import "YCOBaseError.h"

@implementation YCOBaseError

-(instancetype)initWithErrorType:(YcoreBaseErrorType)errorType
{
    return [self initWithErrorType:errorType systermError:nil];
}

-(instancetype)initWithErrorType:(YcoreBaseErrorType)errorType systermError:(NSError *)error
{
    return [self initWithErrorType:errorType localizedDesc:error ? [NSString stringWithFormat:@"%@", error.localizedDescription] : nil domain:error.domain code:error.code];
}

-(instancetype)initWithErrorType:(YcoreBaseErrorType)errorType localizedDesc:(NSString *)localizedDesc {
    return [self initWithErrorType:errorType localizedDesc:localizedDesc domain:@"" code:400];
}

-(instancetype)initWithErrorType:(YcoreBaseErrorType)errorType localizedDesc:(NSString *)localizedDesc domain:(NSString *)domain code:(NSInteger)code
{
    NSString *description = nil;
    NSDictionary *userInfo = nil;
    
    code = errorType;
    
    switch (errorType) {
        case YcoreBaseErrorType_System:
            break;
            
        case YcoreBaseErrorType_YcoreRecordSDK_IsRecording:
            domain = @"YcoreRecordSDK";
            description = @"已经开启了录制，无法再次开启";
            break;
        case YcoreBaseErrorType_YcoreRecordSDK_ApplicationDidEnterBackground:
            domain = @"YcoreRecordSDK";
            description = @"程序进入后台，取消录制";
            break;
        case YcoreBaseErrorType_YcoreRecordSDK_ScreenAutorotateFailed:
            domain = @"YcoreRecordSDK";
            description = @"为了保证良好的录制体验，设备须处于横屏状态。";
            break;
            
            /** 权限相关 */
        case YcoreBaseErrorType_Authorization_Camera_Unavailable:
            //code = 500;
            domain = @"Authorization";
            description = @"相机未授权";
            break;
        case YcoreBaseErrorType_Authorization_Microphone_Unavailable:
            //code = 500;
            domain = @"Authorization";
            description = @"麦克风未授权";
            break;
        case YcoreBaseErrorType_Authorization_ReplayScreen_Unavailable:
            code = 401;
            domain = @"Authorization";
            description = @"录屏未授权";
            break;
        case YcoreBaseErrorType_Authorization_Location_Unavailable:
            //code = 400;
            domain = @"Authorization";
            description = @"定位未授权";
            break;
            
            /** RTC相关 */
        case YcoreBaseErrorType_RTC_Sign_Failed:
            domain = @"RTC";
            description = @"获取通话签名失败";
            break;
        case YcoreBaseErrorType_RTC_TX_Error:
            domain = @"RTC";
            description = @"TRTC运行错误";
        break;
        case YcoreBaseErrorType_RTC_TX_EnterRoomError:
            domain = @"RTC";
            description = @"TRTC进入房间失败";
            break;
        case YcoreBaseErrorType_RTC_Ali_Error:
            domain = @"RTC";
            description = @"AliRTC运行错误";
            break;
        case YcoreBaseErrorType_RTC_AudioEffect_FileNotExists:
            domain = @"RTC";
            description = @"音效文件不存在";
            break;
        case YcoreBaseErrorType_RTC_AudioEffect_PlayError:
            domain = @"RTC";
            description = @"音效播放错误";
            break;
        case YcoreBaseErrorType_RTC_PushFailed:
            domain = @"RTC";
            description = @"RTC推流失败";
            break;
        case YcoreBaseErrorType_RTC_GetLocationInfo_Failed:
            domain = @"RTC";
            description = @"获取通话对方位置信息失败";
            break;
        
            /** 录屏相关 */
        case YcoreBaseErrorType_ReplayScreen_isReplaying:
            domain = @"ReplayScreen";
            description = @"已经在录屏了，无法再次开启录屏";
            break;
        case YcoreBaseErrorType_ReplayScreen_Interrupt:
//            code = 400;
            domain = @"ReplayScreen";
            description = @"录制被另一个应用程序中断";
            break;
        case YcoreBaseErrorType_ReplayScreen_StopError:
            domain = @"ReplayScreen";
            description = @"停止录屏失败";
            break;
        case YcoreBaseErrorType_ReplayScreen_SystemVersionNotSupported:
            domain = @"ReplayScreen";
            description = @"当前设备的系统版本不支持录屏";
            break;
        case YcoreBaseErrorType_ReplayScreen_contentResizeError:
            code = 600;
            domain = @"ReplayScreen";
            description = @"需要重启设备";
            break;
        case YcoreBaseErrorType_ReplayScreen_lostVideoSample:
            code = 600;
            domain = @"ReplayScreen";
            description = @"视频包未成功获取";
            break;
            
            /** writer相关 */
        case YcoreBaseErrorType_AVWriter_Init_ClearOutputPathFileError:
            domain = @"AVWriter";
            description = @"清理音视频导出路径下的文件失败";
            break;
        case YcoreBaseErrorType_AVWriter_Init_AssetWriterCreateError:
            domain = @"AVWriter";
            description = @"AVAssetWriter初始化失败";
            break;
        case YcoreBaseErrorType_AVWriter_Init_Video_InputCreateError:
            domain = @"AVWriter";
            description = @"视频数据的AVAssetWriterInput初始化失败";
            break;
        case YcoreBaseErrorType_AVWriter_Input_Video_NullBuffer:
            domain = @"AVWriter";
            description = @"视频buffer为空";
            break;
        case YcoreBaseErrorType_AVWriter_Input_Video_NotReadyForMoreMediaData:
            domain = @"AVWriter";
            description = @"视频数据无法写入";
            break;
        case YcoreBaseErrorType_AVWriter_Input_Video_AppendError:
            domain = @"AVWriter";
            description = @"视频数据写入失败";
            break;
        case YcoreBaseErrorType_AVWriter_Init_Audio_InputCreateError:
            domain = @"AVWriter";
            description = @"音频数据的AVAssetWriterInput初始化失败";
            break;
        case YcoreBaseErrorType_AVWriter_Input_Audio_NullBuffer:
            domain = @"AVWriter";
            description = @"音频buffer为空";
            break;
        case YcoreBaseErrorType_AVWriter_Input_Audio_NotReadyForMoreMediaData:
            domain = @"AVWriter";
            description = @"音频数据无法写入";
            break;
        case YcoreBaseErrorType_AVWriter_Input_Audio_AppendError:
            domain = @"AVWriter";
            description = @"音频数据写入失败";
            break;
        case YcoreBaseErrorType_AVWriter_Input_Audio_DataStuffBufferError:
            domain = @"AVWriter";
            description = @"音频数据填充buffer失败";
            break;
        case YcoreBaseErrorType_AVWriter_Output_FileNotExists:
            domain = @"AVWriter";
            description = @"录制视频导出不存在";
            break;
        case YcoreBaseErrorType_AVWriter_FinishError:
            domain = @"AVWriter";
            description = @"录制视频导出失败";
            break;
        case YcoreBaseErrorType_AVWriter_OutputPath_Null:
            domain = @"AVWriter";
            description = @"视频保存路径为空";
            break;
            
            
            /** OSS */
        case YcoreBaseErrorType_OSS_SignerCredentialFailed:
            domain = @"OSS";
            description = @"OSS签名授权失败";
            break;
        case YcoreBaseErrorType_OSS_Upload_FileNotExists:
            domain = @"OSS";
            description = @"OSS上传文件不存在";
            break;
        case YcoreBaseErrorType_OSS_Upload_TaskError:
            domain = @"OSS";
            description = @"OSS上传失败";
            break;
            
            /** TTS */
        case YcoreBaseErrorType_TTS_ContentError:
            domain = @"TTS";
            description = @"语音合成内容不是有效的字符串";
            break;
        case YcoreBaseErrorType_TTS_RequestFailed:
            domain = @"TTS";
            description = @"语音合成请求失败";
            break;
        case YcoreBaseErrorType_TSS_PcmFileNotExist:
            domain = @"TTS";
            description = @"pcm数据不存在";
            break;
        case YcoreBaseErrorType_TTS_PcmToMp3Failed:
            domain = @"TTS";
            description = @"pcm转MP3失败";
            break;
            
            /** ASR */
        case YcoreBaseErrorType_ASR_Error:
            domain = @"ASR";
            description = @"语音识别发生错误";
            break;
        case YcoreBaseErrorType_ASR_Fail:
            domain = @"ASR";
            description = @"语音识别失败";
            break;
        case YcoreBaseErrorType_ASR_Microphone_Unavailable:
            domain = @"ASR";
            description = @"语音识别需要开启麦克风权限";
            break;
            
            /** 签名 */
        case YcoreBaseErrorType_Sign_BjcaSign_ParameterConfigurationError:
            domain = @"Sign";
            description = @"签名参数配置错误";
            break;
            
            /** http */
        case YcoreBaseErrorType_Http_GetAgentImageError:
            domain = @"Http";
            description = @"未获取到执业证信息";
            break;
        case YcoreBaseErrorType_Http_GetPDFFileError:
            domain = @"Http";
            description = @"未获取到PDF文件";
            break;
        case YcoreBaseErrorType_Http_GetFileError:
            domain = @"Http";
            description = @"未获取到文件";
            break;
        case YcoreBaseErrorType_Http_GetFileIsNullError:
            domain = @"Http";
            description = @"获取的文件为空";
            break;
        case YcoreBaseErrorType_Http_GetPDFFileVoiceContentError:
            domain = @"Http";
            description = @"未获取到PDF文件播报话术";
            break;
        case YcoreBaseErrorType_Http_GetSignQrcodeError:
            domain = @"Http";
            description = @"未获取到签名二维码";
            break;
        case YcoreBaseErrorType_Http_GetSignImageError:
            domain = @"Http";
            description = @"未获取到签名结果图片";
            break;
        case YcoreBaseErrorType_Http_RequestEstablishmentError:
        case YcoreBaseErrorType_Http_ResponseSerializationError:
        case YcoreBaseErrorType_Http_ResponseNoSuccessError:
            domain = @"Http";
            break;
            
            /** 录制时的话术勾选 */
        case YcoreBaseErrorType_Record_NotChoose_TipVoiceContentNotPlay:
            domain = @"NotChoose";
            description = @"话术未完成播报";
            break;
        case YcoreBaseErrorType_Record_NotChoose_SignVoiceContentNotPlay:
            domain = @"NotChoose";
            description = @"话术未完成播报";
            break;
        case YcoreBaseErrorType_Record_NotChoose_ASR_NotFinish:
            domain = @"NotChoose";
            description = @"未识别成功";
            break;
        case YcoreBaseErrorType_Record_NotChoose_PDF_NotBrowsed:
            domain = @"NotChoose";
            description = @"PDF文件未完整浏览";
            break;
        case YcoreBaseErrorType_Record_NotChoose_PDF_VoiceContentNotPlay:
            domain = @"NotChoose";
            description = @"PDF文件未完成播报";
            break;
        case YcoreBaseErrorType_Record_NotChoose_PDF_NotSign:
            domain = @"NotChoose";
            description = @"PDF文件未签名";
            break;
        case YcoreBaseErrorType_Record_NotChoose_AgentLicense_NotShow:
            domain = @"NotChoose";
            description = @"执业证未展示";
            break;
        case YcoreBaseErrorType_Record_NotChoose_NotSign:
            domain = @"NotChoose";
            description = @"未签名";
            break;
        case YcoreBaseErrorType_Record_NotChoose_NotRiskAssessment:
            domain = @"NotChoose";
            description = @"未完成风险问答";
            break;
        case YcoreBaseErrorType_Record_NotChoose_IdCardRecognize_NotFinish:
            domain = @"NotChoose";
            description = @"未识别成功";
            break;
        case YcoreBaseErrorType_Record_NotChoose_FaceCheck_NotFinish:
            domain = @"NotChoose";
            description = @"未识别成功";
            break;
        case YcoreBaseErrorType_Record_NotChoose_NotAuthorizationAndDeclaration:
            domain = @"NotChoose";
            description = @"未完成抄录";
            break;
            
            /** 定位 */
        case YcoreBaseErrorType_Location_Error:
            domain = @"location";
            description = @"定位失败";
            break;
            
            /** 采集 */
        case YcoreBaseErrorType_Capture_Audio_HeadPhone:
            domain = @"Capture";
            description = @"请拔出耳机后，重新录制";
            break;
        case YcoreBaseErrorType_Capture_Audio_Occupation:
            domain = @"Capture";
            description = @"音频被占用";
            break;
        case YcoreBaseErrorType_Capture_Audio_Interruption:
            domain = @"Capture";
            description = @"音频采集被中断";
            break;
        case YcoreBaseErrorType_Capture_Audio_NoDataReturned:
            domain = @"Capture";
            description = @"音频采集异常";
            break;
        case YcoreBaseErrorType_Capture_Video_NoDataReturned:
            domain = @"Capture";
            description = @"视频采集异常";
            break;
            
        case YcoreBaseErrorType_ReadyRecordFunctionCheck_Authorization_Camera_Unavailable:
            domain = @"ReadyRecordFunctionCheck";
            description = @"为了录制顺利，手机需要打开摄像头权限。";
            break;
        case YcoreBaseErrorType_ReadyRecordFunctionCheck_Authorization_Microphone_Unavailable:
            domain = @"ReadyRecordFunctionCheck";
            description = @"为了录制顺利，手机需要打开麦克风权限。";
            break;
        case YcoreBaseErrorType_ReadyRecordFunctionCheck_TTS_NoSound:
            domain = @"ReadyRecordFunctionCheck";
            description = @"请检查设备的扬声器是否可以正常使用。";
            break;
        case YcoreBaseErrorType_ReadyRecordFunctionCheck_ASR_Microphone_Unavailable:
            domain = @"ReadyRecordFunctionCheck";
            description = @"为了完成ASR，手机需要打开麦克风权限。";
            break;
        case YcoreBaseErrorType_ReadyRecordFunctionCheck_ASR_Other:
            domain = @"ReadyRecordFunctionCheck";
            break;
        case YcoreBaseErrorType_ReadyRecordFunctionCheck_Brightness_Camera_Unavailable:
            domain = @"ReadyRecordFunctionCheck";
            description = @"为了完成光线亮度检测，手机需要打开摄像头权限。";
            break;
        case YcoreBaseErrorType_ReadyRecordFunctionCheck_Brightness_Other:
            domain = @"ReadyRecordFunctionCheck";
            break;
        
        case YcoreBaseErrorType_DeviceAvalibleDiskSize_Not_Enough:
            domain = @"DeviceAvalibleDiskSize";
            description = @"当前设备存储空间不足。";
            break;
            
        default:
            break;
    }


    
    if (localizedDesc) {
        if (description) {
            description = [NSString stringWithFormat:@"%@[%@]", localizedDesc, description];
        }
        else {
            description = localizedDesc;
        }
    }
    
    if (description) userInfo = @{NSLocalizedDescriptionKey : description};
    
    self = [super initWithDomain:domain code:code userInfo:userInfo];
    if (self) {
        self.errorType = errorType;
    }
    return self;
}

@end
