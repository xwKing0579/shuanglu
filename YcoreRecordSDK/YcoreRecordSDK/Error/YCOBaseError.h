//
//  YcoreBaseError.h
//  YcoreCapture
//
//  Created by glw on 2020/7/20.
//  Copyright © 2020 yuancore. All rights reserved.
//

#import <Foundation/Foundation.h>

/** sdk运行过程中所有错误的类型 */
typedef NS_ENUM(NSInteger, YcoreBaseErrorType) {
    YcoreBaseErrorType_Null = 0,
    
    YcoreBaseErrorType_System = 2000,///系统返回错误
    
    /** YcoreRecordSDK */
    YcoreBaseErrorType_YcoreRecordSDK_IsRecording = 2100,                  ///已经开始录制了（已经开始录制了情况下，继续调用开始录制，会返回该错误）
    YcoreBaseErrorType_Capture_Audio_Error = 2101,///音频采集失败
    YcoreBaseErrorType_YcoreRecordSDK_ApplicationDidEnterBackground = 2102,///程序进入后台导致录制终止
    YcoreBaseErrorType_YcoreRecordSDK_ScreenAutorotateFailed = 2103,///进入录制时，屏幕旋转（横屏）失败
    
    /** 相机、麦克风、录屏、定位授权 */
    YcoreBaseErrorType_Authorization_Camera_Unavailable = 2200,             ///摄像头不可用
    YcoreBaseErrorType_Authorization_Microphone_Unavailable = 2201,         ///麦克风不可用
    YcoreBaseErrorType_Authorization_ReplayScreen_Unavailable = 2202,       ///录屏不可用
    YcoreBaseErrorType_Authorization_Location_Unavailable = 2203,           ///定位不可用
    
    /** RTC */
    YcoreBaseErrorType_RTC_Sign_Failed = 2300,                                ///获取签名失败
    YcoreBaseErrorType_RTC_TX_Error = 2301,                                  ///腾讯云RTC运行报错
    YcoreBaseErrorType_RTC_TX_EnterRoomError = 2303,                         ///腾讯云进入房间失败
    YcoreBaseErrorType_RTC_Ali_Error = 2304,                                 ///阿里云RTC运行报错
    YcoreBaseErrorType_RTC_AudioEffect_FileNotExists = 2305,                 ///音效文件不存在
    YcoreBaseErrorType_RTC_AudioEffect_PlayError = 2306,                     ///音效播放错误
    YcoreBaseErrorType_RTC_PushFailed = 2307,                                ///推流失败
    YcoreBaseErrorType_RTC_GetLocationInfo_Failed = 2308,                    ///获取通话定位信息失败
    
    
    /** 录屏(replay) */
    YcoreBaseErrorType_ReplayScreen_isReplaying = 2400,                    ///正在录屏,无法再次开启
    YcoreBaseErrorType_ReplayScreen_Interrupt = 2401,                      ///Code=-5806 "录制被另一个应用程序中断"
    YcoreBaseErrorType_ReplayScreen_StopError = 2402,                      ///停止录屏失败
    YcoreBaseErrorType_ReplayScreen_SystemVersionNotSupported = 2403,      ///手机版本不支持
    YcoreBaseErrorType_ReplayScreen_contentResizeError = 2404,              ///error = Optional(Error Domain=com.apple.ReplayKit.RPRecordingErrorDomain Code=-5807 "录制因多任务和调整内容大小而中断" UserInfo={NSLocalizedDescription=录制因多任务和调整内容大小而中断})
    YcoreBaseErrorType_ReplayScreen_lostVideoSample = 2405,                  ///录屏功能正常开启，但是无法获取视频帧数据
    
    /** AVWriter */
    YcoreBaseErrorType_AVWriter_Init_ClearOutputPathFileError = 2500,      ///清理音视频导出路径失败
    YcoreBaseErrorType_AVWriter_Init_AssetWriterCreateError = 2501,        ///AVAssetWriter创建失败
    YcoreBaseErrorType_AVWriter_Init_Video_InputCreateError = 2502,         ///视频写入对象创建失败
    YcoreBaseErrorType_AVWriter_Init_Audio_InputCreateError = 2503,         ///音频写入对象创建失败
    YcoreBaseErrorType_AVWriter_Input_Video_NullBuffer = 2504,              ///buffer为空,写入失败
    YcoreBaseErrorType_AVWriter_Input_Video_NotReadyForMoreMediaData = 2505,///video的input.readyForMoreMediaData为NO
    YcoreBaseErrorType_AVWriter_Input_Video_AppendError = 2506,             ///video的input.appendPixelBuffer失败
    YcoreBaseErrorType_AVWriter_Input_Audio_NullBuffer = 2507,
    YcoreBaseErrorType_AVWriter_Input_Audio_NotReadyForMoreMediaData = 2508,///audio的input.readyForMoreMediaData为NO
    YcoreBaseErrorType_AVWriter_Input_Audio_AppendError = 2509,             ///audio的input.appendPixelBuffer失败
    YcoreBaseErrorType_AVWriter_Input_Audio_DataStuffBufferError = 2510,    ///audio的data数据填充buffer失败
    YcoreBaseErrorType_AVWriter_Output_FileNotExists = 2511,                 ///导出文件不存在
    YcoreBaseErrorType_AVWriter_FinishError = 2512,                          ///writer finish发生错误
    YcoreBaseErrorType_AVWriter_OutputPath_Null = 2513,                      ///导出路径为空
    
    /** OSS上传 */
    YcoreBaseErrorType_OSS_SignerCredentialFailed = 2600,                    ///签名授权失败
    YcoreBaseErrorType_OSS_Upload_FileNotExists = 2601,                      ///上传文件不存在
    YcoreBaseErrorType_OSS_Upload_TaskError = 2602,                          ///上传任务执行失败
    
    /** TTS */
    YcoreBaseErrorType_TTS_ContentError = 2700,                              ///合成内容非字符串或者长度为0
    YcoreBaseErrorType_TTS_RequestFailed = 2701,                             ///tts请求失败
    YcoreBaseErrorType_TSS_PcmFileNotExist = 2702,                           ///pcm文件不存在
    YcoreBaseErrorType_TTS_PcmToMp3Failed = 2703,                            ///pcm转MP3失败
    
    /** ASR（语音识别） */
    YcoreBaseErrorType_ASR_Error = 2800,                                     ///语音识别发生错误
    YcoreBaseErrorType_ASR_Fail = 2801,                                      ///语音识别失败
    YcoreBaseErrorType_ASR_Microphone_Unavailable = 2802,                    ///麦克风不可用
    
    /** 签字 */
    YcoreBaseErrorType_Sign_BjcaSign_ParameterConfigurationError = 2900,        ///创建CA签字时，签名参数配置错误
    
    /** http */
    YcoreBaseErrorType_Http_GetAgentImageError = 3000,                       ///下载业务员执业证失败
    YcoreBaseErrorType_Http_GetPDFFileError = 3001,                         ///下载PDF文件失败
    YcoreBaseErrorType_Http_GetPDFFileVoiceContentError = 3002,           ///下载PDF文件语音播报文本失败
    YcoreBaseErrorType_Http_GetSignQrcodeError = 3003,                       ///下载签名二维码失败
    YcoreBaseErrorType_Http_GetSignImageError = 3004,                       ///下载签名结果图片失败
    YcoreBaseErrorType_Http_GetFileError = 3005,                         ///下载文件失败
    YcoreBaseErrorType_Http_GetFileIsNullError = 3006,                         ///下载的内容为空
    YcoreBaseErrorType_Http_RequestEstablishmentError = 3007,                  ///建立请求失败，如：网络不可用，网络连接超时，无法访问等
    YcoreBaseErrorType_Http_ResponseSerializationError = 3008,               ///返回结果序列化失败，即解析失败
    YcoreBaseErrorType_Http_ResponseNoSuccessError = 3009,               ///有返回结果，但不是成功的结果。
    
    /** 人脸检测 */
    YcoreBaseErrorType_FaceLocation_systemVertionTooLowError = 3100,    ///系统版本过低
    
    /** 录制过程中无法点击勾选的错误原因 */
    YcoreBaseErrorType_Record_NotChoose_TipVoiceContentNotPlay = 3200,         ///话术内容（即subTipModel的voiceContent）未完成播报
    YcoreBaseErrorType_Record_NotChoose_SignVoiceContentNotPlay = 3201,        ///签名提示内容（即subTipModel的signVoiceContent）未完成播报
    YcoreBaseErrorType_Record_NotChoose_ASR_NotFinish = 3202,    ///未完成语音识别
    YcoreBaseErrorType_Record_NotChoose_PDF_NotBrowsed = 3203,  ///PDF文件未完整浏览
    YcoreBaseErrorType_Record_NotChoose_PDF_VoiceContentNotPlay = 3204, ///PDF未播报
    YcoreBaseErrorType_Record_NotChoose_PDF_NotSign = 3205, ///PDF未签名
    YcoreBaseErrorType_Record_NotChoose_AgentLicense_NotShow = 3206,    ///业务员执业证未展示
    YcoreBaseErrorType_Record_NotChoose_NotSign = 3207, ///未签名
    YcoreBaseErrorType_Record_NotChoose_NotRiskAssessment = 3208, ///未完成风险问答
    YcoreBaseErrorType_Record_NotChoose_IdCardRecognize_NotFinish = 3209,    ///未完成身份证识别
    YcoreBaseErrorType_Record_NotChoose_FaceCheck_NotFinish = 3210,    ///未完成人脸认证
    YcoreBaseErrorType_Record_NotChoose_NotAuthorizationAndDeclaration = 3211, ///未完成授权声明
    YcoreBaseErrorType_Record_NotChoose_SealRecognize_NotFinish = 3212,    ///未完成印章识别
    YcoreBaseErrorType_Record_NotChoose_TextRecognize_NotFinish = 3213,    ///未完成文字识别
    
    /** 定位 */
    YcoreBaseErrorType_Location_Error = 3300,    ///定位失败
    
    /** 采集 */
    YcoreBaseErrorType_Capture_Audio_HeadPhone = 3400, ///插入了耳机
    YcoreBaseErrorType_Capture_Audio_Occupation = 3401, ///音频被占用
    YcoreBaseErrorType_Capture_Audio_Interruption = 3402, ///音频中断
    YcoreBaseErrorType_Capture_Audio_NoDataReturned = 3403, ///在检测时间内，没有音频流数据返回
    YcoreBaseErrorType_Capture_Video_NoDataReturned = 3404, ///在检测时间内，没有视频帧数据返回
    
    /** 录制前的环境检查 */
    YcoreBaseErrorType_ReadyRecordFunctionCheck_Authorization_Camera_Unavailable = 3500, ///摄像头功能检测失败，未授权
    YcoreBaseErrorType_ReadyRecordFunctionCheck_Authorization_Microphone_Unavailable = 3501, ///麦克风功能检测失败，未授权
    YcoreBaseErrorType_ReadyRecordFunctionCheck_TTS_NoSound = 3502, ///TTS功能检测失败，无声音
    YcoreBaseErrorType_ReadyRecordFunctionCheck_ASR_Microphone_Unavailable = 3503, ///ASR功能检测失败，麦克风未授权
    YcoreBaseErrorType_ReadyRecordFunctionCheck_ASR_Other = 3504, ///ASR功能检测失败，其他错误
    YcoreBaseErrorType_ReadyRecordFunctionCheck_Brightness_Camera_Unavailable = 3505, ///光线亮度功能检测失败，摄像头未授权
    YcoreBaseErrorType_ReadyRecordFunctionCheck_Brightness_Other = 3506, ///光线亮度功能检测失败，其他错误
    
    /** 可用空间不足 */
    YcoreBaseErrorType_DeviceAvalibleDiskSize_Not_Enough = 3600,
};

NS_ASSUME_NONNULL_BEGIN

@interface YCOBaseError : NSError

@property (nonatomic,assign) YcoreBaseErrorType  errorType;

-(instancetype)initWithErrorType:(YcoreBaseErrorType)errorType;
-(instancetype)initWithErrorType:(YcoreBaseErrorType)errorType systermError:(NSError * _Nullable)error;
-(instancetype)initWithErrorType:(YcoreBaseErrorType)errorType localizedDesc:(NSString * _Nullable)localizedDesc;

-(instancetype)init UNAVAILABLE_ATTRIBUTE;
-(instancetype)initWithCoder:(NSCoder *)coder UNAVAILABLE_ATTRIBUTE;

@end

NS_ASSUME_NONNULL_END
