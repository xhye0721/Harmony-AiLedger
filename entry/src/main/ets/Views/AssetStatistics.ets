import { AssetInfo, ASSET_TYPE_SHORT } from '../common/bean/AssetBean';
import { AssetModel } from '../model/AssetModel';
import { router } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';

const DOMAIN = 0x0000;

// 类型颜色
const TYPE_COLORS: Record<number, string> = {
  0: '#34C759',
  1: '#007AFF',
  2: '#FF9500',
  3: '#AF52DE',
  4: '#FF3B30'
};

// 类型图标
const TYPE_ICONS: Record<number, string> = {
  0: '💵', 1: '📈', 2: '🏠', 3: '📦', 4: '💳'
};

// 预计算的饼图段数据
interface PieSegment {
  type: number;
  color: string;
  dashArray: string;
  amountStr: string;
}

// 预计算的分布条数据
interface BarSegment {
  type: number;
  color: string;
  label: string;
  amountLabel: string;
  barWidth: string;
}

@Entry
@Component
export struct AssetStatistics {
  @State assets: AssetInfo[] = [];
  @State totalAssets: number = 0;
  @State totalLiabilities: number = 0;
  @State netAssets: number = 0;
  @State sortedTypes: number[] = [];
  @State pieSegments: PieSegment[] = [];
  @State barSegments: BarSegment[] = [];
  @State hasData: boolean = false;

  async aboutToAppear() {
    try {
      await this.loadData();
    } catch (e) {
      hilog.error(DOMAIN, 'testTag', 'AssetStatistics loadData 失败: %{public}s', JSON.stringify(e));
    }
  }

  async loadData() {
    this.assets = await AssetModel.getAll();
    this.totalAssets = await AssetModel.getTotalAssets();
    this.totalLiabilities = await AssetModel.getTotalLiabilities();
    this.netAssets = await AssetModel.getNetAssets();
    let typeAmounts = await AssetModel.getTypeAmounts();

    // 按金额降序排列类型
    this.sortedTypes = [0, 1, 2, 3, 4].filter((t: number) => typeAmounts[t] > 0)
      .sort((a: number, b: number) => typeAmounts[b] - typeAmounts[a]);

    let grandTotal = this.totalAssets + this.totalLiabilities;
    this.hasData = grandTotal > 0;

    // 预计算饼图段
    let segs: PieSegment[] = [];
    if (this.hasData) {
      for (let t of this.sortedTypes) {
        let pct = typeAmounts[t] / grandTotal;
        let dashLen = Math.round(240 * pct);
        let arr = `${dashLen} ${240 - dashLen}`;
        segs.push({
          type: t,
          color: TYPE_COLORS[t] || '#CCC',
          dashArray: arr,
          amountStr: `¥${(typeAmounts[t] / 10000).toFixed(1)}万 (${(pct * 100).toFixed(1)}%)`
        });
      }
    }
    this.pieSegments = segs;

    // 预计算分布条
    let bars: BarSegment[] = [];
    for (let t of this.sortedTypes) {
      let pct = typeAmounts[t] / grandTotal;
      let pctStr = (pct * 100).toFixed(1);
      bars.push({
        type: t,
        color: TYPE_COLORS[t] || '#CCC',
        label: `${TYPE_ICONS[t] || ''} ${ASSET_TYPE_SHORT[t] || ''}`,
        amountLabel: `¥${(typeAmounts[t] / 10000).toFixed(1)}万 (${pctStr}%)`,
        barWidth: `${Math.max(Number(pctStr), 2).toFixed(0)}%`
      });
    }
    this.barSegments = bars;

    hilog.info(DOMAIN, 'testTag', 'AssetStatistics: 资产%d条, 总资产=%{public}d',
      this.assets.length, this.totalAssets);
  }

