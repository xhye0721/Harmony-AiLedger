import dbUtil from '../common/utils/DbUtil';
import { BillInfo, BILL_COLUMNS } from '../common/bean/BillBean';
import relationalStore from '@ohos.data.relationalStore';
import { hilog } from '@kit.PerformanceAnalysisKit';

const DOMAIN = 0x0000;

// ============================================================
// 测试种子数据 — 首批 3 条为固定资产（格式固定），后续为日常流水
// ============================================================
const SEED_DATA: BillInfo[] = [
  // ---------- 固定资产（2026-07-01）----------
  { direction: 1, type: '工资', amount: 15000, date: '2026-07-01', remark: '7月工资', createTime: '2026-07-01T10:00:00' },
  { direction: 0, type: '购物', amount: 7999, date: '2026-07-02', remark: '笔记本电脑', createTime: '2026-07-02T14:30:00' },
  { direction: 1, type: '奖金', amount: 5000, date: '2026-07-15', remark: '项目奖金', createTime: '2026-07-15T09:00:00' },

  // ---------- 7月 日常支出 ----------
  { direction: 0, type: '餐饮', amount: 35, date: '2026-07-01', remark: '午餐外卖', createTime: '2026-07-01T12:00:00' },
  { direction: 0, type: '交通', amount: 8, date: '2026-07-01', remark: '地铁通勤', createTime: '2026-07-01T08:30:00' },
  { direction: 0, type: '餐饮', amount: 48, date: '2026-07-02', remark: '晚餐聚餐', createTime: '2026-07-02T19:00:00' },
  { direction: 0, type: '娱乐', amount: 120, date: '2026-07-03', remark: '电影票', createTime: '2026-07-03T20:00:00' },
  { direction: 0, type: '餐饮', amount: 25, date: '2026-07-03', remark: '早餐', createTime: '2026-07-03T08:00:00' },
  { direction: 0, type: '交通', amount: 6, date: '2026-07-03', remark: '共享单车', createTime: '2026-07-03T09:00:00' },
  { direction: 0, type: '购物', amount: 168, date: '2026-07-04', remark: '超市采购', createTime: '2026-07-04T16:00:00' },
  { direction: 0, type: '餐饮', amount: 42, date: '2026-07-04', remark: '午餐', createTime: '2026-07-04T12:00:00' },
  { direction: 0, type: '房租', amount: 3000, date: '2026-07-05', remark: '7月房租', createTime: '2026-07-05T10:00:00' },
  { direction: 0, type: '交通', amount: 8, date: '2026-07-05', remark: '地铁通勤', createTime: '2026-07-05T08:30:00' },
  { direction: 0, type: '餐饮', amount: 55, date: '2026-07-06', remark: '朋友聚餐', createTime: '2026-07-06T19:00:00' },
  { direction: 0, type: '娱乐', amount: 88, date: '2026-07-07', remark: '游戏充值', createTime: '2026-07-07T21:00:00' },
  { direction: 0, type: '餐饮', amount: 30, date: '2026-07-08', remark: '午饭', createTime: '2026-07-08T12:00:00' },
  { direction: 0, type: '购物', amount: 256, date: '2026-07-09', remark: '日用品', createTime: '2026-07-09T11:00:00' },
  { direction: 0, type: '交通', amount: 45, date: '2026-07-10', remark: '打车', createTime: '2026-07-10T09:00:00' },
  { direction: 1, type: '其他', amount: 300, date: '2026-07-10', remark: '二手闲置卖出', createTime: '2026-07-10T15:00:00' },
  { direction: 0, type: '餐饮', amount: 68, date: '2026-07-12', remark: '周末聚餐', createTime: '2026-07-12T18:00:00' },
  { direction: 0, type: '娱乐', amount: 35, date: '2026-07-14', remark: '奶茶', createTime: '2026-07-14T15:00:00' },
  { direction: 0, type: '交通', amount: 8, date: '2026-07-15', remark: '地铁', createTime: '2026-07-15T08:30:00' },
  { direction: 0, type: '餐饮', amount: 38, date: '2026-07-16', remark: '', createTime: '2026-07-16T12:00:00' },
  { direction: 0, type: '购物', amount: 129, date: '2026-07-17', remark: '衣服', createTime: '2026-07-17T14:00:00' },
  { direction: 0, type: '餐饮', amount: 52, date: '2026-07-18', remark: '', createTime: '2026-07-18T12:30:00' },
  { direction: 0, type: '娱乐', amount: 158, date: '2026-07-19', remark: 'KTV', createTime: '2026-07-19T22:00:00' },
  { direction: 0, type: '交通', amount: 12, date: '2026-07-20', remark: '公交+地铁', createTime: '2026-07-20T08:30:00' },
  { direction: 0, type: '餐饮', amount: 28, date: '2026-07-22', remark: '', createTime: '2026-07-22T12:00:00' },
  { direction: 1, type: '工资', amount: 15000, date: '2026-08-01', remark: '8月工资', createTime: '2026-08-01T10:00:00' },

  // ---------- 8月 日常流水 ----------
  { direction: 0, type: '餐饮', amount: 32, date: '2026-08-01', remark: '午饭', createTime: '2026-08-01T12:00:00' },
  { direction: 0, type: '交通', amount: 8, date: '2026-08-01', remark: '地铁', createTime: '2026-08-01T08:30:00' },
  { direction: 0, type: '购物', amount: 398, date: '2026-08-02', remark: '蓝牙耳机', createTime: '2026-08-02T16:00:00' },
  { direction: 0, type: '餐饮', amount: 45, date: '2026-08-02', remark: '晚餐', createTime: '2026-08-02T19:00:00' },
  { direction: 0, type: '房租', amount: 3000, date: '2026-08-03', remark: '8月房租', createTime: '2026-08-03T10:00:00' },
  { direction: 0, type: '交通', amount: 28, date: '2026-08-03', remark: '打车上班', createTime: '2026-08-03T09:00:00' },
  { direction: 0, type: '餐饮', amount: 56, date: '2026-08-04', remark: '同事聚餐', createTime: '2026-08-04T19:30:00' },
  { direction: 1, type: '其他', amount: 500, date: '2026-08-04', remark: '兼职收入', createTime: '2026-08-04T20:00:00' },
  { direction: 0, type: '餐饮', amount: 22, date: '2026-08-05', remark: '早餐+咖啡', createTime: '2026-08-05T08:30:00' },
  { direction: 0, type: '购物', amount: 89, date: '2026-08-05', remark: '书', createTime: '2026-08-05T15:00:00' },
  { direction: 0, type: '娱乐', amount: 60, date: '2026-08-05', remark: '游戏月卡', createTime: '2026-08-05T21:00:00' },
  { direction: 0, type: '交通', amount: 6, date: '2026-08-06', remark: '单车', createTime: '2026-08-06T08:30:00' },
  { direction: 0, type: '餐饮', amount: 40, date: '2026-08-06', remark: '', createTime: '2026-08-06T12:00:00' },
  { direction: 0, type: '购物', amount: 218, date: '2026-08-06', remark: '护肤品', createTime: '2026-08-06T18:00:00' },
  { direction: 0, type: '餐饮', amount: 33, date: '2026-08-07', remark: '今天午饭', createTime: '2026-08-07T12:00:00' },
  { direction: 0, type: '交通', amount: 8, date: '2026-08-07', remark: '地铁', createTime: '2026-08-07T08:30:00' },
];

