import { router } from '@kit.ArkUI';
import { BillModel} from '../model/BillModel';
import { AssetModel } from '../model/AssetModel';
import dbUtil from '../common/utils/DbUtil';
import { BillInfo, BILL_COLUMNS } from '../common/bean/BillBean';
import relationalStore from '@ohos.data.relationalStore';
import { hilog } from '@kit.PerformanceAnalysisKit';

const DOMAIN = 0x0000;

@Component
export struct MainPage {
  @Prop @Watch('loadData') refreshKey: number = 0;
  @State yearMonth: string = '';
  @State balance: number = 0;
  @State totalIncome: number = 0;
  @State totalExpense: number = 0;
  @State financialStatus: string = 'healthy';
  @State largeExpense: BillInfo | null = null;
  @State totalAssetsValue: number = 0;
  @State netAssetsValue: number = 0;
  @State totalLiabilitiesValue: number = 0;

  async aboutToAppear() {
    try {
      await this.loadData();
    } catch (e) {
      hilog.error(DOMAIN, 'testTag', 'MainPage loadData 失败: %{public}s', JSON.stringify(e));
    }
  }

  async loadData() {
    const now = new Date();
    this.yearMonth = `${now.getFullYear()}-${String(now.getMonth() + 1).padStart(2, '0')}`;

    let allPredicates: relationalStore.RdbPredicates = new relationalStore.RdbPredicates('Bill');
    const allBills: BillInfo[] = await dbUtil.queryForList<BillInfo>(allPredicates, BILL_COLUMNS);
    hilog.info(DOMAIN, 'testTag', 'MainPage: Bill表总数 = %{public}d', allBills.length);

    this.totalIncome = await BillModel.getMonthIncome();
    this.totalExpense = await BillModel.getMonthExpense();
    this.balance = await BillModel.getMonthBalance();
    this.financialStatus = await BillModel.getFinancialStatus();
    this.largeExpense = await BillModel.getLatestLargeExpense();

    // 加载资产汇总
    this.totalAssetsValue = await AssetModel.getTotalAssets();
    this.totalLiabilitiesValue = await AssetModel.getTotalLiabilities();
    this.netAssetsValue = await AssetModel.getNetAssets();

    hilog.info(DOMAIN, 'testTag', 'MainPage: 收入=%{public}d, 支出=%{public}d, 结余=%{public}d',
      this.totalIncome, this.totalExpense, this.balance);
  }

