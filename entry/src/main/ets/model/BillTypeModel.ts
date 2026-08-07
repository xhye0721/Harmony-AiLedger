import dbUtil from '../common/utils/DbUtil';
import { BillTypeInfo, BILL_TYPE_COLUMNS } from '../common/bean/BillTypeBean';
import { BillModel } from './BillModel';
import relationalStore from '@ohos.data.relationalStore';

export class BillTypeModel {

  // 获取指定方向的所有类型（合并 BillType 表 + Bill 表已有类型）
  static async getTypes(direction: number): Promise<BillTypeInfo[]> {
    let predicates = new relationalStore.RdbPredicates('BillType');
    predicates.equalTo('direction', direction);
    let customTypes = await dbUtil.queryForList<BillTypeInfo>(predicates, BILL_TYPE_COLUMNS);

    let billTypes = await BillModel.getDistinctTypes(direction);
    let existingNames = new Set(customTypes.map(t => t.name));
    for (let name of billTypes) {
      if (!existingNames.has(name)) {
        customTypes.push({ name, direction });
      }
    }
    return customTypes;
  }

  // 新增类型
  static async addType(name: string, direction: number): Promise<number> {
    let billType: BillTypeInfo = { name, direction };
    return await dbUtil.insert('BillType', billType, BILL_TYPE_COLUMNS);
  }

  // 更新类型：按旧名称+旧方向匹配，更新为新名称+新方向
  static async updateType(oldName: string, oldDirection: number,
    newName: string, newDirection: number): Promise<number> {
    let predicates = new relationalStore.RdbPredicates('BillType');
    predicates.equalTo('name', oldName);
    predicates.equalTo('direction', oldDirection);
    let values: relationalStore.ValuesBucket = {
      'name': newName,
      'direction': newDirection
    };
    return await dbUtil.update(predicates, values);
  }

  // 删除类型
  static async deleteType(name: string, direction: number): Promise<number> {
    let predicates = new relationalStore.RdbPredicates('BillType');
    predicates.equalTo('name', name);
    predicates.equalTo('direction', direction);
    return await dbUtil.delete(predicates);
  }

  // 首次启动时预置默认类型
  static async ensureDefaults(): Promise<void> {
    let expenseTypes = await this.getTypes(0);
    if (expenseTypes.length === 0) {
      for (let name of ['餐饮', '交通', '购物', '房租', '娱乐']) {
        await this.addType(name, 0);
      }
    }
    let incomeTypes = await this.getTypes(1);
    if (incomeTypes.length === 0) {
      for (let name of ['工资', '奖金', '其他']) {
        await this.addType(name, 1);
      }
    }
  }
}
