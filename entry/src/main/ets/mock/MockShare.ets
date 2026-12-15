import { Collectible, DemoRecord } from '../models/Interaction'

export type Phase = 'READY' | 'PREPARING' | 'SHARING' | 'CANCELLED' | 'MOCK_COMPLETED'

export class MockShare {
  private timer: number = -1

  start(content: Collectible, update: (phase: Phase) => void, finish: (result: DemoRecord) => void): void {
    if (this.timer !== -1) {
      return
    }
    this.timer = setTimeout(() => {
      this.timer = setTimeout(() => {
        this.timer = -1
        update('MOCK_COMPLETED')
        finish({ content, source: content.type === 'CARD' ? 'CONNECT' : 'TRANSFER',
          mode: 'MOCK', createdAt: Date.now() })
      }, 950)
      update('SHARING')
    }, 450)
    update('PREPARING')
  }

  cancel(): void {
    clearTimeout(this.timer)
    this.timer = -1
  }
}
