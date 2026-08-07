import { AbilityConstant, ConfigurationConstant, UIAbility, Want } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { window } from '@kit.ArkUI';
import dbUtil from '../common/utils/DbUtil';
import { BillTypeModel } from '../model/BillTypeModel';
import { BillModel } from '../model/BillModel';
import { AssetModel } from '../model/AssetModel';

const DOMAIN = 0x0000;

export default class EntryAbility extends UIAbility {
  async onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): Promise<void> {
    try {
      this.context.getApplicationContext().setColorMode(ConfigurationConstant.ColorMode.COLOR_MODE_NOT_SET);
    } catch (err) {
      hilog.error(DOMAIN, 'testTag', 'Failed to set colorMode. Cause: %{public}s', JSON.stringify(err));
    }
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onCreate');

    //  初始化数据库
    try {
      await dbUtil.initDB(this.context);
      hilog.info(DOMAIN, 'testTag', '数据库初始化成功');

      // 创建账单表
      const createBillSql = `
        CREATE TABLE IF NOT EXISTS Bill (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          direction INTEGER NOT NULL,
          type TEXT NOT NULL,
          amount REAL NOT NULL,
          date TEXT NOT NULL,
          remark TEXT,
          createTime TEXT
        )
      `;
      await dbUtil.createTable(createBillSql);
      hilog.info(DOMAIN, 'testTag', 'Bill表创建成功');

      // 创建账单类型表
      const createBillTypeSql = `
        CREATE TABLE IF NOT EXISTS BillType (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL,
          direction INTEGER NOT NULL
        )
      `;
      await dbUtil.createTable(createBillTypeSql);
      hilog.info(DOMAIN, 'testTag', 'BillType表创建成功');

      // 创建资产表
      const createAssetSql = `
        CREATE TABLE IF NOT EXISTS Asset (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL,
          type INTEGER NOT NULL,
          amount REAL NOT NULL,
          remark TEXT,
          createTime TEXT
        )
      `;
      await dbUtil.createTable(createAssetSql);
      hilog.info(DOMAIN, 'testTag', 'Asset表创建成功');

      // 表已创建完毕，立即解锁所有等待中的查询。
      // 后续 ensureDefaults / seedIfEmpty 中也需要查询数据库，
      // 必须先 markReady 否则 queryForList 会死锁在 await initialized。
      dbUtil.markReady();
      hilog.info(DOMAIN, 'testTag', '数据库就绪');

      // 首次启动预置默认类型
      await BillTypeModel.ensureDefaults();
      hilog.info(DOMAIN, 'testTag', '默认类型初始化完成');

      // 首次启动填充测试账单数据（表为空时自动导入）
      await BillModel.seedIfEmpty();
      hilog.info(DOMAIN, 'testTag', '测试数据填充完成');

      // 首次启动填充测试资产数据
      await AssetModel.seedIfEmpty();
      hilog.info(DOMAIN, 'testTag', '资产测试数据填充完成');
    } catch (err) {
      hilog.error(DOMAIN, 'testTag', '数据库初始化失败: %{public}s', JSON.stringify(err));
    }
  }

  onDestroy(): void {
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onDestroy');
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onWindowStageCreate');

    windowStage.loadContent('pages/Index', (err) => {
      if (err.code) {
        hilog.error(DOMAIN, 'testTag', 'Failed to load the content. Cause: %{public}s', JSON.stringify(err));
        return;
      }
      hilog.info(DOMAIN, 'testTag', 'Succeeded in loading the content.');
    });
  }

  onWindowStageDestroy(): void {
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onWindowStageDestroy');
  }

  onForeground(): void {
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onForeground');
  }

  onBackground(): void {
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onBackground');
  }
}