  build() {
    Column() {

      Row(){
        Text('首页').margin({left:10,top:10}).fontWeight(FontWeight.Bold).fontSize(25)
      }.width('100%').height(50).background(Color.White)

      //绿色卡片
      Column() {
        Row() {
          Text(this.yearMonth).margin({ left: 20, right: 140 }).fontColor('#ffffffff')
          Text('本月结余').fontColor('#ffffffff')
        }.width('100%')
        .height(20)
        .margin({ top: 10 })


        Text(`¥${this.balance.toFixed(2)}`).height(80).fontColor('#ffffffff').fontSize(25)

        Row() {
          Text('收入')
            .fontSize(13)
            .fontColor('#ffffffff')
            .margin({ left: 30, right: 160 })

          Text('支出')
            .fontSize(13)
            .fontColor('#ffffffff')
        }
        .width('100%')
        .margin({ bottom: 4 })  // 与数据行的间距

        // 第二行：数据
        Row() {
          Text(`¥${this.totalIncome.toFixed(2)}`)
            .fontSize(16)
            .fontColor('#ffffffff')
            .fontWeight(FontWeight.Bold)
            .margin({ left: 20, right: 110 })

          Text(`¥${this.totalExpense.toFixed(2)}`)
            .fontSize(16)
            .fontColor('#ffffffff')
            .fontWeight(FontWeight.Bold)
        }
        .width('100%')

        Row() {
        }
        .width('100%')
      }
      .width('80%')
      .height(160)
      .borderRadius(20)
      .margin({ top: 40, bottom: 13 })
      .backgroundColor('#ff41922f')
      .shadow({
        radius:20,
        color:'rgba(0, 0, 0, 0.15)'
      })

      //下方白色卡片1
      Column() {
        Row() {
          Text(this.financialStatus === 'healthy' ? '✅ 财务状况健康' : '⚠️ 财务状况预警')
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .fontColor(this.financialStatus === 'healthy' ? '#34C759' : '#FF3B30')
        }
        .width('100%')
        .padding({ left: 16, right: 16 })
        .height('100%')
        .alignItems(VerticalAlign.Center)
      }
      .width('80%')
      .height(50)
      .borderRadius(10)
      .margin({ bottom: 13 })
      .backgroundColor(Color.White)
      .shadow({
        radius:10,
        color:'rgba(0, 0, 0, 0.15)'
      })

      //下方白色卡片2
      Column() {
        Row() {
          Text('智能提示')
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
          Blank()
          Text('查看详情')
            .fontSize(12)
            .fontColor('#007AFF')
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 12 ,bottom:20})

        Column() {
          if (this.largeExpense === null) {
            Text('暂无大额支出，继续保持！')
              .fontSize(13)
              .fontColor('#666666')
              .padding({ top: 8, bottom: 12 })
          } else {
            Row() {
              Text(`${this.largeExpense.type} ${this.largeExpense.remark ? '· ' + this.largeExpense.remark : ''}`)
                .fontSize(14)
              Blank()
              Text(`-¥${this.largeExpense.amount.toFixed(2)}`)
                .fontSize(14)
                .fontColor('#FF3B30')
            }
            .width('100%')
            .padding({ left: 16, right: 16, top: 4, bottom: 4 })
          }
        }
        .width('100%')
        .padding({ bottom: 12 })
      }
      .width('80%')
      .height(100)
      .borderRadius(15)
      .margin({ bottom: 13 })
      .backgroundColor(Color.White)
      .shadow({
        radius:15,
        color:'rgba(0, 0, 0, 0.15)'
      })

      //下方白色卡片3
      Column() {
        Row() {
          Text('资产概况')
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
          Blank()
          Button() {
            Row() {
              Text('查看详情').fontSize(10)
              Image($r('app.media.ic_arrow_right')).width(10)
            }
          }
          .width(70)
          .height(25)
          .backgroundColor(Color.Orange)
          .borderRadius(8)
          .onClick(() => {
            router.pushUrl({
              url: 'Views/AssetDetailView'
            })
          })
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 12 })

        Row() {
          Column() {
            Text('总资产')
              .fontSize(12)
              .fontColor('#999999')
            Text(`¥${(this.totalAssetsValue / 10000).toFixed(1)}万`)
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor('#34C759')
              .margin({ top: 4 })
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Center)

          Column() {
            Text('净资产')
              .fontSize(12)
              .fontColor('#999999')
            Text(`¥${(this.netAssetsValue / 10000).toFixed(1)}万`)
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.netAssetsValue >= 0 ? '#007AFF' : '#FF3B30')
              .margin({ top: 4 })
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Center)

          Column() {
            Text('负债')
              .fontSize(12)
              .fontColor('#999999')
            Text(`¥${(this.totalLiabilitiesValue / 10000).toFixed(1)}万`)
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor('#FF3B30')
              .margin({ top: 4 })
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Center)
        }
        .width('100%')
        .padding({ top: 8, bottom: 12 })
      }
      .width('80%')
      .height(130)
      .borderRadius(15)
      .margin({ bottom: 50 })
      .backgroundColor(Color.White)
      .shadow({
        radius:15,
        color:'rgba(0, 0, 0, 0.15)'
      })

      Button({ type: ButtonType.Normal, stateEffect: true }) {
        Row() {
          Image($r('app.media.ic_add_resource'))
            .width(20)
            .height(30)
            .margin({ left: 12 })
          Text('记一笔')
            .fontSize(14)
            .fontColor(Color.White)
            .margin({ left: 5, right: 12 })
        }
        .alignItems(VerticalAlign.Center)
      }
      .borderRadius(18)
      .backgroundColor(Color.Green)
      .width(190)
      .height(40)
      .onClick(() => {
        router.pushUrl({
          url: 'Views/MakeNoteView'
        })
      })
      .margin({ bottom: 10 })
    }
    .height('100%')
    .width('100%')
    .backgroundColor('#F5F5F5')
    .justifyContent(FlexAlign.Start)
    .alignItems(HorizontalAlign.Center)
  }
}