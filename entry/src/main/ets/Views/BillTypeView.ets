import { router } from '@kit.ArkUI';
import { BillModel } from '../model/BillModel';
import { BillTypeModel } from '../model/BillTypeModel';
import promptAction from '@ohos.promptAction';

@Entry
@Component
export struct BillTypeView {
  @State selectedTab: number = 0;    // 0=支出, 1=收入
  @State typeList: string[] = [];    // 当前方向的去重类型列表

  aboutToAppear() {
    this.loadTypes();
  }

  onPageShow() {
    this.loadTypes();
  }

  async loadTypes() {
    let types = await BillTypeModel.getTypes(this.selectedTab);
    this.typeList = types.map(t => t.name);
  }

  switchTab(tab: number) {
    this.selectedTab = tab;
    this.loadTypes();
  }

  async deleteType(typeName: string) {
    await BillTypeModel.deleteType(typeName, this.selectedTab);
    await BillModel.deleteBillsByType(typeName, this.selectedTab);
    promptAction.showToast({ message: `已删除"${typeName}"` });
    await this.loadTypes();
  }

  build() {
    Column() {
      // 顶部标题栏
      Row() {
        Image($r('app.media.ic_arrow_left'))
          .width(20)
          .height(20)
          .margin({ left: 16, right: 10 })
          .onClick(() => { router.back(); })

        Text('账单类型')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
      }
      .width('100%')
      .height(56)
      .backgroundColor(Color.White)

      // 筛选 + 新增栏
      Row() {
        Button('支出')
          .fontWeight(FontWeight.Bold)
          .height(32)
          .width(64)
          .fontSize(14)
          .backgroundColor(this.selectedTab === 0 ? '#FF3B30' : Color.Gray)
          .onClick(() => { this.switchTab(0); })

        Button('收入')
          .fontWeight(FontWeight.Bold)
          .height(32)
          .width(64)
          .fontSize(14)
          .backgroundColor(this.selectedTab === 1 ? '#FF3B30' : Color.Gray)
          .onClick(() => { this.switchTab(1); })

        Blank()

        Button('+ 新增')
          .fontWeight(FontWeight.Bold)
          .height(42)
          .width(82)
          .fontSize(14)
          .backgroundColor('#34C759')
          .onClick(() => {
            router.pushUrl({ url: 'Views/AddBillTypeView' });
          })
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 12, bottom: 12 })
      .backgroundColor(Color.White)

      // 类型数量统计
      Row() {
        Text(`共 ${this.typeList.length} 个${this.selectedTab === 0 ? '支出' : '收入'}类型`)
          .fontSize(14)
          .fontColor('#8E8E93')
      }
      .width('100%')
      .padding({ left: 16, top: 10,bottom:10 })
      .backgroundColor('#F5F5F5')

      // 类型卡片列表
      Scroll() {
        Column() {
          ForEach(this.typeList, (typeName: string) => {
            Row() {
              // 首字圆圈
              Text(typeName.charAt(0))
                .fontSize(16)
                .fontColor(Color.White)
                .fontWeight(FontWeight.Bold)
                .textAlign(TextAlign.Center)
                .width(38)
                .height(38)
                .borderRadius(19)
                .backgroundColor('#34C759')
              // 类型名称
              Text(typeName)
                .fontSize(16)
                .margin({ left: 12 })

              Blank()

              // 编辑按钮
              Button('编辑')
                .fontSize(13)
                .height(38)
                .width(62)
                .backgroundColor('#FFB3C1')
                .fontColor('#FF3B30')
                .borderRadius(6)
                .onClick(() => {
                  router.pushUrl({
                    url: 'Views/AddBillTypeView',
                    params: { oldType: typeName, oldDirection: this.selectedTab }
                  });
                })

              // 删除按钮
              Button('删除')
                .fontSize(13)
                .height(38)
                .width(62)
                .backgroundColor('#E5E5EA')
                .fontColor('#4A4A4A')
                .borderRadius(6)
                .margin({ left: 8 })
                .onClick(() => {
                  this.deleteType(typeName);
                })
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
          }, (typeName: string) => typeName)
        }
        .width('100%')
        .padding({ left: 16, right: 16,  bottom: 4 })
      }
      .width('100%')
      .scrollBar(BarState.Off)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }
}
