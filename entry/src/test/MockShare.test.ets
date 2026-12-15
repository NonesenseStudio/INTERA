import { describe, expect, it } from '@ohos/hypium'
import { MockShare, Phase } from '../main/ets/mock/MockShare'
import { CARD, DemoRecord, ORBS } from '../main/ets/models/Interaction'

export default function mockShareTest() {
  describe('MockShare', () => {
    it('cancelRestartAndIgnoreDuplicate', 0, async () => {
      const job = new MockShare()
      const stages: Phase[] = []
      const results: DemoRecord[] = []
      const progress = (phase: Phase): void => { stages.push(phase) }
      const finish = (row: DemoRecord): void => { results.push(row) }
      job.start(CARD, progress, finish)
      job.cancel()
      job.start(ORBS[1], progress, finish)
      job.start(CARD, progress, finish)
      await new Promise<void>((resolve) => { setTimeout(() => { resolve() }, 1750) })
      expect(stages.join(',')).assertEqual('PREPARING,PREPARING,SHARING,MOCK_COMPLETED')
      expect(results.length).assertEqual(1)
      expect(results[0].mode).assertEqual('MOCK')
      expect(results[0].content.id).assertEqual(ORBS[1].id)
      expect(results[0].source).assertEqual('TRANSFER')
    })

    it('fusionIsLocal', 0, async () => {
      const row = await new Promise<DemoRecord>((resolve) => {
        new MockShare().start(CARD, () => {}, (result: DemoRecord) => { resolve(result) })
      })
      expect(row.mode).assertEqual('MOCK')
      expect(row.source).assertEqual('CONNECT')
      expect(row.content.id).assertEqual(CARD.id)
    })
  })
}
