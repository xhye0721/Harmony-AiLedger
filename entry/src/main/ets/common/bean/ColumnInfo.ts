export enum ColumnType {
  LONG = 'LONG',
  DOUBLE = 'DOUBLE',
  TEXT = 'TEXT',
  BLOB = 'BLOB'
}

export interface ColumnInfo {
  name: string;        // 对象属性名
  columnName: string;  // 数据库字段名
  type: ColumnType;    // 字段类型
}