import { BillModel } from '../model/BillModel';
import { BillInfo } from '../common/bean/BillBean';
import { AssetModel } from '../model/AssetModel';
import { router } from '@kit.ArkUI';

@Component
export struct StatisticsView {
  @State totalIncome: number = 0;
  @State totalExpense: number = 0;
  @State balance: number = 0;
  @State incomeRatio: number = 0;
  @State expenseRatio: number = 0;

  // 本周收支数据
  @State weekIncome: number[] = [0, 0, 0, 0, 0, 0, 0];
  @State weekExpense: number[] = [0, 0, 0, 0, 0, 0, 0];
  @State maxWeekValue: number = 0;

  // 资产汇总
  @State totalAssets: number = 0;
  @State totalLiabilities: number = 0;
  @State netAssets: number = 0;

  // 星期数组
  private weekDays: string[] = ['周一', '周二', '周三', '周四', '周五', '周六', '周日'];
  private yAxisLabels: string[] = ['10000', '8000', '6000', '4000', '2000', '0'];
  private isFirstLoad: boolean = true;

  aboutToAppear() {
    this.loadData();
  }

  onPageShow() {
    // 每次页面显示时刷新数据（首次加载不重复刷新）
    if (!this.isFirstLoad) {
      this.loadData();
    }
    this.isFirstLoad = false;
  }

  async loadData() {
    try {
      const income = await BillModel.getMonthIncome();
      const expense = await BillModel.getMonthExpense();
      this.totalIncome = income;
      this.totalExpense = expense;
      this.balance = income - expense;

      const total = income + expense;
      if (total > 0) {
        this.incomeRatio = income / total;
        this.expenseRatio = expense / total;
      } else {
        this.incomeRatio = 0.5;
        this.expenseRatio = 0.5;
      }

      // 加载资产汇总
      this.totalAssets = await AssetModel.getTotalAssets();
      this.totalLiabilities = await AssetModel.getTotalLiabilities();
      this.netAssets = await AssetModel.getNetAssets();

      await this.loadWeekData();
    } catch (err) {
      console.error('加载收支数据失败:', err);
    }
  }

  async loadWeekData() {
    const bills = await this.getWeekBills();

    this.weekIncome = [0, 0, 0, 0, 0, 0, 0];
    this.weekExpense = [0, 0, 0, 0, 0, 0, 0];
    this.maxWeekValue = 0;

    bills.forEach(bill => {
      const date = new Date(bill.date);
      let dayOfWeek = date.getDay(); // 0=周日, 1=周一, ...
      // 将周日(0)转换为7，使周一为0，周日为6
      if (dayOfWeek === 0) {
        dayOfWeek = 7;
      }
      const index = dayOfWeek - 1; // 周一=0, 周二=1, ..., 周日=6

      if (bill.direction === 1) {
        this.weekIncome[index] += bill.amount;
      } else {
        this.weekExpense[index] += bill.amount;
      }
    });

    const allValues = [...this.weekIncome, ...this.weekExpense];
    this.maxWeekValue = Math.max(...allValues, 1);
  }

  async getWeekBills(): Promise<BillInfo[]> {
    const now = new Date();
    const today = now.getDay();
    const daysToMonday = today === 0 ? 6 : today - 1;
    const monday = new Date(now);
    monday.setDate(now.getDate() - daysToMonday);
    const mondayStr = `${monday.getFullYear()}-${String(monday.getMonth() + 1).padStart(2, '0')}-${String(monday.getDate()).padStart(2, '0')}`;

    const sunday = new Date(monday);
    sunday.setDate(monday.getDate() + 6);
    const sundayStr = `${sunday.getFullYear()}-${String(sunday.getMonth() + 1).padStart(2, '0')}-${String(sunday.getDate()).padStart(2, '0')}`;

    const allBills = await BillModel.getBillsByMonth(`${now.getFullYear()}-${String(now.getMonth() + 1).padStart(2, '0')}`);
    return allBills.filter(bill => bill.date >= mondayStr && bill.date <= sundayStr);
  }

  @Builder
  WeekBarChart() {
    Row() {
      // Y轴标签
      Column() {
        ForEach(this.yAxisLabels, (label: string) => {
          Text(label)
            .fontSize(10)
            .fontColor('#999999')
            .height(32)
            .textAlign(TextAlign.End)
            .width(40)
            .padding({ right: 6 })
        })
      }
      .height(190)
      .justifyContent(FlexAlign.SpaceBetween)

      // 图表区域
      Stack() {
        // 网格线
        Column() {
          ForEach(this.yAxisLabels, (label: string) => {
            Row()
              .width('100%')
              .height(1)
              .backgroundColor('#E8E8E8')
              .height(32)
          })
        }
        .height(160)
        .width('100%')
        .justifyContent(FlexAlign.SpaceBetween)

        // 柱状图
        Row() {
          ForEach(this.weekDays, (day: string, index: number) => {
            Column() {
              // 收入和支出并排显示
              Row() {
                // 收入柱状图（绿色）
                Column()
                  .width(12)
                  .height((this.weekIncome[index] / this.maxWeekValue) * 136)
                  .backgroundColor('#34C759')
                  .borderRadius({ topLeft: 3, topRight: 3 })
                  .margin({ right: 3 })

                // 支出柱状图（红色）
                Column()
                  .width(12)
                  .height((this.weekExpense[index] / this.maxWeekValue) * 136)
                  .backgroundColor('#FF3B30')
                  .borderRadius({ topLeft: 3, topRight: 3 })
              }
              .alignItems(VerticalAlign.Bottom)
              .height(136)

              // 日期标签
              Text(day)
                .fontSize(11)
                .fontColor('#666666')
                .margin({ top: 6 })
            }
            .justifyContent(FlexAlign.End)
            .alignItems(HorizontalAlign.Center)
            .height(190)
            .width(40)
          })
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceEvenly)
        .padding({ left: 4, right: 4 })
      }
      .layoutWeight(1)
      .height(190)
    }
    .width('100%')
    .padding({ top: 4, bottom: 4 })
  }