export class BillModel {

  // 获取本月所有账单
  static async getMonthBills(): Promise<BillInfo[]> {
    const now = new Date();
    const yearMonth = `${now.getFullYear()}-${String(now.getMonth() + 1).padStart(2, '0')}`;
    const startDate = `${yearMonth}-01`;
    const lastDay = new Date(now.getFullYear(), now.getMonth() + 1, 0).getDate();
    const endDate = `${yearMonth}-${String(lastDay).padStart(2, '0')}`;

    let predicates = new relationalStore.RdbPredicates('Bill');
    predicates.between('date', startDate, endDate);
    return await dbUtil.queryForList<BillInfo>(predicates, BILL_COLUMNS);
  }

  // 获取本月收入总额
  static async getMonthIncome(): Promise<number> {
    const bills = await this.getMonthBills();
    return this.sumIncome(bills);
  }

  static sumIncome(bills: BillInfo[]): number {
    let total = 0;
    bills.forEach(bill => {
      if (bill.direction === 1) {
        total += bill.amount;
      }
    });
    return total;
  }

  // 获取本月支出总额
  static async getMonthExpense(): Promise<number> {
    const bills = await this.getMonthBills();
    return this.sumExpense(bills);
  }

  static sumExpense(bills: BillInfo[]): number {
    let total = 0;
    bills.forEach(bill => {
      if (bill.direction === 0) {
        total += bill.amount;
      }
    });
    return total;
  }

  // 获取本月结余
  static async getMonthBalance(): Promise<number> {
    const income = await this.getMonthIncome();
    const expense = await this.getMonthExpense();
    return income - expense;
  }

