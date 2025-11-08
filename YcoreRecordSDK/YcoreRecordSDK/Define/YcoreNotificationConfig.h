//
//  YcoreNotificationConfig.h
//  YcoreRecordSDK
//
//  Created by glw on 2020/12/29.
//

#ifndef YcoreNotificationConfig_h
#define YcoreNotificationConfig_h

static const NSNotificationName YcoreOnlyUploadInWifiNotification = @"YcoreOnlyUploadInWifiNotification";
static const NSNotificationName YcoreLoginStateDidChangeNotification = @"YcoreLoginSuccessNotification";//登录状态改变的通知
static const NSNotificationName YcoreNeedReLoginNotification = @"YcoreNeedReLoginNotification";//需要重新登录的通知
//上传相关的通知
/** 未上传上传一个文件时发出这个通知，更新上传中列表，和选中上传中 */
static const NSNotificationName YcoreNewTransactionWillUploadNotification = @"YcoreNewTransactionWillUploadNotification";
static const NSNotificationName YcoreTransactionRollBackedNotification = @"YcoreTransactionRollBackedNotification";
static const NSNotificationName YcoreTransactionUploadFailedNotification = @"YcoreTransactionUploadFailedNotification";
static const NSNotificationName YcoreAllTransactionUploadFailedNotification = @"YcoreAllTransactionUploadFailedNotification";
static const NSNotificationName YcoreTransactionUploadSucceedNotification = @"YcoreTransactionUploadSucceedNotification";
static const NSNotificationName YcoreTransactionChangedNotification = @"YcoreTransactionChangedNotification";
static const NSNotificationName YcoreTransactionUploadMergingNotification = @"YcoreTransactionUploadMergingNotification";

static const NSNotificationName YcoreNetworkFlowChangedNotification = @"YcoreNetworkFlowChangedNotification";
static const NSNotificationName YcoreUploadProgressChangedNotification = @"YcoreUploadProgressChangedNotification";

/** 首页更新保单通知 */
static const NSNotificationName YcoreTransactionHomeListNeedUpdateFromServiceNotification = @"YcoreTransactionHomeListNeedUpdateFromServiceNotification";

/** 从服务器请求更新保单完成通知 */
static const NSNotificationName YcoreTransactionDidUpdateFromServiceNotification = @"YcoreTransactionDidUpdateFromServiceNotification";

/** PDF文件播报文本播报状态改变通知 */
static const NSNotificationName YcoreRecordPDFVoiceContentPlayStateDidChangedNotification = @"YcoreRecordPDFVoiceContentPlayStateDidChangedNotification";
/** PDF文件翻页通知 */
static const NSNotificationName YcoreRecordPDFTurnPageNotification = @"YcoreRecordPDFTurnPageNotification";
/** 删除录制视频通知 */
static const NSNotificationName YcoreRecordDeleteVideoNotification = @"YcoreRecordDeleteVideoNotification";
/** 录制完成通知 */
static const NSNotificationName YcoreRecordDidFinishNotification = @"YcoreRecordDidFinishNotification";
/** 创建新的保单通知 */
static const NSNotificationName YcoreCreateNewNotification = @"YcoreCreateNewNotification";

/** 创建新的保单通知 */
static const NSNotificationName YcoreTTSPlayProgressNotification = @"YcoreTTSPlayProgressNotification";

/** tabbar mainPage */
static const NSNotificationName YcoreTabbarToMainPageNotification = @"YcoreTabbarToMainPageNotification";

#endif /* YcoreNotificationConfig_h */
