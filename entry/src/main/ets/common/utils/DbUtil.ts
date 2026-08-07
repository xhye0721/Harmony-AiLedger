import relationalStore from '@ohos.data.relationalStore'
import common from '@ohos.app.ability.common'
import { ColumnInfo, ColumnType } from '../bean/ColumnInfo'

const DB_FILENAME: string = 'fz_account.db'

class DbUtil {

  rdbStore: relationalStore.RdbStore
  private readyResolve: (() => void) | null = null
  // 数据库就绪 Promise：表创建完成后 resolve，查询前 await 此 Promise 可避免竞态崩溃
  initialized: Promise<void> = new Promise<void>((resolve) => {
    this.readyResolve = resolve
  })

  initDB(context: common.UIAbilityContext): Promise<void> {
    let config: relationalStore.StoreConfig = {
      name: DB_FILENAME,
      securityLevel: relationalStore.SecurityLevel.S1
    }
    return new Promise<void>((resolve, reject) => {
      relationalStore.getRdbStore(context, config)
        .then(rdbStore => {
          this.rdbStore = rdbStore
          resolve()
        })
        .catch(reason => {
          reject(reason)
        })
    })
  }

  // 在所有建表完成后调用，解锁所有等待中的查询
  markReady(): void {
    if (this.readyResolve) {
      this.readyResolve()
      this.readyResolve = null
    }
  }
  
  createTable(createSQL: string): Promise<void> {
    return new Promise((resolve, reject) => {
      this.rdbStore.executeSql(createSQL)
        .then(() => {
          resolve()
        })
        .catch(err => {
          reject(err)
        })
    })
  }
  
  insert(tableName: string, obj: any, columns: ColumnInfo[]): Promise<number> {
    return new Promise((resolve, reject) => {
      let value = this.buildValueBucket(columns, obj)
      this.rdbStore.insert(tableName, value, (err, id) => {
        if (err) {
          reject(err)
        } else {
          resolve(id)
        }
      })
    })
  }
  
  delete(predicates: relationalStore.RdbPredicates): Promise<number> {
    return new Promise((resolve, reject) => {
      this.rdbStore.delete(predicates, (err, rows) => {
        if (err) {
          reject(err)
        } else {
          resolve(rows)
        }
      })
    })
  }

  update(predicates: relationalStore.RdbPredicates, values: relationalStore.ValuesBucket): Promise<number> {
    return new Promise((resolve, reject) => {
      this.rdbStore.update(values, predicates, (err, rows) => {
        if (err) {
          reject(err)
        } else {
          resolve(rows)
        }
      })
    })
  }

  // 内部直查：跳过 initialized 等待，专供 EntryAbility 建表后 / seed 阶段使用
  queryDirect<T>(predicates: relationalStore.RdbPredicates, columns: ColumnInfo[]): Promise<T[]> {
    if (this.rdbStore != undefined) {
      let columnsArr: string[] = columns.map((info: ColumnInfo) => info.columnName)
      return new Promise((resolve, reject) => {
        this.rdbStore.query(predicates, columnsArr, (err, result) => {
          if (err) {
            reject(err)
          } else {
            resolve(this.parseResultSet(result, columns))
          }
        })
      })
    }
    return Promise.resolve([])
  }

  async queryForList<T>(predicates: relationalStore.RdbPredicates, columns: ColumnInfo[]): Promise<T[]> {
    // 等待 EntryAbility 完成建表，避免表不存在时查询导致崩溃
    await this.initialized
    return this.queryDirect(predicates, columns)
  }

  parseResultSet<T>(result: relationalStore.ResultSet, columns: ColumnInfo[]): T[] {
    let arr: T[] = []
    try {
      if (result.columnCount > 0 && result.rowCount > 0) {
        while (!result.isAtLastRow) {
          result.goToNextRow()
          let obj: Record<string, Object | null> = {}
          columns.forEach((info: ColumnInfo) => {
            try {
              let colIdx = result.getColumnIndex(info.columnName)
              if (colIdx < 0) {
                obj[info.name] = null
                return
              }
              switch (info.type) {
                case ColumnType.LONG:
                  obj[info.name] = result.getLong(colIdx)
                  break;
                case ColumnType.DOUBLE:
                  obj[info.name] = result.getDouble(colIdx)
                  break;
                case ColumnType.TEXT:
                  obj[info.name] = result.getString(colIdx)
                  break;
                case ColumnType.BLOB:
                  obj[info.name] = result.getBlob(colIdx)
                  break;
              }
            } catch (e) {
              obj[info.name] = null
            }
          })
          arr.push(obj as T)
        }
      }
    } catch (e) {
      // rowCount / isAtLastRow / goToNextRow 失败时返回已解析的部分
    }
    // 无论成功、空集、还是异常，统一在此关闭 result set
    try { result.close() } catch (e) {}
    return arr
  }

  buildValueBucket(columns: ColumnInfo[], obj: object): relationalStore.ValuesBucket {
    let value = {}
    columns.forEach((info: ColumnInfo) => {
      let val = obj[info.name]
      if (typeof val !== 'undefined') {
        value[info.columnName] = val
      }
    })
    return value
  }
}

let dbUtil: DbUtil = new DbUtil()
export default dbUtil as DbUtil
















