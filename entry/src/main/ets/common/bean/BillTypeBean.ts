import { ColumnInfo, ColumnType } from './ColumnInfo';

// 账单类型数据模型
export interface BillTypeInfo {
  id?: number;
  name: string;      // 类型名称
  direction: number; // 0: 支出, 1: 收入
}

// 账单类型表的字段映射
export const BILL_TYPE_COLUMNS: ColumnInfo[] = [
  { name: 'id', columnName: 'id', type: ColumnType.LONG },
  { name: 'name', columnName: 'name', type: ColumnType.TEXT },
  { name: 'direction', columnName: 'direction', type: ColumnType.LONG }
];
