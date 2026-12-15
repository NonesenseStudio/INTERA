export enum HandMode {
  NONE = '未握持',
  LEFT = '左手握持',
  BOTH = '双手握持',
  RIGHT = '右手握持',
  UNKNOWN = '未知'
}

export interface Collectible {
  id: string
  title: string
  type: 'ORB' | 'CARD'
}

export const ORBS: Collectible[] = [
  { id: 'orb.ice', title: '冰蓝光球', type: 'ORB' },
  { id: 'orb.violet', title: '淡紫光球', type: 'ORB' }
]
export const CARD: Collectible = { id: 'card.fusion', title: '双星收藏卡', type: 'CARD' }

export interface DemoRecord {
  content: Collectible
  source: 'TRANSFER' | 'CONNECT'
  mode: 'MOCK' | 'REAL'
  createdAt: number
}