  build() {
    Column() {
      // 标题
      Row() {
        Text('← 返回')
          .fontSize(14)
          .fontColor('#007AFF')
          .padding({ left: 16, top: 12, bottom: 8 })
          .onClick(() => router.back())
        Blank()
      }
      .width('100%')
      .backgroundColor(Color.White)

      Scroll() {
        Column() {
          // === 汇总数字 ===
          Column() {
            Row() {
              Column() {
                Text('总资产').fontSize(12).fontColor('#999999')
                Text(`¥${(this.totalAssets / 10000).toFixed(1)}万`)
                  .fontSize(20).fontWeight(FontWeight.Bold).fontColor('#34C759').margin({ top: 4 })
              }.layoutWeight(1).alignItems(HorizontalAlign.Center)

              Column() {
                Text('总负债').fontSize(12).fontColor('#999999')
                Text(`¥${(this.totalLiabilities / 10000).toFixed(1)}万`)
                  .fontSize(20).fontWeight(FontWeight.Bold).fontColor('#FF3B30').margin({ top: 4 })
              }.layoutWeight(1).alignItems(HorizontalAlign.Center)

              Column() {
                Text('净资产').fontSize(12).fontColor('#999999')
                Text(`¥${(this.netAssets / 10000).toFixed(1)}万`)
                  .fontSize(20).fontWeight(FontWeight.Bold).fontColor('#007AFF').margin({ top: 4 })
              }.layoutWeight(1).alignItems(HorizontalAlign.Center)
            }
            .width('100%')
            .padding({ top: 12, bottom: 16 })
          }
          .width('100%')
          .backgroundColor(Color.White)
          .margin({ top: 2 })

          // === 资产结构（类型占比卡片）===
          Column() {
            Text('资产结构')
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .margin({ top: 12 })
              .alignSelf(ItemAlign.Start)
              .padding({ left: 16 })

            // 汇总堆积条（各类型颜色拼接）
            Row() {
              ForEach(this.pieSegments, (seg: PieSegment) => {
                Row()
                  .layoutWeight(1)
                  .height(24)
                  .backgroundColor(seg.color)
              }, (seg: PieSegment) => `pile_${seg.type}`)
            }
            .width('100%')
            .height(24)
            .borderRadius(12)
            .backgroundColor('#F0F0F0')
            .margin({ left: 16, right: 16, top: 12, bottom: 16 })

            // 图例列表
            ForEach(this.pieSegments, (seg: PieSegment) => {
              Row() {
                Row()
                  .width(14).height(14)
                  .backgroundColor(seg.color)
                  .borderRadius(4)
                  .margin({ right: 10 })

                Text(`${TYPE_ICONS[seg.type] || ''} ${ASSET_TYPE_SHORT[seg.type] || ''}`)
                  .fontSize(13).fontColor('#333333').layoutWeight(1)

                Text(seg.amountStr)
                  .fontSize(13).fontColor('#666666')
              }
              .width('100%')
              .padding({ left: 16, right: 16, top: 5, bottom: 5 })
            }, (seg: PieSegment) => `leg_${seg.type}`)

            Divider()
              .strokeWidth(0.5)
              .color('#F0F0F0')
              .margin({ left: 16, right: 16 })

            Row() {
              Text('总资产').fontSize(13).fontColor('#999999')
              Blank()
              Text(`¥${(this.totalAssets / 10000).toFixed(1)}万`).fontSize(13).fontWeight(FontWeight.Medium)
            }
            .width('100%')
            .padding({ left: 16, right: 16, top: 10 })

            Row() {
              Text('总负债').fontSize(13).fontColor('#999999')
              Blank()
              Text(`¥${(this.totalLiabilities / 10000).toFixed(1)}万`).fontSize(13).fontWeight(FontWeight.Medium).fontColor('#FF3B30')
            }
            .width('100%')
            .padding({ left: 16, right: 16, top: 4, bottom: 12 })
          }
          .width('100%')
          .backgroundColor(Color.White)
          .borderRadius(12)
          .margin({ top: 12 })

          // === 分布比例条 ===
          Column() {
            Text('资产分布')
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .margin({ top: 12, bottom: 4 })
              .alignSelf(ItemAlign.Start)
              .padding({ left: 16 })

            ForEach(this.barSegments, (bar: BarSegment) => {
              Column() {
                Row() {
                  Text(bar.label).fontSize(13).fontColor('#333333')
                  Blank()
                  Text(bar.amountLabel).fontSize(12).fontColor('#999999')
                }
                .width('100%')
                .padding({ top: 8, bottom: 4 })

                Row() {
                  Row()
                    .width(bar.barWidth)
                    .height(10)
                    .backgroundColor(bar.color)
                    .borderRadius(5)
                  Blank()
                }
                .width('100%')
                .height(10)
                .borderRadius(5)
                .backgroundColor('#F0F0F0')
              }
              .width('100%')
              .padding({ left: 16, right: 16, bottom: 8 })
            }, (bar: BarSegment) => `bar_${bar.type}`)

            Row().height(8)
          }
          .width('100%')
          .backgroundColor(Color.White)
          .borderRadius(12)
          .margin({ top: 12 })

          // === 资产明细 ===
          Column() {
            Text('资产明细')
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .margin({ top: 12, bottom: 4 })
              .alignSelf(ItemAlign.Start)
              .padding({ left: 16 })

            ForEach(this.assets, (item: AssetInfo, index: number) => {
              Row() {
                Text(item.name.charAt(0))
                  .fontSize(14)
                  .fontColor(Color.White)
                  .fontWeight(FontWeight.Bold)
                  .textAlign(TextAlign.Center)
                  .width(32)
                  .height(32)
                  .borderRadius(16)
                  .backgroundColor(TYPE_COLORS[item.type] || '#999999')

                Column() {
                  Text(item.name).fontSize(14).fontWeight(FontWeight.Medium)
                  if (item.remark) {
                    Text(item.remark).fontSize(11).fontColor('#999999').maxLines(1)
                  }
                }
                .alignItems(HorizontalAlign.Start)
                .margin({ left: 10 })
                .layoutWeight(1)

                Text(`${item.type === 4 ? '-' : ''}¥${item.amount.toFixed(0)}`)
                  .fontSize(15)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(item.type === 4 ? '#FF3B30' : '#333333')
              }
              .width('100%')
              .padding({ left: 16, right: 16, top: 10, bottom: 10 })

              if (index < this.assets.length - 1) {
                Divider().strokeWidth(0.5).color('#F0F0F0').margin({ left: 58 })
              }
            }, (item: AssetInfo) => `${item.id}_${item.name}`)

            Row().height(20)
          }
          .width('100%')
          .backgroundColor(Color.White)
          .borderRadius(12)
          .margin({ top: 12, bottom: 24 })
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
