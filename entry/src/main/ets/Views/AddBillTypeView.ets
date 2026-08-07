import { router } from '@kit.ArkUI';
import { BillModel } from '../model/BillModel';
import { BillTypeModel } from '../model/BillTypeModel';
import promptAction from '@ohos.promptAction';

@Entry
@Component
export struct AddBillTypeView {
  @State selectedButton: number = 0;   // 0=未选择, 1=支出, 2=收入
  @State typeName: string = '';
  private isEditMode: boolean = false;
  private oldType: string = '';
  private oldDirection: number = 0;

  aboutToAppear() {
    let params = router.getParams() as Record<string, Object>;
    if (params && params['oldType']) {
      this.isEditMode = true;
      this.oldType = params['oldType'] as string;
      this.oldDirection = params['oldDirection'] as number;
      this.selectedButton = this.oldDirection === 0 ? 1 : 2;
      this.typeName = this.oldType;
    }
  }

  async save() {
    let name = this.typeName.trim();
    if (!name) {
      promptAction.showToast({ message: '请输入类型名称' });
      return;
    }
    if (this.selectedButton === 0) {
      promptAction.showToast({ message: '请选择账单方向' });
      return;
    }
    let newDirection = this.selectedButton === 1 ? 0 : 1;

    if (this.isEditMode) {
      // 同步更新 BillType 表和 Bill 表
      await BillTypeModel.updateType(this.oldType, this.oldDirection, name, newDirection);
      await BillModel.updateBillType(this.oldType, this.oldDirection, name, newDirection);
      promptAction.showToast({ message: '修改成功' });
    } else {
      // 插入到 BillType 表
      await BillTypeModel.addType(name, newDirection);
      promptAction.showToast({ message: '新增成功' });
    }
    router.back();
  }

  build() {
    Column() {
      // 顶部标题栏
      Row() {
        Image($r('app.media.ic_arrow_left'))
          .width(20)
          .margin(20)
          .onClick(() => {
            router.back()
          })
        Text(this.isEditMode ? '编辑账单类型' : '新增账单类型').fontWeight(FontWeight.Bold)
      }
      .backgroundColor(Color.White)
      .width('100%')

      // 白色卡片
      Column() {
        // 第一行：账单方向
        Text('账单方向')
          .width('100%')
          .padding({ top: 20, left: 10, bottom: 16 })

        // 第二行：支出 / 收入 按钮
        Row() {
          Button('支出')
            .width('45%')
            .height(40)
            .backgroundColor(this.selectedButton === 1 ? '#ffffcfcc' : '#F5F5F5')
            .fontColor(this.selectedButton === 1 ? '#fff51a0e' : '#999999')
            .onClick(() => {
              this.selectedButton = 1
            })

          Button('收入')
            .width('45%')
            .height(40)
            .backgroundColor(this.selectedButton === 2 ? '#ffffcfcc' : '#F5F5F5')
            .fontColor(this.selectedButton === 2 ? '#fff51a0e' : '#999999')
            .onClick(() => {
              this.selectedButton = 2
            })
        }
        .justifyContent(FlexAlign.SpaceBetween)
        .padding({ left: 20, right: 10 })
        .width('100%')

        // 第三行：类型名称
        Text('类型名称')
          .width('100%')
          .margin({ top: 20 })
          .padding({ left: 10, bottom: 10 })

        // 第四行：自定义类型输入框
        TextInput({ placeholder: '例如：餐饮，房租，工资', text: this.typeName })
          .width('90%')
          .height(44)
          .fontSize(16)
          .backgroundColor('#F5F5F5')
          .borderRadius(8)
          .padding({ left: 12, right: 12 })
          .onChange((value: string) => {
            this.typeName = value;
          })
      }
      .width('90%')
      .backgroundColor(Color.White)
      .borderRadius(12)
      .margin({ top: 30 })
      .padding({ bottom: 20 })
      .shadow({
        radius: 8,
        color: 'rgba(0, 0, 0, 0.8)',
        offsetY: 2
      })

      // 底部按钮
      Row() {
        Button('取消', { type: ButtonType.Normal, stateEffect: true })
          .borderRadius(18)
          .width(150)
          .height(40)
          .onClick(() => {
            router.back()
          })

        Button(this.isEditMode ? '保存修改' : '确认新增', { type: ButtonType.Normal, stateEffect: true })
          .borderRadius(18)
          .width(150)
          .height(40)
          .backgroundColor(Color.Red)
          .onClick(() => {
            this.save();
          })
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)
      .margin({ top: 30, bottom: 60 })
      .padding({ left: 20, right: 20 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }
}
