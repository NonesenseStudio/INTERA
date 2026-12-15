import lazy { motion } from '@kit.MultimodalAwarenessKit'
import { BusinessError } from '@kit.BasicServicesKit'
import { HandMode } from '../models/Interaction'

export type SenseState = 'idle' | 'waiting' | 'live' | 'unsupported' | 'denied' | 'error'

function handMode(status: motion.HoldingHandStatus): HandMode {
  switch (status) {
    case motion.HoldingHandStatus.NOT_HELD: return HandMode.NONE
    case motion.HoldingHandStatus.LEFT_HAND_HELD: return HandMode.LEFT
    case motion.HoldingHandStatus.RIGHT_HAND_HELD: return HandMode.RIGHT
    case motion.HoldingHandStatus.BOTH_HANDS_HELD: return HandMode.BOTH
    default: return HandMode.UNKNOWN
  }
}

export class HandSenseService {
  private listener?: (status: motion.HoldingHandStatus) => void
  private update?: (hand: HandMode) => void

  start(update: (hand: HandMode) => void): SenseState {
    if (!this.stop()) return 'error'
    if (!canIUse('SystemCapability.MultimodalAwareness.Motion')) return 'unsupported'
    const listener = (status: motion.HoldingHandStatus): void => {
      if (this.listener === listener && this.update) this.update(handMode(status))
    }
    this.listener = listener
    this.update = update
    try {
      motion.on('holdingHandChanged', listener)
      return 'waiting'
    } catch (err) {
      this.listener = undefined
      this.update = undefined
      const code = (err as BusinessError).code
      return code === 801 ? 'unsupported' : code === 201 ? 'denied' : 'error'
    }
  }

  stop(): boolean {
    this.update = undefined
    if (!this.listener) return true
    try {
      motion.off('holdingHandChanged', this.listener)
      this.listener = undefined
      return true
    } catch (err) {
      console.error('HandSense unsubscribe failed', (err as BusinessError).code)
      return false
    }
  }
}
