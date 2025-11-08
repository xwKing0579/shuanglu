//
//  YcoreRecordTipListView.h
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/8.
//

#import "YcoreBaseView.h"

///view
#import "YcoreRecordTipPDFCollectionViewCell.h"
#import "YcoreRecordTipTextCollectionViewCell.h"
#import "YcoreRecordTipListImageCollectionViewCell.h"
#import "YcoreRecordTipQrcodeSignCollectionViewCell.h"
#import "YcoreRecordTipListRejectCollectionViewCell.h"
#import "YcoreRecordTipListWebSignCollectionViewCell.h"
#import "YcoreFaceCheckRecognitionCollectionViewCell.h"
#import "YcoreRecordTipListPureTextCollectionViewCell.h"
#import "YcoreRecordSealRecognitionCollectionViewCell.h"
#import "YcoreRecordSpeechRecognitionCollectionViewCell.h"
#import "YcoreRecordTipDrawingBoardSignCollectionViewCell.h"
#import "YcoreRecordTipListDrawingBoardCollectionViewCell.h"
#import "YcoreRecordTipListFaceCheckResultCollectionViewCell.h"
#import "YcoreRecordTipListWebRiskAssessmentCollectionViewCell.h"
#import "YcoreRecordTipListBaseSectionHeaderView.h"
#import "YcoreRecordTipListTextSectionHeaderView.h"
#import "YcoreRecordTipListSignSectionHeaderView.h"


NS_ASSUME_NONNULL_BEGIN

@interface YcoreRecordTipListView : YcoreBaseView

@property (nonatomic,assign) BOOL voiceContentPlayed;

@property (nonatomic,strong) NSArray<YcoreRecordTipListBaseSectionHeaderViewModel *> *dataSource;

- (void)reload;

@end

NS_ASSUME_NONNULL_END
