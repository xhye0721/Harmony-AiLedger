import { BillInfo } from '../common/bean/BillBean';
import { BillModel } from '../model/BillModel';
import { router } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';

const DOMAIN = 0x0000;

@Component
@Entry

export struct BillView {
  @Prop @Watch('loadData') refreshKey: number = 0;

  @State allBills: BillInfo[] = [];      // 存所有账单
  @State displayBills: BillInfo[] = [];   // 存筛选后要显示的账单
  @State selectedTab: number = 0;         // 0=全部, 1=支出, 2=收入

  @State selectedYearMonth: string = '';

  @State totalIncome: number = 0;
  @State totalExpense: number = 0;

  async aboutToAppear() {
    try {
      await this.loadData();
    } catch (e) {
      hilog.error(DOMAIN, 'testTag', 'BillView loadData 失败: %{public}s', JSON.stringify(e));
    }
  }

  filterBills() {
    if (this.selectedTab === 0) {
      this.displayBills = this.allBills;
    } else if (this.selectedTab === 1) {
      this.displayBills = this.allBills.filter(bill => bill.direction === 0);  // 支出
    } else if (this.selectedTab === 2) {
      this.displayBills = this.allBills.filter(bill => bill.direction === 1);  // 收入
    }
  }

  @Builder
  BillList() {
    Scroll() {
      Column() {
        ForEach(this.displayBills, (bill: BillInfo) => {
          // 每条数据一张白色卡片
          Row() {
            // 首字圆圈
            Text(bill.type.charAt(0))
              .fontSize(16)
              .fontColor(Color.White)
              .fontWeight(FontWeight.Bold)
              .textAlign(TextAlign.Center)
              .width(38)
              .height(38)
              .borderRadius(19)
              .backgroundColor('#34C759')

            // 类型名称
            Text(bill.type)
              .fontSize(16)
              .margin({ left: 12 })

            Blank()

            // 金额
            Text(`${bill.direction === 0 ? '-' : '+'}¥${bill.amount.toFixed(2)}`)
              .fontColor(bill.direction === 0 ? '#FF3B30' : '#34C759')
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
          }
          .width('100%')
          .padding(14)
          .backgroundColor(Color.White)
          .borderRadius(12)
          .shadow({
            radius: 6,
            color: 'rgba(0,0,0,0.08)',
            offsetY: 2
          })
          .margin({ bottom: 10 })
        }, (bill: BillInfo) => bill.id?.toString())
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 12, bottom: 4 })
    }
    .layoutWeight(1)
    .width('100%')
    .scrollBar(BarState.Off)
  }

  async loadData() {
    // 首次加载默认当前月份
    if (!this.selectedYearMonth) {
      const now = new Date();
      this.selectedYearMonth = `${now.getFullYear()}-${String(now.getMonth() + 1).padStart(2, '0')}`;
    }

    // 查询选中月份的账单，按日期倒序（最新的在上面）
    const bills = await BillModel.getBillsByMonth(this.selectedYearMonth);
    bills.sort((a, b) => b.date.localeCompare(a.date));
    this.allBills = bills;

    // 按支出/收入筛选
    this.filterBills();

    // 从当月账单计算收入支出
    let income = 0;
    let expense = 0;
    bills.forEach(bill => {
      if (bill.direction === 1) {
        income += bill.amount;
      } else {
        expense += bill.amount;
      }
    });
    this.totalIncome = income;
    this.totalExpense = expense;
  }

  showMonthPicker() {
    const parts = this.selectedYearMonth.split('-');
    const year = Number(parts[0]);
    const month = Number(parts[1]);
    DatePickerDialog.show({
      selected: new Date(year, month - 1, 1),
      onAccept: (value: DatePickerResult) => {
        const pickedYear = value.year ?? new Date().getFullYear();
        const pickedMonth = (value.month ?? 0) + 1;
        this.selectedYearMonth = `${pickedYear}-${String(pickedMonth).padStart(2, '0')}`;
        this.loadData();
      }
    });
  }

  build() {

    Column() {
      // 顶部标题栏
      Column() {
        Text('账单').fontWeight(FontWeight.Bold).alignSelf(ItemAlign.Start).fontSize(25).margin({top:10,left:10})

        Button('类型管理')
          .alignSelf(ItemAlign.End)
          .margin({bottom:15})
          .fontWeight(FontWeight.Bold)
          .height(25)
          .width(100)
          .backgroundColor(Color.Gray)
          .onClick(()=>{
            router.pushUrl({
              url: 'Views/BillTypeView'
            })
          })
        Row() {
          Text('总收入').margin({right:100}).fontColor(Color.Gray)
          Text('总支出').fontColor(Color.Gray)
        }
        .margin({bottom:15})
        Row() {
          Text(`¥${this.totalIncome.toFixed(2)}`).margin({ right: 100 }).fontColor(Color.Green)
          Text(`¥${this.totalExpense.toFixed(2)}`).fontColor(Color.Red)
        }
      }
      .backgroundColor(Color.White)
      .height(160).width('100%')

      // 筛选栏
      Row(){

        Text('< '+ this.selectedYearMonth + ' >')
          .margin({ left: 10, right: 10 })
          .fontColor('#ff000000')
          .onClick(() => { this.showMonthPicker(); })

        Button('全部')
          .fontWeight(FontWeight.Bold)
          .backgroundColor(this.selectedTab === 0 ? '#87CEEB' : Color.Gray)
          .height(25)
          .width(50)
          .onClick(() => {
            this.selectedTab = 0;
            this.filterBills();
          })
        Button('支出')
          .fontWeight(FontWeight.Bold)
          .backgroundColor(this.selectedTab === 1 ? '#87CEEB' : Color.Gray)
          .height(25)
          .width(50)
          .onClick(() => {
            this.selectedTab = 1;
            this.filterBills();
          })
        Button('收入')
          .fontWeight(FontWeight.Bold)
          .backgroundColor(this.selectedTab === 2 ? '#87CEEB' : Color.Gray)
          .height(25)
          .width(50)
          .onClick(() => {
            this.selectedTab = 2;
            this.filterBills();
          })
      }.height('8%')
      .width('80%')

      // 账单卡片列表（可滚动，自动撑满剩余空间）
      this.BillList()

      // 底部绿色加号按钮（始终在导航栏上方）
      Row() {
        Blank()
        Button('+')
          .backgroundColor(Color.Green)
          .fontColor(Color.White)
          .fontSize(28)
          .fontWeight(FontWeight.Bold)
          .width(52)
          .height(52)
          .borderRadius(26)
          .shadow({
            radius: 8,
            color: 'rgba(0,0,0,0.2)',
            offsetY: 3
          })
          .onClick(() => {
            router.pushUrl({
              url: 'Views/MakeNoteView'
            })
          })
      }
      .width('100%')
      .padding({ right: 20, bottom: 10 })

    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }
}
