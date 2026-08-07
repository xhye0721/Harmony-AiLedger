import { BillModel } from '../model/BillModel';
import { router } from '@kit.ArkUI';

interface TypeStat {
  type: string;
  count: number;
  ratio: number;
  color: string;
}

interface TypeAmountStat {
  type: string;
  amount: number;
  color: string;
}

@Entry
@Component
export struct BillTypeStatistics {
  @State selectedTab: number = 0; // 0=全部, 1=支出, 2=收入
  @State currentYearMonth: string = '';
  @State typeStats: TypeStat[] = [];
  @State typeAmountStats: TypeAmountStat[] = [];

  private colors: string[] = [
    '#FF3B30', '#34C759', '#007AFF', '#FF9500',
    '#AF52DE', '#5856D6', '#FF2D55', '#00C7BE',
    '#FF6B35', '#5AC8FA', '#FFD60A', '#32D74B'
  ];

  aboutToAppear() {
    const now = new Date();
    this.currentYearMonth = `${now.getFullYear()}年${now.getMonth() + 1}月`;
    this.loadData();
  }

  async loadData() {
    try {
      const now = new Date();
      const yearMonth = `${now.getFullYear()}-${String(now.getMonth() + 1).padStart(2, '0')}`;
      const bills = await BillModel.getBillsByMonth(yearMonth);

      // 根据筛选过滤
      let filtered = bills;
      if (this.selectedTab === 1) {
        filtered = bills.filter(b => b.direction === 0);
      } else if (this.selectedTab === 2) {
        filtered = bills.filter(b => b.direction === 1);
      }

      // 按类型分组计数
      const typeMap = new Map<string, number>();
      filtered.forEach(bill => {
        const key = bill.type;
        typeMap.set(key, (typeMap.get(key) || 0) + 1);
      });

      const total = filtered.length;
      const stats: TypeStat[] = [];
      let colorIndex = 0;

      typeMap.forEach((count, type) => {
        stats.push({
          type: type,
          count: count,
          ratio: total > 0 ? count / total : 0,
          color: this.colors[colorIndex % this.colors.length]
        });
        colorIndex++;
      });

      // 按数量降序排列
      stats.sort((a, b) => b.count - a.count);
      this.typeStats = stats;
      this.redrawPieChart();

      // 按类型分组计算金额
      const amountMap = new Map<string, number>();
      const amountColorMap = new Map<string, string>();
      filtered.forEach(bill => {
        amountMap.set(bill.type, (amountMap.get(bill.type) || 0) + bill.amount);
        // 复用饼图的颜色映射
        if (!amountColorMap.has(bill.type)) {
          amountColorMap.set(bill.type, this.colors[(amountColorMap.size) % this.colors.length]);
        }
      });

      const amountStats: TypeAmountStat[] = [];
      // 使用与 count stats 相同的颜色（保持一致性）
      stats.forEach(s => {
        const amt = amountMap.get(s.type) || 0;
        amountStats.push({ type: s.type, amount: amt, color: s.color });
      });
      this.typeAmountStats = amountStats;
      if (this.typeBarChartWidth > 0) {
        this.redrawTypeBarChart();
      }
    } catch (err) {
      console.error('加载账单类型数据失败:', err);
    }
  }

