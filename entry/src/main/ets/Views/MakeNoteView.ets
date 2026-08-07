import { router } from '@kit.ArkUI';
import promptAction from '@ohos.promptAction';
import dbUtil from '../common/utils/DbUtil';
import { BillInfo, BILL_COLUMNS } from '../common/bean/BillBean';
import { BillTypeModel } from '../model/BillTypeModel';

@Entry
@Component
struct MakeNoteView {
  @State selectedButton: number = 0;
  @State selectedBillType: string = '';
  @State amount: string = '';
  @State date: string = '';
  @State remark: string = '';
  @State billTypes: string[] = [];

  aboutToAppear() {
    const now = new Date();
    this.date = `${now.getFullYear()}-${String(now.getMonth() + 1).padStart(2, '0')}-${String(now.getDate()).padStart(2, '0')}`;
    // 默认选中"支出"，加载支出类型
    this.selectedButton = 1;
    this.loadBillTypes();
  }

  // 加载账单类型列表
  async loadBillTypes() {
    let direction = this.selectedButton === 1 ? 0 : 1;
    if (this.selectedButton === 0) {
      this.billTypes = [];
      return;
    }
    let types = await BillTypeModel.getTypes(direction);
    this.billTypes = types.map(t => t.name);
  }

  // 日期选择器
  showDatePicker() {
    DatePickerDialog.show({
      selected: new Date(),
      onAccept: (value: DatePickerResult) => {
        const year = value.year ?? new Date().getFullYear();
        const month = (value.month ?? 0) + 1;
        const day = value.day ?? 1;
        this.date = `${year}-${String(month).padStart(2, '0')}-${String(day).padStart(2, '0')}`;
      }
    });
  }

  // 保存账单到数据库
  async saveBill() {
    // 验证金额
    const amountValue = parseFloat(this.amount);
    if (!this.amount || isNaN(amountValue) || amountValue <= 0) {
      promptAction.showToast({ message: '请输入有效的金额' });
      return;
    }

    // 验证账单类型
    if (!this.selectedBillType) {
      promptAction.showToast({ message: '请选择账单类型'});
      return;
    }

    // 验证账单方向
    if (this.selectedButton === 0) {
      promptAction.showToast({ message: '请选择支出或收入' });
      return;
    }

    // 构建账单数据
    const billData: BillInfo = {
      direction: this.selectedButton === 1 ? 0 : 1,
      type: this.selectedBillType,
      amount: amountValue,
      date: this.date,
      remark: this.remark || '',
      createTime: new Date().toISOString()
    };

    // 保存到数据库
    await dbUtil.insert('Bill', billData, BILL_COLUMNS);
    promptAction.showToast({ message: '记账成功！' });
    router.back();
  }



  build() {
    Column() {
      Row() {
        Image($r('app.media.ic_arrow_left'))
          .width(20)
          .margin(20)
          .onClick(() => {
            router.back()
          })
        Text('记一笔').fontWeight(FontWeight.Bold)
      }
      .backgroundColor(Color.White)
      .width('100%')

      //  白色卡片
      Column(){
        Text('账单方向').padding({top:50,left:10,bottom:20}).width('100%')
        Row() {
          Button('支出')
            .width('45%')
            .height(40)
            .backgroundColor(this.selectedButton === 1 ? '#ffffcfcc' : '#F5F5F5')
            .fontColor(this.selectedButton === 1 ? '#fff51a0e' : '#999999')
            .onClick(() => {
              this.selectedButton = 1;
              this.selectedBillType = '';
              this.loadBillTypes();
            })

          Button('收入')
            .width('45%')
            .height(40)
            .backgroundColor(this.selectedButton === 2 ? '#ffffcbc8' : '#F5F5F5')
            .fontColor(this.selectedButton === 2 ? '#ffe21c11' : '#999999')
            .onClick(() => {
              this.selectedButton = 2;
              this.selectedBillType = '';
              this.loadBillTypes();
            })
        }
        .justifyContent(FlexAlign.SpaceBetween)
        .padding({left:20,right:10})
        .width("100%")

        Text('账单类型').width('100%').margin({top:10}).padding({left:10})
        Row(){
          ForEach(this.billTypes, (typeName: string) => {
            Button(typeName)
              .height(30)
              .padding({ left: 12, right: 12 })
              .margin({ right: 10 })
              .backgroundColor(this.selectedBillType === typeName ? '#FFE5E5' : '#F5F5F5')
              .fontColor(this.selectedBillType === typeName ? '#FF3B30' : '#999999')
              .onClick(() => {
                this.selectedBillType = typeName;
              })
          }, (typeName: string) => typeName)
        }
        .margin(20)
        .width("100%")

        Text('金额').width('100%').margin({top:10,bottom:10}).padding({left:10})
        TextInput({ placeholder: '请输入金额', text: this.amount })
          .width('90%')
          .height(44)
          .fontSize(16)
          .backgroundColor('#F5F5F5')
          .borderRadius(8)
          .padding({ left: 12, right: 12 })
          .onChange((value: string) => {
            this.amount = value;
          })

        Text('日期').width('100%').margin({top:10,bottom:10}).padding({left:10})
        Row() {
          Text(this.date)
            .fontSize(16)
            .fontColor('#333333')
            .layoutWeight(1)

          Text('›')
            .fontSize(18)
            .fontColor('#CCCCCC')
        }
        .width('90%')
        .height(44)
        .backgroundColor('#F5F5F5')
        .borderRadius(8)
        .padding({ left: 12, right: 12 })
        .onClick(() => {
          this.showDatePicker();
        })

        Text('备注').width('100%').margin({top:10,bottom:10}).padding({left:10})
        TextInput({ placeholder: '选填备注信息', text: this.remark })
          .width('90%')
          .height(44)
          .fontSize(16)
          .backgroundColor('#F5F5F5')
          .borderRadius(8)
          .padding({ left: 12, right: 12 })
          .onChange((value: string) => {
            this.remark = value;
          })
      }
      .width('90%')
      .layoutWeight(1)
      .backgroundColor(Color.White)
      .borderRadius(12)
      .margin({ top: 30 })
      .shadow({
        radius: 8,
        color: 'rgba(0, 0, 0, 0.8)',
        offsetY: 2
      })

      Row(){
        Button('取消', { type: ButtonType.Normal, stateEffect: true })
          .borderRadius(18)
          .width(150)
          .height(40)
          .onClick(() => {
            router.back()
          })


        Button('确认记账', { type: ButtonType.Normal, stateEffect: true })
          .borderRadius(18)
          .width(150)
          .height(40)
          .backgroundColor(Color.Red)
          .onClick(()=>{
            this.saveBill();
          })
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)
      .margin({top:30,bottom:60})
      .padding({ left: 20, right: 20 })

    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }
}
