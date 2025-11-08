//
//  YcoreUploadingCertificatesViewController.m
//  YcoreRecordSDK
//
//  Created by glw on 2022/11/24.
//

#import "YcoreUploadingCertificatesViewController.h"

// util
#import "YCOHttpManager.h"

// logic
#import "YcoreUploadCertificateLogic.h"

// model
#import "YcoreCertificateModel.h"

// view
#import "LEEAlert.h"
#import "YcoreMessageAlert.h"
#import "UIImage+YcoreAdd.h"
#import <MJRefresh/MJRefresh.h>
#import "YcoreCertificateListTableViewCell.h"
#import "YcoreCerificateListTableHeaderView.h"

// viewController
#import "YcoreImagePickerViewController.h"
#import "YcoreIdCardCameraViewController.h"

@interface YcoreUploadingCertificatesViewController ()<UITableViewDelegate, UITableViewDataSource>

@property (nonatomic,strong) UITableView *tableView;

@property (nonatomic,strong) YcoreUploadCertificateLogic *logic;

@end

@implementation YcoreUploadingCertificatesViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    
    self.title = @"证件上传";
    [self.tableView.mj_header beginRefreshing];
}

#pragma mark — 选择图片
/** 选择证件方式 */
- (void)showPcikWayWithModel:(YcoreCertificateModel *)model {
    Ycore_WeakSelf(self)
    [LEEAlert actionsheet].config.LeeAction(@"拍照", ^{
        [weakself cameraWithModel:model];
    }).LeeAction(@"相册", ^{
        [weakself photoLibraryWithModel:model];
        
    }).LeeCancelAction(@"取消", ^{
        
    }).LeeSupportedInterfaceOrientations(UIInterfaceOrientationMaskPortrait).LeeShow();
}

- (void)cameraWithModel:(YcoreCertificateModel *)model {
    switch (model.type) {
        case YcoreCertificateType_IdCardBack:
        case YcoreCertificateType_IdCardFront:
        {
            YcoreIdCardCameraViewController *vc = [[YcoreIdCardCameraViewController alloc] init];
            vc.isFront = model.type == YcoreCertificateType_IdCardFront;
            Ycore_WeakSelf(self)
            vc.cutIdCardBlock = ^(NSString * _Nonnull imageBase64Str) {
                [weakself uploadCertificateImage:[UIImage yc_imageWithBase64String:imageBase64Str] model:model];
            };
            vc.modalPresentationStyle = UIModalPresentationFullScreen;
            [self presentViewController:vc animated:YES completion:nil];
        }
            break;
            
        default:
        {
            Ycore_WeakSelf(self)
            [[YcoreImagePickerViewController sharedInstance] imagePickerWithPresentViewController:self sourceType:YcoreImagePickerSourceTypeCamera completion:^(UIImage * _Nullable image, NSError * _Nullable error) {
                if (error)
                    [weakself.hud warningWithMessaege:error.localizedDescription];
                else if (image)
                    [weakself uploadCertificateImage:image model:model];
                
            }];
        }
            break;
    }
}

- (void)photoLibraryWithModel:(YcoreCertificateModel *)model {
    Ycore_WeakSelf(self)
    [[YcoreImagePickerViewController sharedInstance] imagePickerWithPresentViewController:self sourceType:YcoreImagePickerSourceTypePhotoLibrary completion:^(UIImage * _Nullable image, NSError * _Nullable error) {
        if (error)
            [weakself.hud warningWithMessaege:error.localizedDescription];
        else if (image) {
            switch (model.type) {
                case YcoreCertificateType_IdCardBack:
                case YcoreCertificateType_IdCardFront:
                    [weakself cutIdcardImage:image model:model];
                    break;
                    
                default:
                    [weakself uploadCertificateImage:image model:model];
                    break;
            }
        }
        
    }];
}

#pragma mark — http
/** 下载已上传的证件 */
- (void)downloadCertificate {
    Ycore_WeakSelf(self)
    [self.logic downloadCertificateWithCompletion:^(YCOBaseError * _Nullable error) {
        [weakself.tableView.mj_header endRefreshing];
        if (error)
            [weakself.hud warningWithMessaege:error.localizedDescription];
        [weakself.tableView reloadData];
    }];
}