  // 获取最新一笔大额支出（单笔 > 1000）
  static async getLatestLargeExpense(): Promise<BillInfo | null> {
    const allBills = await this.getMonthBills();
    return this.findLatestLargeExpense(allBills);
  }

  static findLatestLargeExpense(allBills: BillInfo[]): BillInfo | null {
    // 过滤出金额 > 1000 的支出
    const largeExpenses = allBills.filter(bill => bill.direction === 0 && bill.amount > 1000);
    if (largeExpenses.length === 0) return null;

    // 按录入时间降序，取最新的一条
    largeExpenses.sort((a, b) => (b.createTime || '').localeCompare(a.createTime || ''));
    return largeExpenses[0];
  }

  // 获取指定月份的账单
  static async getBillsByMonth(yearMonth: string): Promise<BillInfo[]> {
    const startDate = `${yearMonth}-01`;
    const parts = yearMonth.split('-');
    const year = Number(parts[0]);
    const month = Number(parts[1]);
    const lastDay = new Date(year, month, 0).getDate();
    const endDate = `${yearMonth}-${String(lastDay).padStart(2, '0')}`;

    let predicates = new relationalStore.RdbPredicates('Bill');
    predicates.between('date', startDate, endDate);
    return await dbUtil.queryForList<BillInfo>(predicates, BILL_COLUMNS);
  }

  // 获取财务状况状态
  static async getFinancialStatus(): Promise<'healthy' | 'warning'> {
    const income = await this.getMonthIncome();
    const expense = await this.getMonthExpense();
    return this.calculateFinancialStatus(income, expense);
  }

  static calculateFinancialStatus(income: number, expense: number): 'healthy' | 'warning' {
    if (income === 0 && expense === 0) return 'healthy';
    if (income === 0) return 'warning';

    const ratio = expense / income;
    return ratio >= 0.9 ? 'warning' : 'healthy';
  }

  // 获取指定方向的所有去重账单类型
  static async getDistinctTypes(direction: number): Promise<string[]> {
    let predicates = new relationalStore.RdbPredicates('Bill');
    predicates.equalTo('direction', direction);
    const bills = await dbUtil.queryForList<BillInfo>(predicates, BILL_COLUMNS);
    const typeSet = new Set(bills.map(b => b.type));
    return Array.from(typeSet);
  }

  // 删除指定方向和类型的所有账单
  static async deleteBillsByType(type: string, direction: number): Promise<number> {
    let predicates = new relationalStore.RdbPredicates('Bill');
    predicates.equalTo('type', type);
    predicates.equalTo('direction', direction);
    return await dbUtil.delete(predicates);
  }

  // 编辑账单类型：将匹配旧类型+旧方向的所有账单更新为新类型+新方向
  static async updateBillType(oldType: string, oldDirection: number,
    newType: string, newDirection: number): Promise<number> {
    let predicates = new relationalStore.RdbPredicates('Bill');
    predicates.equalTo('type', oldType);
    predicates.equalTo('direction', oldDirection);
    let values: relationalStore.ValuesBucket = {
      'type': newType,
      'direction': newDirection
    };
    return await dbUtil.update(predicates, values);
  }

  // 首次启动时自动填充测试数据（仅在 Bill 表为空时执行）
  static async seedIfEmpty(): Promise<void> {
    const existing = await dbUtil.queryDirect<BillInfo>(
      new relationalStore.RdbPredicates('Bill'), BILL_COLUMNS
    );
    hilog.info(DOMAIN, 'testTag', 'seedIfEmpty: 当前 Bill 表记录数 = %{public}d', existing.length);
    if (existing.length > 0) {
      hilog.info(DOMAIN, 'testTag', 'seedIfEmpty: 已有数据，跳过导入');
      return;
    }
    hilog.info(DOMAIN, 'testTag', 'seedIfEmpty: 开始导入 %{public}d 条测试数据', SEED_DATA.length);
    let inserted = 0;
    for (const bill of SEED_DATA) {
      try {
        await dbUtil.insert('Bill', bill, BILL_COLUMNS);
        inserted++;
      } catch (e) {
        hilog.error(DOMAIN, 'testTag', 'seedIfEmpty: 插入失败 %{public}s', JSON.stringify(e));
      }
    }
    hilog.info(DOMAIN, 'testTag', 'seedIfEmpty: 导入完成，成功 %{public}d / %{public}d 条', inserted, SEED_DATA.length);
  }
}