import { AssetInfo, ASSET_TYPE_SHORT } from '../common/bean/AssetBean';
import { AssetModel } from '../model/AssetModel';
import { router } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';

const DOMAIN = 0x0000;

@Component
export struct AssetsView {
  @State assets: AssetInfo[] = [];
  @State totalAssets: number = 0;
  @State totalLiabilities: number = 0;
  @State netAssets: number = 0;
  @State loading: boolean = true;

  async aboutToAppear() {
    try {
      await this.loadData();
    } catch (e) {
      hilog.error(DOMAIN, 'testTag', 'AssetsView loadData 失败: %{public}s', JSON.stringify(e));
    }
  }

  onPageShow() {
    this.loadData();
  }

  async loadData() {
    this.assets = await AssetModel.getAll();
    this.totalAssets = await AssetModel.getTotalAssets();
    this.totalLiabilities = await AssetModel.getTotalLiabilities();
    this.netAssets = await AssetModel.getNetAssets();
    this.loading = false;
    hilog.info(DOMAIN, 'testTag', 'AssetsView: 资产%d条 总资产=%{public}d', this.assets.length, this.totalAssets);
  }

  async deleteAsset(id: number) {
    await AssetModel.delete(id);
    this.loadData();
  }

  build() {
    Column() {
      // 标题栏
      Row() {
        Text('资产')
          .fontWeight(FontWeight.Bold)
          .fontSize(25)
          .margin({ top: 10, left: 10 })
      }
      .width('100%')
      .height(50)
      .backgroundColor(Color.White)

      // 汇总卡片
      Column() {
        Row() {
          Column() {
            Text('总资产')
              .fontSize(12)
              .fontColor('#999999')
            Text(`¥${this.totalAssets.toFixed(0)}`)
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor('#34C759')
              .margin({ top: 4 })
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Center)

          Column() {
            Text('总负债')
              .fontSize(12)
              .fontColor('#999999')
            Text(`¥${this.totalLiabilities.toFixed(0)}`)
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor('#FF3B30')
              .margin({ top: 4 })
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Center)

          Column() {
            Text('净资产')
              .fontSize(12)
              .fontColor('#999999')
            Text(`¥${this.netAssets.toFixed(0)}`)
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.netAssets >= 0 ? '#007AFF' : '#FF3B30')
              .margin({ top: 4 })
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Center)
        }
        .width('100%')
        .padding({ top: 16, bottom: 16 })
      }
      .width('100%')
      .backgroundColor(Color.White)
      .margin({ top: 2 })

      // 资产列表
      Scroll() {
        Column() {
          if (this.loading) {
            Text('加载中...')
              .fontSize(14)
              .fontColor('#999999')
              .margin({ top: 80 })
          } else if (this.assets.length === 0) {
            Column() {
              Text('暂无资产数据')
                .fontSize(16)
                .fontColor('#999999')
                .margin({ top: 60 })
              Text('点击右下角 + 添加资产')
                .fontSize(13)
                .fontColor('#CCCCCC')
                .margin({ top: 8 })
            }
          } else {
            ForEach(this.assets, (item: AssetInfo, index: number) => {
              Row() {
                // 首字图标
                Text(item.name.charAt(0))
                  .fontSize(18)
                  .fontColor(Color.White)
                  .fontWeight(FontWeight.Bold)
                  .textAlign(TextAlign.Center)
                  .width(42)
                  .height(42)
                  .borderRadius(21)
                  .backgroundColor(item.type === 4 ? '#FF3B30' : '#007AFF')

                // 名称 + 类型
                Column() {
                  Text(item.name)
                    .fontSize(15)
                    .fontWeight(FontWeight.Medium)
                  Text(ASSET_TYPE_SHORT[item.type] || '')
                    .fontSize(11)
                    .fontColor('#999999')
                    .margin({ top: 2 })
                }
                .alignItems(HorizontalAlign.Start)
                .margin({ left: 12 })

                Blank()

                // 金额
                Text(`${item.type === 4 ? '-' : ''}¥${item.amount.toFixed(0)}`)
                  .fontSize(16)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(item.type === 4 ? '#FF3B30' : '#333333')

                // 更多操作
                Image($r('app.media.ic_arrow_right'))
                  .width(16)
                  .height(16)
                  .fillColor('#CCCCCC')
                  .margin({ left: 8 })
              }
              .width('100%')
              .padding({ left: 16, right: 16, top: 14, bottom: 14 })
              .backgroundColor(Color.White)
              .borderRadius(0)
              .onClick(() => {
                router.pushUrl({
                  url: 'Views/AssetDetailView',
                  params: {
                    id: item.id,
                    name: item.name,
                    type: item.type,
                    amount: item.amount,
                    remark: item.remark || ''
                  }
                })
              })

              if (index < this.assets.length - 1) {
                Divider()
                  .strokeWidth(0.5)
                  .color('#F0F0F0')
                  .margin({ left: 70 })
              }
            }, (item: AssetInfo) => `${item.id}_${item.name}`)
          }

          // 底部留白
          Row().height(80)
        }
        .width('100%')
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)
      .backgroundColor(Color.White)

      // 底部添加按钮
      Row() {
        Blank()
        Button('+')
          .backgroundColor('#007AFF')
          .fontColor(Color.White)
          .fontSize(28)
          .fontWeight(FontWeight.Bold)
          .width(52)
          .height(52)
          .borderRadius(26)
          .shadow({ radius: 8, color: 'rgba(0,0,0,0.2)', offsetY: 3 })
          .onClick(() => {
            router.pushUrl({
              url: 'Views/AssetDetailView',
              params: { id: -1, name: '', type: 0, amount: 0, remark: '' }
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
