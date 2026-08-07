import { ColumnInfo, ColumnType } from './ColumnInfo';
//账单数据模型
export interface BillInfo {
  id?: number;
  direction: number;   // 0: 支出, 1: 收入
  type: string;        // 账单类型
  amount: number;      // 金额
  date: string;        // 日期
  remark: string;      // 备注
  createTime?: string; // 创建时间
}

// 账单表的字段映射
export const BILL_COLUMNS: ColumnInfo[] = [
  { name: 'id', columnName: 'id', type: ColumnType.LONG },
  { name: 'direction', columnName: 'direction', type: ColumnType.LONG },
  { name: 'type', columnName: 'type', type: ColumnType.TEXT },
  { name: 'amount', columnName: 'amount', type: ColumnType.DOUBLE },
  { name: 'date', columnName: 'date', type: ColumnType.TEXT },
  { name: 'remark', columnName: 'remark', type: ColumnType.TEXT },
  { name: 'createTime', columnName: 'createTime', type: ColumnType.TEXT }
];