  private pieSettings: RenderingContextSettings = new RenderingContextSettings(true);
  private pieContext: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.pieSettings);
  private barSettings: RenderingContextSettings = new RenderingContextSettings(true);
  private barContext: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.barSettings);
  @State barChartWidth: number = 0;

  @Builder
  PieChart() {
    Row() {
      // 扇形图
      Canvas(this.pieContext)
        .width(160)
        .height(160)
        .onReady(() => {
          this.redrawPieChart();
        })

      // 图例
      Column() {
        Scroll() {
          Column() {
            ForEach(this.typeStats, (stat: TypeStat) => {
              Row() {
                Circle()
                  .width(10)
                  .height(10)
                  .fill(stat.color)
                  .margin({ right: 6 })

                Text(stat.type)
                  .fontSize(13)
                  .fontColor('#333333')
                  .maxLines(1)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
                  .width(60)

                Blank()

                Text(`${stat.count}笔`)
                  .fontSize(12)
                  .fontColor('#999999')
                  .margin({ right: 4 })

                Text(`${(stat.ratio * 100).toFixed(1)}%`)
                  .fontSize(12)
                  .fontColor('#666666')
                  .width(42)
                  .textAlign(TextAlign.End)
              }
              .width('100%')
              .margin({ bottom: 8 })
            }, (stat: TypeStat) => `legend_${stat.type}`)
          }
          .width('100%')
        }
        .scrollBar(BarState.Off)
        .height(160)
        .width('100%')
      }
      .margin({ left: 24 })
      .layoutWeight(1)
    }
    .width('100%')
    .justifyContent(FlexAlign.Center)
    .padding({ top: 8, bottom: 12 })
  }

  private redrawPieChart() {
    const cx = 80;
    const cy = 80;
    const radius = 70;
    const total = this.typeStats.reduce((sum, s) => sum + s.count, 0);

    this.pieContext.clearRect(0, 0, 160, 160);

    if (total === 0) {
      // 无数据时绘制灰色圆
      this.pieContext.beginPath();
      this.pieContext.fillStyle = '#E8E8E8';
      this.pieContext.arc(cx, cy, radius, 0, 2 * Math.PI);
      this.pieContext.fill();
      return;
    }

    // 从顶部开始 (-PI/2)
    let startAngle = -Math.PI / 2;

    for (let i = 0; i < this.typeStats.length; i++) {
      const sweepAngle = this.typeStats[i].ratio * 2 * Math.PI;
      const endAngle = startAngle + sweepAngle;

      this.pieContext.beginPath();
      this.pieContext.moveTo(cx, cy);
      this.pieContext.arc(cx, cy, radius, startAngle, endAngle);
      this.pieContext.closePath();
      this.pieContext.fillStyle = this.typeStats[i].color;
      this.pieContext.fill();

      startAngle = endAngle;
    }
  }

  private typeBarSettings: RenderingContextSettings = new RenderingContextSettings(true);
  private typeBarContext: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.typeBarSettings);
  @State typeBarChartWidth: number = 0;

  @Builder
  TypeBarChart() {
    Row() {
      // Y轴标签
      Column() {
        ForEach(this.yAmountLabels, (label: string) => {
          Text(label)
            .fontSize(10)
            .fontColor('#999999')
            .height(32)
            .textAlign(TextAlign.End)
            .width(46)
            .padding({ right: 6 })
        })
      }
      .height(190)
      .justifyContent(FlexAlign.SpaceBetween)

      // 条形图区域
      Stack() {
        // Canvas 绘制网格线和柱状条
        Canvas(this.typeBarContext)
          .width('100%')
          .height(160)
          .onAreaChange((oldValue: Area, newValue: Area) => {
            const w = newValue.width as number;
            if (w > 0 && w !== this.typeBarChartWidth) {
              this.typeBarChartWidth = w;
              this.redrawTypeBarChart();
            }
          })
          .onReady(() => {
            if (this.typeBarChartWidth > 0) {
              this.redrawTypeBarChart();
            }
          })

        // X轴类型标签
        Row() {
          ForEach(this.typeAmountStats, (stat: TypeAmountStat) => {
            Text(stat.type)
              .fontSize(9)
              .fontColor('#666666')
              .layoutWeight(1)
              .textAlign(TextAlign.Center)
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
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

  private yAmountLabels: string[] = ['10000', '8000', '6000', '4000', '2000', '0'];

  private redrawTypeBarChart() {
    const canvasWidth = this.typeBarChartWidth;
    if (canvasWidth <= 0) return;

    const canvasHeight = 160;
    const plotLeft = 4;
    const plotRight = 8;
    const plotTop = 12;
    const plotBottom = 12;
    const plotWidth = canvasWidth - plotLeft - plotRight;
    const plotHeight = canvasHeight - plotTop - plotBottom;

    const count = this.typeAmountStats.length;
    if (count === 0) return;

    const maxVal = 10000;

    // 清除画布
    this.typeBarContext.clearRect(0, 0, canvasWidth, canvasHeight);

    // 绘制网格线
    this.typeBarContext.strokeStyle = '#E8E8E8';
    this.typeBarContext.lineWidth = 1;
    const gridLines = 6;
    for (let g = 0; g < gridLines; g++) {
      const y = plotTop + (plotHeight / (gridLines - 1)) * g;
      this.typeBarContext.beginPath();
      this.typeBarContext.moveTo(plotLeft, y);
      this.typeBarContext.lineTo(plotLeft + plotWidth, y);
      this.typeBarContext.stroke();
    }

    // 绘制柱状条
    const stepX = plotWidth / count;
    const barWidth = Math.min(stepX * 0.5, 24);
    const maxBarHeight = plotHeight;

    for (let i = 0; i < count; i++) {
      const barHeight = (this.typeAmountStats[i].amount / maxVal) * maxBarHeight;
      const barX = plotLeft + stepX * i + (stepX - barWidth) / 2;
      const barY = plotTop + plotHeight - barHeight;

      this.typeBarContext.fillStyle = this.typeAmountStats[i].color;
      this.drawRoundedTopBarForType(barX, barY, barWidth, barHeight, 3);
    }
  }

  private drawRoundedTopBarForType(x: number, y: number, w: number, h: number, r: number) {
    if (h <= 0) return;
    const ctx = this.typeBarContext;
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

  private getTypeAmount(typeName: string): number {
    const found = this.typeAmountStats.find(s => s.type === typeName);
    return found ? found.amount : 0;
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

        Text('账单类型统计')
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
          // 日期显示
          Text(this.currentYearMonth)
            .fontSize(16)
            .fontColor('#666666')
            .margin({ top: 16, bottom: 12 })

          // 筛选按钮
          Row() {
            Button('全部')
              .fontSize(14)
              .fontWeight(FontWeight.Medium)
              .backgroundColor(this.selectedTab === 0 ? '#FF3B30' : '#E8E8E8')
              .fontColor(this.selectedTab === 0 ? Color.White : '#666666')
              .height(32)
              .borderRadius(16)
              .onClick(() => {
                this.selectedTab = 0;
                this.loadData();
              })

            Button('支出')
              .fontSize(14)
              .fontWeight(FontWeight.Medium)
              .backgroundColor(this.selectedTab === 1 ? '#FF3B30' : '#E8E8E8')
              .fontColor(this.selectedTab === 1 ? Color.White : '#666666')
              .height(32)
              .borderRadius(16)
              .margin({ left: 12, right: 12 })
              .onClick(() => {
                this.selectedTab = 1;
                this.loadData();
              })

            Button('收入')
              .fontSize(14)
              .fontWeight(FontWeight.Medium)
              .backgroundColor(this.selectedTab === 2 ? '#FF3B30' : '#E8E8E8')
              .fontColor(this.selectedTab === 2 ? Color.White : '#666666')
              .height(32)
              .borderRadius(16)
              .onClick(() => {
                this.selectedTab = 2;
                this.loadData();
              })
          }
          .justifyContent(FlexAlign.Center)
          .width('100%')
          .margin({ bottom: 12 })

          // 账单类型数量占比卡片
          Column() {
            Text('账单类型数量占比')
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .margin({ top: 12, bottom: 8 })
              .alignSelf(ItemAlign.Start)
              .padding({ left: 16 })

            if (this.typeStats.length > 0) {
              this.PieChart()
            } else {
              Column() {
                Text('暂无数据')
                  .fontSize(14)
                  .fontColor('#999999')
                  .margin({ top: 40, bottom: 40 })
              }
              .width('100%')
              .alignItems(HorizontalAlign.Center)
            }
          }
          .backgroundColor(Color.White)
          .borderRadius(16)
          .width('100%')
          .padding({ bottom: 12 })
          .margin({ left: 16, right: 16 })
          .shadow({ radius: 12, color: 'rgba(0,0,0,0.06)', offsetY: 2 })

          // 各类型账单金额卡片
          Column() {
            Text('各类型账单金额')
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .margin({ top: 12, bottom: 8 })
              .alignSelf(ItemAlign.Start)
              .padding({ left: 16 })

            if (this.typeAmountStats.length > 0) {
              this.TypeBarChart()
            } else {
              Column() {
                Text('暂无数据')
                  .fontSize(14)
                  .fontColor('#999999')
                  .margin({ top: 30, bottom: 30 })
              }
              .width('100%')
              .alignItems(HorizontalAlign.Center)
            }
          }
          .backgroundColor(Color.White)
          .borderRadius(16)
          .width('100%')
          .padding({ bottom: 12 })
          .margin({ top: 12, left: 16, right: 16 })
          .shadow({ radius: 12, color: 'rgba(0,0,0,0.06)', offsetY: 2 })

          // 分类明细卡片
          Column() {
            Text('分类明细')
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .margin({ top: 12, bottom: 8 })
              .alignSelf(ItemAlign.Start)
              .padding({ left: 16 })

            Column() {
              ForEach(this.typeStats, (stat: TypeStat) => {
                Row() {
                  Circle()
                    .width(8)
                    .height(8)
                    .fill(stat.color)
                    .margin({ right: 8 })

                  Text(stat.type)
                    .fontSize(14)
                    .fontColor('#333333')
                    .layoutWeight(1)

                  Text(`${stat.count}笔`)
                    .fontSize(13)
                    .fontColor('#999999')
                    .margin({ right: 8 })

                  Text(`¥${this.getTypeAmount(stat.type).toFixed(2)}`)
                    .fontSize(14)
                    .fontWeight(FontWeight.Medium)
                    .fontColor('#333333')
                }
                .width('100%')
                .padding({ top: 12, bottom: 12, left: 16, right: 16 })
                .border({
                  width: { top: stat === this.typeStats[0] ? 0 : 1 },
                  color: '#F0F0F0'
                })
              }, (stat: TypeStat) => `detail_${stat.type}`)
            }
            .width('100%')
          }
          .backgroundColor(Color.White)
          .borderRadius(16)
          .width('100%')
          .padding({ bottom: 8 })
          .margin({ top: 12, left: 16, right: 16, bottom: 20 })
          .shadow({ radius: 12, color: 'rgba(0,0,0,0.06)', offsetY: 2 })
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
