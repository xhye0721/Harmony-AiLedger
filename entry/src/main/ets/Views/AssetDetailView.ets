import { router } from '@kit.ArkUI';
import { AssetInfo, ASSET_TYPE_SHORT } from '../common/bean/AssetBean';
import { AssetModel } from '../model/AssetModel';
import { hilog } from '@kit.PerformanceAnalysisKit';
import promptAction from '@ohos.promptAction';

const DOMAIN = 0x0000;

// 资产类型选项
interface TypeOption {
  label: string;
  value: number;
}

// 路由参数
interface EditParams {
  id: number;
  name: string;
  type: number;
  amount: number;
  remark: string;
}

@Entry
@Component
struct AssetDetailView {
  @State editId: number = -1;
  @State assetName: string = '';
  @State assetType: number = 0;
  @State assetAmount: string = '';
  @State assetRemark: string = '';
  @State isSaving: boolean = false;

  private typeOptions: TypeOption[] = [
    { label: '💰 现金储蓄', value: 0 },
    { label: '📈 投资理财', value: 1 },
    { label: '🏠 房产固定', value: 2 },
    { label: '📦 其他资产', value: 3 },
    { label: '💳 信用贷款', value: 4 },
  ];

  aboutToAppear() {
    const params = router.getParams() as EditParams;
    if (params) {
      this.editId = params.id || -1;
      this.assetName = params.name || '';
      this.assetType = params.type || 0;
      this.assetAmount = params.amount ? params.amount.toString() : '';
      this.assetRemark = params.remark || '';
    }
  }

  isEditing(): boolean {
    return this.editId > 0;
  }

  async saveAsset() {
    const name = this.assetName.trim();
    if (!name) {
      promptAction.showToast({ message: '请输入资产名称', duration: 2000 });
      return;
    }
    const amount = parseFloat(this.assetAmount);
    if (isNaN(amount) || amount <= 0) {
      promptAction.showToast({ message: '请输入有效金额', duration: 2000 });
      return;
    }

    this.isSaving = true;
    try {
      const data: AssetInfo = {
        name: name,
        type: this.assetType,
        amount: amount,
        remark: this.assetRemark.trim(),
        createTime: new Date().toISOString()
      };

      if (this.isEditing()) {
        await AssetModel.update(this.editId, data);
        promptAction.showToast({ message: '资产已更新', duration: 1500 });
      } else {
        await AssetModel.add(data);
        promptAction.showToast({ message: '资产已添加', duration: 1500 });
      }
      router.back();
    } catch (e) {
      hilog.error(DOMAIN, 'testTag', '保存资产失败: %{public}s', JSON.stringify(e));
      promptAction.showToast({ message: '保存失败', duration: 2000 });
    } finally {
      this.isSaving = false;
    }
  }

  async deleteAsset() {
    if (!this.isEditing()) return;
    try {
      await AssetModel.delete(this.editId);
      promptAction.showToast({ message: '资产已删除', duration: 1500 });
      router.back();
    } catch (e) {
      hilog.error(DOMAIN, 'testTag', '删除资产失败: %{public}s', JSON.stringify(e));
    }
  }

  build() {
    Column() {
      // 标题栏
      Row() {
        Button('返回')
          .fontSize(14)
          .height(32)
          .backgroundColor('#F0F0F0')
          .fontColor('#333333')
          .onClick(() => router.back())

        Blank()

        Text(this.isEditing() ? '编辑资产' : '添加资产')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)

        Blank()

        if (this.isEditing()) {
          Button('删除')
            .fontSize(13)
            .height(32)
            .backgroundColor('#FF3B30')
            .fontColor(Color.White)
            .onClick(() => this.deleteAsset())
        } else {
          Row().width(50)
        }
      }
      .width('100%')
      .padding({ left: 12, right: 12, top: 8, bottom: 8 })
      .backgroundColor(Color.White)

      // 表单
      Column() {
        // 名称
        Text('资产名称').fontSize(14).fontColor('#666666').margin({ top: 16, bottom: 8 })
          .alignSelf(ItemAlign.Start).padding({ left: 16 })
        TextInput({ text: this.assetName, placeholder: '例如：工商银行储蓄卡' })
          .fontSize(15)
          .height(44)
          .backgroundColor(Color.White)
          .borderRadius(8)
          .padding({ left: 12 })
          .width('100%')
          .onChange(v => this.assetName = v)

        // 类型选择
        Text('资产类型').fontSize(14).fontColor('#666666').margin({ top: 16, bottom: 8 })
          .alignSelf(ItemAlign.Start).padding({ left: 16 })

        Column() {
          ForEach(this.typeOptions, (opt: TypeOption) => {
            Row() {
              Text(opt.label)
                .fontSize(14)
                .fontColor('#333333')
              Blank()
              if (this.assetType === opt.value) {
                Text('✓')
                  .fontSize(16)
                  .fontColor('#007AFF')
                  .fontWeight(FontWeight.Bold)
              }
            }
            .width('100%')
            .padding({ left: 14, right: 14, top: 12, bottom: 12 })
            .backgroundColor(this.assetType === opt.value ? '#EBF5FF' : Color.White)
            .borderRadius(8)
            .margin({ bottom: 6 })
            .onClick(() => { this.assetType = opt.value; })
          })
        }
        .width('100%')

        // 金额
        Text('金额 (元)').fontSize(14).fontColor('#666666').margin({ top: 16, bottom: 8 })
          .alignSelf(ItemAlign.Start).padding({ left: 16 })
        TextInput({ text: this.assetAmount, placeholder: '0.00' })
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .type(InputType.Number)
          .height(44)
          .backgroundColor(Color.White)
          .borderRadius(8)
          .padding({ left: 12 })
          .width('100%')
          .onChange(v => this.assetAmount = v)

        // 备注
        Text('备注').fontSize(14).fontColor('#666666').margin({ top: 16, bottom: 8 })
          .alignSelf(ItemAlign.Start).padding({ left: 16 })
        TextInput({ text: this.assetRemark, placeholder: '选填' })
          .fontSize(14)
          .height(44)
          .backgroundColor(Color.White)
          .borderRadius(8)
          .padding({ left: 12 })
          .width('100%')
          .onChange(v => this.assetRemark = v)
      }
      .width('100%')
      .padding({ left: 16, right: 16 })
      .layoutWeight(1)

      // 保存按钮
      Button(this.isSaving ? '保存中...' : (this.isEditing() ? '更新资产' : '添加资产'))
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .width('88%')
        .height(46)
        .backgroundColor(this.isSaving ? '#999999' : '#007AFF')
        .borderRadius(23)
        .margin({ bottom: 30 })
        .enabled(!this.isSaving)
        .onClick(() => this.saveAsset())
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }
}
