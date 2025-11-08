//
//  YcoreTransactionInfoViewController.m
//  YcoreRecordSDK
//
//  Created by glw on 2022/11/2.
//

#import "YcoreTransactionInfoViewController.h"

///view
#import "YcoreMessageAlert.h"
#import "YcoreMediaManagerSectionHeaderView.h"
#import "YcoreTransactionInfoCollectionViewCell.h"


///vc
#import "YcoreMediaManagerViewController.h"

///Util
#import "YCOHttpManager.h"
#import "NSArray+YcoreAdd.h"


///DB
#import "YcoreTransactionDAO.h"


///model
#import "YcoreTransactionParamModel.h"

@interface YcoreTransactionInfoViewController ()<UICollectionViewDataSource>

@property (nonatomic,strong) YcoreTransactionBean *transaction;

@property (nonatomic,strong) NSArray *dataSource;

@property (nonatomic,strong) UICollectionView *collectionView;

@property (nonatomic,strong) UIButton *nextBtn;

@end

@implementation YcoreTransactionInfoViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    self.title = @"业务信息";
    self.transaction = [YcoreTransactionDAO getTransactionById:self.transactionId];
    [self setupView];
    [self requestTransactionLastInfo];
}

/** 请求保单的最新信息 */
- (void)requestTransactionLastInfo {
    [self.hud loadingWithMessage:@"获取业务详情中..."];
    
    Ycore_WeakSelf(self)
    [[YCOHttpManager sharedInstance] getTransactionInfoWithBusinessKey:self.transaction.businessKey success:^(NSDictionary * _Nonnull responseObject) {
        
        [weakself.hud dismiss];
        NSArray *content = responseObject[YcoreResponseContentKey];
        if (Ycore_ValidArray(content))
            [weakself dealRequestInfo:content];
        else
            [weakself showAlertWithFailMsg:@"返回数据无法解析"];
        
    } failure:^(YCOBaseError * _Nonnull error) {
        
        [weakself.hud dismiss];
        [weakself showAlertWithFailMsg:error.localizedDescription];
        
    }];
}

- (void)showAlertWithFailMsg:(NSString *)msg {
    Ycore_WeakSelf(self)
    [YcoreMessageAlert alert].title(@"温馨提示").message(msg).confirmAction(@"重试", ^{
        [weakself requestTransactionLastInfo];
    }).cancelAction(@"返回", ^{
        [weakself backBtnClicked];
    }).showAction();
}

/** 处理请求的保单信息 */
- (void)dealRequestInfo:(NSArray *)info {
    ///更新本地数据库中保单的meta参数
    self.transaction.transactionMeta = [info yc_jsonString];
    [YcoreTransactionDAO insertOrReplaceTransaction:self.transaction];
    
    ///解析并显示参数信息
    NSArray *paramList = [NSArray yy_modelArrayWithClass:[YcoreTransactionParamModel class] json:info];
    NSMutableArray *arr = [NSMutableArray array];
    
    for (NSInteger i = 0; i < paramList.count; i++) {
        YcoreTransactionParamModel *param = paramList[i];
        YcoreTransactionInfoItemModel *model = [YcoreTransactionInfoItemModel new];
        model.title = param.name;
        model.detail = param.stringValue;
        [arr addObject:model];
    }
    self.dataSource = [arr copy];
    
    [self.collectionView reloadData];
}

- (void)nextBtnClicked {
    YcoreMediaManagerViewController *vc = [[YcoreMediaManagerViewController alloc] init];
    vc.transactionId = self.transactionId;
    vc.isEditing = YES;
    [self.navigationController pushViewController:vc animated:YES];
}

#pragma mark - UICollectionViewDataSource
-(NSInteger)numberOfSectionsInCollectionView:(UICollectionView *)collectionView
{
    return 1;
}
-(NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section
{
    return 1;
}

-(UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath
{
    YcoreTransactionInfoCollectionViewCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"YcoreTransactionInfoCollectionViewCell" forIndexPath:indexPath];
    [cell loadWithDataSource:self.dataSource];
    return cell;
}

- (UICollectionReusableView *)collectionView:(UICollectionView *)collectionView viewForSupplementaryElementOfKind:(NSString *)kind atIndexPath:(NSIndexPath *)indexPath {
    YcoreMediaManagerSectionHeaderView *header = [collectionView dequeueReusableSupplementaryViewOfKind:kind withReuseIdentifier:@"YcoreMediaManagerSectionHeaderView" forIndexPath:indexPath];
    [header setTitle:@"业务信息"];
    return header;
}

#pragma mark — 初始化页面
- (void)setupView
{
    [self.collectionView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.left.right.equalTo(self.view);
        make.bottom.equalTo(self.nextBtn.mas_top).offset(-20);
    }];
    
    [self.nextBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(20);
        make.height.mas_equalTo(45);
        make.centerX.equalTo(self.view);
        make.bottom.mas_equalTo(-Ycore_BottomHeight - 20);
    }];
}

#pragma mark - 懒加载
- (UICollectionView *)collectionView {
    if (!_collectionView) {
        UICollectionViewFlowLayout *layout = [[UICollectionViewFlowLayout alloc] init];
        layout.minimumLineSpacing = 0;
        layout.headerReferenceSize = CGSizeMake(Ycore_ScreenWidth, 50);
        layout.estimatedItemSize = CGSizeMake(Ycore_ScreenWidth, 50);
        _collectionView = [[UICollectionView alloc] initWithFrame:CGRectZero collectionViewLayout:layout];
        _collectionView.backgroundColor = [UIColor clearColor];
        _collectionView.dataSource = self;
        
        NSArray *cellClassNames = @[@"YcoreTransactionInfoCollectionViewCell"];
        [cellClassNames enumerateObjectsUsingBlock:^(NSString *  _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
            [_collectionView registerClass:NSClassFromString(obj) forCellWithReuseIdentifier:obj];
        }];
        [_collectionView registerClass:[YcoreMediaManagerSectionHeaderView class] forSupplementaryViewOfKind:UICollectionElementKindSectionHeader withReuseIdentifier:@"YcoreMediaManagerSectionHeaderView"];
        
        [self.view addSubview:_collectionView];
    }
    return _collectionView;
}

- (UIButton *)nextBtn {
    if (!_nextBtn) {
        _nextBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        _nextBtn.backgroundColor = Ycore_MainColor;
        _nextBtn.layer.cornerRadius = 5;
        _nextBtn.layer.masksToBounds = YES;
        _nextBtn.titleLabel.font = [YcoreFont systemFontOfSize:15];
        [_nextBtn setTitle:@"下一步" forState:UIControlStateNormal];
        [_nextBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        [_nextBtn addTarget:self action:@selector(nextBtnClicked) forControlEvents:UIControlEventTouchUpInside];
        [self.view addSubview:_nextBtn];
    }
    return _nextBtn;
}
@end