/** 上传证件 */
- (void)uploadCertificateImage:(UIImage *)image model:(YcoreCertificateModel *)model {
    [self.hud loadingWithMessage:@"证件上传中..."];
    Ycore_WeakSelf(self)
    [weakself.logic uploadCertificateImage:image model:model completion:^(NSString * _Nullable objectId, NSString * _Nullable url, YCOBaseError * _Nullable error) {
        [weakself.hud dismiss];
        if (error) {
            [YcoreMessageAlert alert].title(@"上传证件图片失败").message(error.localizedDescription).confirmAction(@"重试", ^{
                [weakself uploadCertificateImage:image model:model];
            }).cancelAction(@"取消", ^{
                
            }).showAction();
        }
        else {
            [weakself saveOrUdpateCertificateWithObjectId:objectId url:url model:model];
        }
    }];
}

/** 更新用户证件图片信息 */
- (void)saveOrUdpateCertificateWithObjectId:(NSString *)objectId url:(NSString *)url model:(YcoreCertificateModel *)model {
    [self.hud loadingWithMessage:@"证件上传中..."];
    Ycore_WeakSelf(self)
    [self.logic saveOrUdpateCertificateWithObjectId:objectId url:url model:model completion:^(YCOBaseError * _Nullable error) {
        [weakself.hud dismiss];
        if (error) {
            [YcoreMessageAlert alert].title(@"保存或更新证件信息失败").message(error.localizedDescription).confirmAction(@"重试", ^{
                [weakself saveOrUdpateCertificateWithObjectId:objectId url:url model:model];
            }).cancelAction(@"取消", ^{
                
            }).showAction();
        }
        else {
            [weakself.tableView reloadData];
        }
    }];
}

/** 识别并裁剪图片中的身份证 */
- (void)cutIdcardImage:(UIImage *)image model:(YcoreCertificateModel *)model {
    [self.hud loadingWithMessage:@"识别图片中的身份证中..."];
    Ycore_WeakSelf(self)
    [[YCOHttpManager sharedInstance] cutOutIdCardImageWithImage:image isFront:model.type == YcoreCertificateType_IdCardFront success:^(NSString * _Nonnull imgBase64Str) {
        [weakself.hud dismiss];
        [weakself uploadCertificateImage:[UIImage yc_imageWithBase64String:imgBase64Str] model:model];
    } failure:^(YCOBaseError * _Nonnull error) {
        [weakself.hud dismiss];
        [YcoreMessageAlert alert].title(@"识别图片中的身份证失败").message(error.localizedDescription).confirmAction(@"重试", ^{
            [weakself cutIdcardImage:image model:model];
        }).cancelAction(@"取消", ^{
            
        }).showAction();
    }];
}

#pragma mark ————— UITableViewDataSource —————
-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    return self.logic.dataSource.count;
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    YcoreCertificateListTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"YcoreCertificateListTableViewCell" forIndexPath:indexPath];
    cell.model = [self.logic getModelAtIndex:indexPath.row];
    return cell;
}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    
    YcoreCertificateModel *model = [self.logic getModelAtIndex:indexPath.row];
    [self showPcikWayWithModel:model];
}


#pragma mark - 懒加载
- (UITableView *)tableView {
    if (!_tableView) {
        _tableView = [[UITableView alloc] initWithFrame:CGRectZero];
        _tableView.delegate = self;
        _tableView.dataSource = self;
        _tableView.estimatedRowHeight = 100;
        _tableView.rowHeight = UITableViewAutomaticDimension;
        _tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
        [_tableView registerClass:[YcoreCertificateListTableViewCell class] forCellReuseIdentifier:@"YcoreCertificateListTableViewCell"];
        MJRefreshNormalHeader *header = [MJRefreshNormalHeader headerWithRefreshingTarget:self refreshingAction:@selector(downloadCertificate)];
        header.automaticallyChangeAlpha = YES;
        _tableView.mj_header = header;
        
//        YcoreCerificateListTableHeaderView *headerView = [[YcoreCerificateListTableHeaderView alloc] initWithFrame:CGRectMake(0, 0, Ycore_ScreenWidth, Ycore_Height(80))];
//        _tableView.tableHeaderView = headerView;
        
        [self.view addSubview:_tableView];
        [_tableView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self.view);
        }];
    }
    return _tableView;
}

- (YcoreUploadCertificateLogic *)logic {
    if (!_logic) {
        _logic = [[YcoreUploadCertificateLogic alloc] init];
    }
    return _logic;
}

@end
