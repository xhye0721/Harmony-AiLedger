import { BillModel } from '../model/BillModel';
import { BillInfo } from '../common/bean/BillBean';
import { router } from '@kit.ArkUI';

@Entry
@Component
export struct BillStatistics {
  @State monthIncome: number = 0;
  @State monthExpense: number = 0;
  @State monthBalance: number = 0;
  @State currentYearMonth: string = '';

  // 本周收支数据
  @State weekIncome: number[] = [0, 0, 0, 0, 0, 0, 0];
  @State weekExpense: number[] = [0, 0, 0, 0, 0, 0, 0];
  @State maxWeekValue: number = 0;

  // 本月每日收支数据
  @State monthDayLabels: string[] = [];
  @State monthDayIncome: number[] = [];
  @State monthDayExpense: number[] = [];
  @State maxMonthDayValue: number = 0;

  // 折线图 Canvas
  @State chartWidth: number = 0;
  // 条形图 Canvas
  @State barChartWidth: number = 0;
  private canvasSettings: RenderingContextSettings = new RenderingContextSettings(true);
  private lineContext: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.canvasSettings);
  private barSettings: RenderingContextSettings = new RenderingContextSettings(true);
  private barContext: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.barSettings);

  private weekDays: string[] = ['周一', '周二', '周三', '周四', '周五', '周六', '周日'];
  private yAxisLabels: string[] = ['10000', '8000', '6000', '4000', '2000', '0'];

  aboutToAppear() {
    const now = new Date();
    this.currentYearMonth = `${now.getFullYear()}年${now.getMonth() + 1}月`;
    this.loadData();
  }

  async loadData() {
    try {
      const now = new Date();
      const yearMonth = `${now.getFullYear()}-${String(now.getMonth() + 1).padStart(2, '0')}`;

      // 获取本月所有账单
      const monthBills = await BillModel.getBillsByMonth(yearMonth);
      let income = 0;
      let expense = 0;
      monthBills.forEach(bill => {
        if (bill.direction === 1) {
          income += bill.amount;
        } else {
          expense += bill.amount;
        }
      });
      this.monthIncome = income;
      this.monthExpense = expense;
      this.monthBalance = income - expense;

      await this.loadWeekData();
      this.loadMonthDayData(monthBills);
    } catch (err) {
      console.error('加载账单数据失败:', err);
    }
  }

  loadMonthDayData(monthBills: BillInfo[]) {
    const now = new Date();
    const daysInMonth = new Date(now.getFullYear(), now.getMonth() + 1, 0).getDate();

    const labels: string[] = [];
    const incomes: number[] = [];
    const expenses: number[] = [];

    for (let d = 1; d <= daysInMonth; d++) {
      labels.push(`${d}`);
      incomes.push(0);
      expenses.push(0);
    }

    monthBills.forEach(bill => {
      const day = new Date(bill.date).getDate();
      const index = day - 1;
      if (bill.direction === 1) {
        incomes[index] += bill.amount;
      } else {
        expenses[index] += bill.amount;
      }
    });

    this.monthDayLabels = labels;
    this.monthDayIncome = incomes;
    this.monthDayExpense = expenses;

    const allValues = [...incomes, ...expenses];
    this.maxMonthDayValue = Math.max(...allValues, 1);

    // 触发折线图绘制
    if (this.chartWidth > 0) {
      this.redrawLineChart();
    }
  }

  async loadWeekData() {
    const bills = await this.getWeekBills();

    this.weekIncome = [0, 0, 0, 0, 0, 0, 0];
    this.weekExpense = [0, 0, 0, 0, 0, 0, 0];
    this.maxWeekValue = 0;

    bills.forEach(bill => {
      const date = new Date(bill.date);
      let dayOfWeek = date.getDay();
      if (dayOfWeek === 0) {
        dayOfWeek = 7;
      }
      const index = dayOfWeek - 1;

      if (bill.direction === 1) {
        this.weekIncome[index] += bill.amount;
      } else {
        this.weekExpense[index] += bill.amount;
      }
    });

    const allValues = [...this.weekIncome, ...this.weekExpense];
    this.maxWeekValue = Math.max(...allValues, 1);

    // 触发条形图绘制
    if (this.barChartWidth > 0) {
      this.redrawBarChart();
    }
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

      // 条形图区域
      Stack() {
        // 绘制网格线和柱状条
        Canvas(this.barContext)
          .width('100%')
          .height(160)
          .onAreaChange((oldValue: Area, newValue: Area) => {
            const w = newValue.width as number;
            if (w > 0 && w !== this.barChartWidth) {
              this.barChartWidth = w;
              this.redrawBarChart();
            }
          })
          .onReady(() => {
            if (this.barChartWidth > 0) {
              this.redrawBarChart();
            }
          })

        // X轴日期标签
        Row() {
          ForEach(this.weekDays, (day: string) => {
            Text(day)
              .fontSize(11)
              .fontColor('#666666')
              .layoutWeight(1)
              .textAlign(TextAlign.Center)
          })
        }
        .width('100%')
        .padding({ left: 4, right: 8 })
        .margin({ top: 166 })
      }
      .layoutWeight(1)
      .height(190)
    }
    .width('100%')
    .padding({ top: 4, bottom: 4 })
  }

  private redrawBarChart() {
    const canvasWidth = this.barChartWidth;
    if (canvasWidth <= 0) return;

    const canvasHeight = 160;
    const plotLeft = 4;
    const plotRight = 8;
    const plotTop = 12;
    const plotBottom = 12;
    const plotWidth = canvasWidth - plotLeft - plotRight;
    const plotHeight = canvasHeight - plotTop - plotBottom;

    const dayCount = 7;

    // 清除画布
    this.barContext.clearRect(0, 0, canvasWidth, canvasHeight);

    // 绘制网格线
    this.barContext.strokeStyle = '#E8E8E8';
    this.barContext.lineWidth = 1;
    const gridLines = 6;
    for (let g = 0; g < gridLines; g++) {
      const y = plotTop + (plotHeight / (gridLines - 1)) * g;
      this.barContext.beginPath();
      this.barContext.moveTo(plotLeft, y);
      this.barContext.lineTo(plotLeft + plotWidth, y);
      this.barContext.stroke();
    }

    // 每个柱组占据的空间
    const stepX = plotWidth / dayCount;
    const barWidth = 12;
    const barGap = 4;
    const maxVal = this.maxWeekValue > 0 ? this.maxWeekValue : 1;

    for (let i = 0; i < dayCount; i++) {
      const groupCenter = plotLeft + stepX * i + stepX / 2;

      // 收入柱（绿色）
      const incomeBarHeight = (this.weekIncome[i] / maxVal) * plotHeight;
      const incomeX = groupCenter - barWidth - barGap / 2;
      const incomeY = plotTop + plotHeight - incomeBarHeight;
      this.barContext.fillStyle = '#34C759';
      this.drawRoundedTopBar(incomeX, incomeY, barWidth, incomeBarHeight, 3);

      // 支出柱（红色）
      const expenseBarHeight = (this.weekExpense[i] / maxVal) * plotHeight;
      const expenseX = groupCenter + barGap / 2;
      const expenseY = plotTop + plotHeight - expenseBarHeight;
      this.barContext.fillStyle = '#FF3B30';
      this.drawRoundedTopBar(expenseX, expenseY, barWidth, expenseBarHeight, 3);
    }
  }

  // 绘制顶部带圆角的柱状条
  private drawRoundedTopBar(x: number, y: number, w: number, h: number, r: number) {
    if (h <= 0) return;
    const ctx = this.barContext;
    const actualR = Math.min(r, w / 2, h);

    ctx.beginPath();
    ctx.moveTo(x, y + h);
    ctx.lineTo(x, y + actualR);
    ctx.arcTo(x, y, x + actualR, y, actualR);
    ctx.lineTo(x + w - actualR, y);
    ctx.arcTo(x + w, y, x + w, y + actualR, actualR);
    ctx.lineTo(x + w, y + h);
    ctx.closePath();
    ctx.fill();
  }

  @Builder
  MonthLineChart() {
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

      // 折线图区域
      Canvas(this.lineContext)
        .layoutWeight(1)
        .height(190)
        .onAreaChange((oldValue: Area, newValue: Area) => {
          const w = newValue.width as number;
          if (w > 0 && w !== this.chartWidth) {
            this.chartWidth = w;
            this.redrawLineChart();
          }
        })
        .onReady(() => {
          if (this.chartWidth > 0) {
            this.redrawLineChart();
          }
        })
    }
    .width('100%')
    .padding({ top: 4, bottom: 4 })
  }

  private redrawLineChart() {
    const canvasWidth = this.chartWidth;
    if (canvasWidth <= 0) return;

    const canvasHeight = 190;
    const plotLeft = 4;
    const plotRight = 8;
    const plotTop = 12;
    const plotBottom = 30; // 底部留空间给 X 轴标签
    const plotWidth = canvasWidth - plotLeft - plotRight;
    const plotHeight = canvasHeight - plotTop - plotBottom;

    const dayCount = this.monthDayLabels.length;
    if (dayCount === 0) return;

    // 清除画布
    this.lineContext.clearRect(0, 0, canvasWidth, canvasHeight);

    // 绘制网格线
    this.lineContext.strokeStyle = '#E8E8E8';
    this.lineContext.lineWidth = 1;
    const gridLines = 6;
    for (let g = 0; g < gridLines; g++) {
      const y = plotTop + (plotHeight / (gridLines - 1)) * g;
      this.lineContext.beginPath();
      this.lineContext.moveTo(plotLeft, y);
      this.lineContext.lineTo(plotLeft + plotWidth, y);
      this.lineContext.stroke();
    }

    // 绘制收入折线
    this.drawLine(plotLeft, plotTop, plotBottom, plotWidth,
      plotHeight, dayCount, this.monthDayIncome, '#34C759');
    // 绘制支出折线
    this.drawLine(plotLeft, plotTop, plotBottom, plotWidth,
      plotHeight, dayCount, this.monthDayExpense, '#FF3B30');

    // 绘制 X 轴日期标签（每5天一个，与数据点精确对齐）
    const stepX = plotWidth / (dayCount - 1);
    this.lineContext.fillStyle = '#999999';
    this.lineContext.font = '9px sans-serif';
    this.lineContext.textAlign = 'center';
    for (let i = 0; i < dayCount; i++) {
      if (i % 5 === 0 || i === dayCount - 1) {
        const x = plotLeft + i * stepX;
        const y = plotTop + plotHeight + 18;
        this.lineContext.fillText(this.monthDayLabels[i], x, y);
      }
    }
  }

  private drawLine(plotLeft: number, plotTop: number,
    plotBottom: number, plotWidth: number, plotHeight: number,
    dayCount: number, data: number[], color: string) {

    const maxVal = this.maxMonthDayValue;
    const stepX = plotWidth / (dayCount - 1);

    // 绘制折线
    this.lineContext.beginPath();
    this.lineContext.strokeStyle = color;
    this.lineContext.lineWidth = 2;
    this.lineContext.lineJoin = 'round';

    let firstPoint = true;
    for (let i = 0; i < dayCount; i++) {
      const x = plotLeft + i * stepX;
      const y = plotTop + plotHeight - (data[i] / maxVal) * plotHeight;
      if (firstPoint) {
        this.lineContext.moveTo(x, y);
        firstPoint = false;
      } else {
        this.lineContext.lineTo(x, y);
      }
    }
    this.lineContext.stroke();

    // 绘制数据点
    for (let i = 0; i < dayCount; i++) {
      const x = plotLeft + i * stepX;
      const y = plotTop + plotHeight - (data[i] / maxVal) * plotHeight;
      this.lineContext.beginPath();
      this.lineContext.fillStyle = color;
      this.lineContext.arc(x, y, 2.5, 0, 2 * Math.PI);
      this.lineContext.fill();
    }
  }

  build() {
    Column() {
      // 顶部标题栏
      Row() {
        Image($r('app.media.ic_arrow_left'))
          .width(24)
          .height(24)
          .margin({ left: 10, right: 4 })
          .onClick(() => {
            router.back();
          })

        Text('账单统计')
          .fontWeight(FontWeight.Bold)
          .fontSize(22)
          .fontColor('#333333')
      }
      .backgroundColor(Color.White)
      .height(60)
      .width('100%')

      // 可滚动内容区域
      Scroll() {
        Column() {
          // 日期显示（正中间）
          Text(this.currentYearMonth)
            .fontSize(16)
            .fontColor('#666666')
            .margin({ top: 16, bottom: 12 })

          // 收支汇总卡片
          Column() {
            // 标签行
            Row() {
              Text('本月收入')
                .fontSize(14)
                .fontColor('#666666')
                .layoutWeight(1)
                .textAlign(TextAlign.Center)
              Text('本月支出')
                .fontSize(14)
                .fontColor('#666666')
                .layoutWeight(1)
                .textAlign(TextAlign.Center)
              Text('本月结余')
                .fontSize(14)
                .fontColor('#666666')
                .layoutWeight(1)
                .textAlign(TextAlign.Center)
            }
            .width('100%')
            .padding({ left: 16, right: 16 })

            // 数据行
            Row() {
              Text(`¥${this.monthIncome.toFixed(2)}`)
                .fontSize(20)
                .fontWeight(FontWeight.Bold)
                .fontColor('#34C759')
                .layoutWeight(1)
                .textAlign(TextAlign.Center)
              Text(`¥${this.monthExpense.toFixed(2)}`)
                .fontSize(20)
                .fontWeight(FontWeight.Bold)
                .fontColor('#FF3B30')
                .layoutWeight(1)
                .textAlign(TextAlign.Center)
              Text(`¥${this.monthBalance.toFixed(2)}`)
                .fontSize(20)
                .fontWeight(FontWeight.Bold)
                .fontColor('#333333')
                .layoutWeight(1)
                .textAlign(TextAlign.Center)
            }
            .width('100%')
            .padding({ left: 16, right: 16, top: 8 })
          }
          .backgroundColor(Color.White)
          .borderRadius(16)
          .width('100%')
          .padding({ top: 20, bottom: 20 })
          .margin({ left: 16, right: 16 })
          .shadow({ radius: 12, color: 'rgba(0,0,0,0.06)', offsetY: 2 })

          // 本周收支卡片
          Column() {
            Text('本周收支')
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .margin({ top: 12, bottom: 8 })

            // 图例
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
            .margin({ bottom: 8 })

            // 本周条形统计图
            this.WeekBarChart()
          }
          .backgroundColor(Color.White)
          .borderRadius(16)
          .width('100%')
          .padding({ bottom: 12 })
          .margin({ top: 12, left: 16, right: 16 })
          .shadow({ radius: 12, color: 'rgba(0,0,0,0.06)', offsetY: 2 })

          // 本月收支趋势卡片
          Column() {
            Text('本月收支趋势')
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .margin({ top: 12, bottom: 8 })

            // 图例
            Row() {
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
              }

              Row() {
                Circle()
                  .width(8)
                  .height(8)
                  .fill('#FF3B30')
                  .margin({ right: 4 })
                Text('支出')
                  .fontSize(12)
                  .fontColor('#666666')
              }
            }
            .margin({ bottom: 8 })

            // 折线图
            this.MonthLineChart()
          }
          .backgroundColor(Color.White)
          .borderRadius(16)
          .width('100%')
          .padding({ bottom: 12 })
          .margin({ top: 12, left: 16, right: 16, bottom: 20 })
          .shadow({ radius: 12, color: 'rgba(0,0,0,0.06)', offsetY: 2 })
        }
        .width('100%')
      }
      .scrollBar(BarState.Off)
      .width('100%')
      .layoutWeight(1)
      .backgroundColor('#F5F5F5')
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }
}
