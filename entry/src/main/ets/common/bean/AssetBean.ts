import { ColumnInfo, ColumnType } from './ColumnInfo';

// 资产数据模型
// type: 0=现金储蓄 1=投资理财 2=房产固定 3=其他资产 (计入总资产)
//       4=信用贷款 (计入总负债)
export interface AssetInfo {
  id?: number;
  name: string;        // 资产名称
  type: number;        // 资产类型
  amount: number;      // 金额
  remark: string;      // 备注
  createTime?: string; // 创建时间
}

// 资产表字段映射
export const ASSET_COLUMNS: ColumnInfo[] = [
  { name: 'id', columnName: 'id', type: ColumnType.LONG },
  { name: 'name', columnName: 'name', type: ColumnType.TEXT },
  { name: 'type', columnName: 'type', type: ColumnType.LONG },
  { name: 'amount', columnName: 'amount', type: ColumnType.DOUBLE },
  { name: 'remark', columnName: 'remark', type: ColumnType.TEXT },
  { name: 'createTime', columnName: 'createTime', type: ColumnType.TEXT }
];

// 资产类型标签映射
export const ASSET_TYPE_LABELS: Record<number, string> = {
  0: '💰 现金储蓄',
  1: '📈 投资理财',
  2: '🏠 房产固定',
  3: '📦 其他资产',
  4: '💳 信用贷款',
};

// 资产类型简称
export const ASSET_TYPE_SHORT: Record<number, string> = {
  0: '现金储蓄',
  1: '投资理财',
  2: '房产固定',
  3: '其他资产',
  4: '信用贷款',
};
