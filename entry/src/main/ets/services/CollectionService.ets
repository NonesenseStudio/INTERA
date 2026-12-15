import { preferences } from '@kit.ArkData'
import { common } from '@kit.AbilityKit'
import { DemoRecord } from '../models/Interaction'

export class CollectionService {
  private static pending: Promise<void> = Promise.resolve()

  private static async open(context: common.Context | undefined): Promise<preferences.Preferences> {
    if (!context) {
      throw new Error('Missing context')
    }
    try {
      return await preferences.getPreferences(context, { name: 'harmony_collection' })
    } catch {
      throw new Error('Cannot open collection')
    }
  }

  private static async read(db: preferences.Preferences): Promise<DemoRecord[]> {
    let entries: preferences.ValueType
    try {
      entries = await db.get('history', [])
    } catch {
      throw new Error('Cannot read collection')
    }
    if (!Array.isArray(entries)) {
      throw new Error('Invalid history')
    }
    return (entries as string[]).map((value: string) => {
      const row = JSON.parse(value) as DemoRecord
      if (!row.content || typeof row.content.title !== 'string' || typeof row.createdAt !== 'number' ||
        (row.mode !== 'MOCK' && row.mode !== 'REAL') ||
        (row.source !== 'CONNECT' && row.source !== 'TRANSFER')) {
        throw new Error('Invalid record')
      }
      return row
    })
  }

  static async list(context: common.Context | undefined): Promise<DemoRecord[]> {
    await CollectionService.pending
    return CollectionService.read(await CollectionService.open(context))
  }

  static save(context: common.Context | undefined, result: DemoRecord): Promise<void> {
    // 用户返回首页后可能立即发起下一次操作，按完成顺序写入。
    const write = CollectionService.pending.then(async () => {
      const db = await CollectionService.open(context)
      const rows = await CollectionService.read(db)
      if (!rows.some((row: DemoRecord) => row.createdAt === result.createdAt &&
        row.content.id === result.content.id)) {
        rows.unshift(result)
      }
      await db.put('history', rows.map((row: DemoRecord) => JSON.stringify(row)))
      await db.flush()
    })
    CollectionService.pending = write.catch(() => {})
    return write
  }
}
