import dbUtil from '../common/utils/DbUtil';
import { AssetInfo, ASSET_COLUMNS } from '../common/bean/AssetBean';
import relationalStore from '@ohos.data.relationalStore';
import { hilog } from '@kit.PerformanceAnalysisKit';

const DOMAIN = 0x0000;

// 资产种子数据
const ASSET_SEED: AssetInfo[] = [
  { name: '工商银行储蓄卡', type: 0, amount: 86000, remark: '工资卡', createTime: '2026-07-01T10:00:00' },
  { name: '支付宝余额', type: 0, amount: 3200, remark: '日常零用', createTime: '2026-07-01T10:00:00' },
  { name: '微信零钱', type: 0, amount: 1500, remark: '', createTime: '2026-07-01T10:00:00' },
  { name: '招商银行定期', type: 1, amount: 50000, remark: '一年定期 利率3.5%', createTime: '2026-07-01T10:00:00' },
  { name: '基金账户', type: 1, amount: 35000, remark: '指数基金定投', createTime: '2026-07-01T10:00:00' },
  { name: '自住房产', type: 2, amount: 2500000, remark: '市值估值', createTime: '2026-07-01T10:00:00' },
  { name: '黄金首饰', type: 3, amount: 12000, remark: '约50g', createTime: '2026-07-01T10:00:00' },
  { name: '信用卡账单', type: 4, amount: 4500, remark: '8月账单', createTime: '2026-08-01T10:00:00' },
];

export class AssetModel {

  // 获取所有资产
  static async getAll(): Promise<AssetInfo[]> {
    let predicates = new relationalStore.RdbPredicates('Asset');
    return await dbUtil.queryForList<AssetInfo>(predicates, ASSET_COLUMNS);
  }

  // 按类型获取资产
  static async getByType(type: number): Promise<AssetInfo[]> {
    let predicates = new relationalStore.RdbPredicates('Asset');
    predicates.equalTo('type', type);
    return await dbUtil.queryForList<AssetInfo>(predicates, ASSET_COLUMNS);
  }

  // 获取总资产（type 0-3 的金额之和）
  static async getTotalAssets(): Promise<number> {
    const all = await this.getAll();
    return this.sumAssets(all);
  }

  static sumAssets(all: AssetInfo[]): number {
    let total = 0;
    all.forEach(a => {
      if (a.type >= 0 && a.type <= 3) {
        total += a.amount;
      }
    });
    return total;
  }

  // 获取总负债（type 4 的金额之和）
  static async getTotalLiabilities(): Promise<number> {
    const all = await this.getAll();
    return this.sumLiabilities(all);
  }

  static sumLiabilities(all: AssetInfo[]): number {
    let total = 0;
    all.forEach(a => {
      if (a.type === 4) {
        total += a.amount;
      }
    });
    return total;
  }

  // 获取净资产
  static async getNetAssets(): Promise<number> {
    const assets = await this.getTotalAssets();
    const liabilities = await this.getTotalLiabilities();
    return assets - liabilities;
  }

  // 获取各类型资产金额（用于统计图表）
  static async getTypeAmounts(): Promise<Record<number, number>> {
    const all = await this.getAll();
    let amounts: Record<number, number> = { 0: 0, 1: 0, 2: 0, 3: 0, 4: 0 };
    all.forEach(a => {
      if (amounts[a.type] !== undefined) {
        amounts[a.type] += a.amount;
      }
    });
    return amounts;
  }

  // 新增资产
  static async add(asset: AssetInfo): Promise<number> {
    return await dbUtil.insert('Asset', asset, ASSET_COLUMNS);
  }

  // 更新资产
  static async update(id: number, asset: AssetInfo): Promise<number> {
    let predicates = new relationalStore.RdbPredicates('Asset');
    predicates.equalTo('id', id);
    let values: relationalStore.ValuesBucket = {
      'name': asset.name,
      'type': asset.type,
      'amount': asset.amount,
      'remark': asset.remark,
      'createTime': asset.createTime || ''
    };
    return await dbUtil.update(predicates, values);
  }

  // 删除资产
  static async delete(id: number): Promise<number> {
    let predicates = new relationalStore.RdbPredicates('Asset');
    predicates.equalTo('id', id);
    return await dbUtil.delete(predicates);
  }

  // 首次启动自动填充资产种子数据
  static async seedIfEmpty(): Promise<void> {
    const existing = await dbUtil.queryDirect<AssetInfo>(
      new relationalStore.RdbPredicates('Asset'), ASSET_COLUMNS
    );
    hilog.info(DOMAIN, 'testTag', 'Asset seed: 当前记录数 = %{public}d', existing.length);
    if (existing.length > 0) {
      return;
    }
    for (const asset of ASSET_SEED) {
      await dbUtil.insert('Asset', asset, ASSET_COLUMNS);
    }
    hilog.info(DOMAIN, 'testTag', 'Asset seed: 已导入 %{public}d 条', ASSET_SEED.length);
  }
}