  build() {
    Column() {
      // 顶部标题
      Column() {
        Text('统计')
          .fontWeight(FontWeight.Bold)
          .alignSelf(ItemAlign.Start)
          .fontSize(25)
          .margin({ top: 10, left: 10 })
      }
      .backgroundColor(Color.White)
      .height(60)
      .width('100%')

      // 可滚动内容
      Scroll() {
        Column() {
          // 1. 资产概览卡片
          Column() {
            Text('资产概览')
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .margin({ top: 12, bottom: 12 })
              .alignSelf(ItemAlign.Start)
              .padding({ left: 16 })

            Row() {
              Text('总资产')
                .fontSize(14)
                .fontColor('#666666')
                .layoutWeight(1)
                .textAlign(TextAlign.Center)
              Text('总负债')
                .fontSize(14)
                .fontColor('#666666')
                .layoutWeight(1)
                .textAlign(TextAlign.Center)
              Text('净资产')
                .fontSize(14)
                .fontColor('#666666')
                .layoutWeight(1)
                .textAlign(TextAlign.Center)
            }
            .width('100%')
            .padding({ left: 16, right: 16 })

            Row() {
              Text(`¥${(this.totalAssets / 10000).toFixed(1)}万`)
                .fontSize(16)
                .fontWeight(FontWeight.Bold)
                .fontColor('#34C759')
                .layoutWeight(1)
                .textAlign(TextAlign.Center)
              Text(`¥${(this.totalLiabilities / 10000).toFixed(1)}万`)
                .fontSize(16)
                .fontWeight(FontWeight.Bold)
                .fontColor('#FF3B30')
                .layoutWeight(1)
                .textAlign(TextAlign.Center)
              Text(`¥${(this.netAssets / 10000).toFixed(1)}万`)
                .fontSize(16)
                .fontWeight(FontWeight.Bold)
                .fontColor(this.netAssets >= 0 ? '#007AFF' : '#FF3B30')
                .layoutWeight(1)
                .textAlign(TextAlign.Center)
            }
            .width('100%')
            .padding({ left: 16, right: 16, top: 4 })
          }
          .backgroundColor(Color.White)
          .borderRadius(12)
          .width('100%')
          .margin({ top: 12 })
          .padding({ bottom: 16 })

          // 2. 收支概览卡片
          Column() {
            Row() {
              Row()
                .width(40)
                .height(20)

              Text('收支概览')
                .fontSize(16)
                .fontWeight(FontWeight.Medium)
                .margin({ top: 12, bottom: 8 })
                .padding({ left: 4 })

              Blank()

              Text(`收入${this.totalIncome.toFixed(2)}元|支出${this.totalExpense.toFixed(2)}元`)
                .fontSize(14)
                .fontColor('#666666')
                .margin({ top: 12, bottom: 8, right: 16 })
            }
            .width('100%')

            // 环形统计图
            Row() {
              Stack() {
                // 收入扇形（绿色）
                Circle()
                  .width(120)
                  .height(120)
                  .fill('transparent')
                  .stroke('#34C759')
                  .strokeWidth(12)
                  .strokeDashArray([this.incomeRatio * 377, 377 - this.incomeRatio * 377])
                  .strokeDashOffset(-94.25)
                  .rotate({ angle: -90 })

                // 支出扇形（红色）
                Circle()
                  .width(120)
                  .height(120)
                  .fill('transparent')
                  .stroke('#FF3B30')
                  .strokeWidth(12)
                  .strokeDashArray([this.expenseRatio * 377, 377 - this.expenseRatio * 377])
                  .strokeDashOffset(-(94.25 + this.incomeRatio * 377))
                  .rotate({ angle: -90 })

                // 中心白色圆点
                Circle()
                  .width(60)
                  .height(60)
                  .fill('#FFFFFF')

                // 中心文字
                Column() {
                  Text('结余')
                    .fontSize(12)
                    .fontColor('#999999')
                  Text(`¥${this.balance.toFixed(2)}`)
                    .fontSize(18)
                    .fontWeight(FontWeight.Bold)
                    .fontColor('#333333')
                }
              }

              // 图例
              Column() {
                Row() {
                  Circle()
                    .width(10)
                    .height(10)
                    .fill('#34C759')
                    .margin({ right: 6 })
                  Text(`收入 ${(this.incomeRatio * 100).toFixed(2)}%`)
                    .fontSize(13)
                    .fontColor('#666666')
                }
                .margin({ bottom: 10 })
                .alignSelf(ItemAlign.Start)

                Row() {
                  Circle()
                    .width(10)
                    .height(10)
                    .fill('#FF3B30')
                    .margin({ right: 6 })
                  Text(`支出 ${(this.expenseRatio * 100).toFixed(2)}%`)
                    .fontSize(13)
                    .fontColor('#666666')
                }
                .alignSelf(ItemAlign.Start)
              }
              .margin({ left: 30 })
            }
            .width('100%')
            .justifyContent(FlexAlign.Center)
            .padding({ top: 8, bottom: 12 })

            Row()
              .height(30)
              .width('100%')
              .margin({ top: 4 })
          }
          .backgroundColor(Color.White)
          .borderRadius(12)
          .width('100%')
          .margin({ top: 12 })
          .padding({ bottom: 12 })

          // 3. 本周收支卡片
          Column() {
            Row() {
              Text('本周收支')
                .fontSize(16)
                .fontWeight(FontWeight.Medium)
                .margin({ top: 12, bottom: 8 })
                .padding({ left: 16 })

              Blank()

              Row() {
                Circle()
                  .width(8)
                  .height(8)
                  .fill('#34C759')
                  .margin({ right: 4 })
                Text('收入')
                  .fontSize(12)
                  .fontColor('#666666')
                  .margin({ right: 12 })

                Circle()
                  .width(8)
                  .height(8)
                  .fill('#FF3B30')
                  .margin({ right: 4 })
                Text('支出')
                  .fontSize(12)
                  .fontColor('#666666')
              }
              .margin({ top: 12, bottom: 8, right: 16 })
            }
            .width('100%')

            // 本周条形统计图
            this.WeekBarChart()

            // 底部预留图标位置
            Row()
              .height(30)
              .width('100%')
              .margin({ top: 4 })
          }
          .backgroundColor(Color.White)
          .borderRadius(12)
          .width('100%')
          .margin({ top: 12 })
          .padding({ bottom: 12 })

          // 4. 详细统计卡片
          Column() {
            Text('详细统计')
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .margin({ top: 12, bottom: 8 })
              .alignSelf(ItemAlign.Start)
              .padding({ left: 16 })

            Column() {
              Row() {
                Text('账单统计')
                  .fontSize(14)
                  .fontWeight(FontWeight.Medium)
                  .margin({ top: 8 })
                  .padding({ left: 16 })
                Blank()
              }
              .width('100%')

              Text('查看每月/每周收支趋势')
                .fontSize(12)
                .fontColor('#999999')
                .margin({ top: 2, bottom: 4 })
                .alignSelf(ItemAlign.Start)
                .padding({ left: 16 })
            }
            .backgroundColor('#F5F5F5')
            .borderRadius(10)
            .width('100%')
            .margin({ top: 6 })
            .padding({ bottom: 10 })
            .onClick(() => {
              router.pushUrl({ url: 'Views/BillStatistics' })
            })

            Column() {
              Row() {
                Text('账单类型统计')
                  .fontSize(14)
                  .fontWeight(FontWeight.Medium)
                  .margin({ top: 8 })
                  .padding({ left: 16 })
                Blank()
              }
              .width('100%')

              Text('查看各类型账单数量与金额')
                .fontSize(12)
                .fontColor('#999999')
                .margin({ top: 2, bottom: 4 })
                .alignSelf(ItemAlign.Start)
                .padding({ left: 16 })
            }
            .backgroundColor('#F5F5F5')
            .borderRadius(10)
            .width('100%')
            .margin({ top: 10 })
            .padding({ bottom: 10 })
            .onClick(() => {
              router.pushUrl({ url: 'Views/BillTypeStatistics' })
            })

            Column() {
              Row() {
                Text('资产统计')
                  .fontSize(14)
                  .fontWeight(FontWeight.Medium)
                  .margin({ top: 8 })
                  .padding({ left: 16 })
                Blank()
              }
              .width('100%')

              Text('查看资产分布与各账户余额')
                .fontSize(12)
                .fontColor('#999999')
                .margin({ top: 2, bottom: 4 })
                .alignSelf(ItemAlign.Start)
                .padding({ left: 16 })
            }
            .backgroundColor('#F5F5F5')
            .borderRadius(10)
            .width('100%')
            .margin({ top: 10, bottom: 8 })
            .padding({ bottom: 10 })
            .onClick(() => {
              router.pushUrl({ url: 'Views/AssetStatistics' })
            })
          }
          .backgroundColor(Color.White)
          .borderRadius(12)
          .width('100%')
          .margin({ top: 12, bottom: 20 })
          .padding({ bottom: 12 })
        }
        .padding({ left: 16, right: 16 })
      }
      .scrollBar(BarState.Off)
      .width('100%')
      .height('100%')
      .backgroundColor('#F5F5F5')
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }
}