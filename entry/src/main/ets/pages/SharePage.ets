import { LightStage } from '../components/LightStage'
import { FloatingOrb } from '../components/FloatingOrb'
import { Theme } from '../components/Theme'
import { CARD, Collectible, DemoRecord, ORBS } from '../models/Interaction'
import { MockShare, Phase } from '../mock/MockShare'
import { CollectionService } from '../services/CollectionService'

@Component
export struct SharePage {
  connect: boolean = false
  @Prop @Watch('visibilityChanged') active: boolean = true
  @State private choice: number = 0
  @State private phase: Phase = 'READY'
  @State private saving: boolean = false
  @State private failed: boolean = false
  private job: MockShare = new MockShare()
  private result?: DemoRecord
  private disposed: boolean = false

  private visibilityChanged(): void {
    if (!this.active) {
      this.cancel()
    }
  }

  aboutToDisappear(): void {
    this.disposed = true
    this.job.cancel()
  }

  private running(): boolean {
    return this.phase === 'PREPARING' || this.phase === 'SHARING'
  }

  private cancel(): void {
    if (this.running()) {
      this.job.cancel()
      this.phase = 'CANCELLED'
    }
  }

  private async save(row: DemoRecord): Promise<void> {
    this.saving = true
    this.failed = false
    try {
      await CollectionService.save(this.getUIContext().getHostContext(), row)
    } catch {
      if (!this.disposed) {
        this.failed = true
      }
    } finally {
      if (!this.disposed) {
        this.saving = false
      }
    }
  }

  private run(): void {
    if (this.running() || this.saving || !this.active) {
      return
    }
    if (this.failed && this.result) {
      this.save(this.result)
      return
    }
    this.job.start(this.connect ? CARD : ORBS[this.choice], (stage: Phase) => {
      this.phase = stage
    }, (row: DemoRecord) => {
      this.result = row
      this.save(row)
    })
  }

  private message(): string {
    switch (this.phase) {
      case 'PREPARING': return '正在准备收藏品…'
      case 'SHARING': return this.connect ? '两颗光球正在融合…' : '正在模拟传送…'
      case 'CANCELLED': return '模拟已取消，可重新开始。'
      case 'MOCK_COMPLETED':
        if (this.saving) return '正在保存到本机…'
        if (this.failed) return '保存失败，请重试。'
        return '模拟完成，已加入我的收藏。'
      default: return this.connect ? '模拟两台设备轻碰，合成双星收藏卡。' : '选择一颗光球，在本机模拟传送。'
    }
  }

  @Builder
  fusion() {
    ForEach([-1, 1], (side: number) => {
      FloatingOrb({ diameter: 94, tint: side < 0 ? Theme.blue : Theme.violet })
        .translate({ x: this.phase === 'SHARING' || this.phase === 'MOCK_COMPLETED' ? 0 : side * 64 })
        .animation({ duration: this.phase === 'SHARING' ? 820 : Theme.motion, curve: Curve.EaseInOut })
    })
    Column({ space: 10 }) {
      FloatingOrb({ diameter: 82 })
      Text(CARD.title).fontSize(18).fontColor(Theme.ink).fontWeight(FontWeight.Medium)
    }.padding(24).width(190).borderRadius(28)
    .linearGradient({ angle: 140, colors: [['#F4FCFF', 0], ['#BFE7FF', 0.45], ['#E7DFFF', 1]] })
    .border({ width: 1.5, color: Color.White })
    .shadow({ radius: 20, color: '#307286DB', offsetY: 9 })
    .opacity(this.phase === 'MOCK_COMPLETED' ? 1 : 0)
    .scale({ x: this.phase === 'MOCK_COMPLETED' ? 1 : 0.58, y: this.phase === 'MOCK_COMPLETED' ? 1 : 0.58 })
    .animation({ duration: Theme.motion, curve: Curve.EaseOut })
  }

  @Builder
  transfer() {
    Column().width(70).height(142).borderRadius(35)
      .linearGradient({ angle: 180, colors: [['#FFFFFFFF', 0], ['#77FFFFFF', 0.45], ['#00FFFFFF', 1]] })
      .opacity(this.phase === 'SHARING' ? 1 : 0)
      .translate({ y: this.phase === 'SHARING' ? 24 : 58 })
      .animation({ duration: Theme.motion, curve: Curve.EaseOut })
    ForEach([-3, -2, -1, 1, 2, 3], (i: number) => {
      Column().width(4).height(4 + Math.abs(i) * 2).borderRadius(6)
        .backgroundColor(Color.White)
        .opacity(this.phase === 'SHARING' ? 1 : 0)
        .translate({ x: i * 15, y: this.phase === 'SHARING' ? 68 - Math.abs(i) * 34 : 65 })
        .animation({ duration: 620, curve: Curve.EaseOut })
    })
    FloatingOrb({ diameter: 116, tint: this.choice === 0 ? Theme.blue : Theme.violet })
      .translate({ y: this.phase === 'SHARING' ? -68 : this.phase === 'PREPARING' ? 34 : 0 })
      .scale({ x: this.phase === 'PREPARING' ? 0.84 : 1, y: this.phase === 'PREPARING' ? 0.84 : 1 })
      .animation({ duration: this.phase === 'SHARING' ? 760 : Theme.motion, curve: Curve.EaseInOut })
  }

  build() {
    NavDestination() {
      Scroll() {
        Column({ space: 20 }) {
          Text('本机模拟 · MOCK').fontColor(Theme.blue).fontSize(14).fontWeight(FontWeight.Medium)
          Stack() {
            LightStage({ energy: this.running(), tint: this.connect || this.choice === 1 ? Theme.violet : Theme.ice })
            if (this.connect) {
              this.fusion()
            } else {
              this.transfer()
            }
          }.width('100%').height(296).hitTestBehavior(HitTestMode.None)
          if (!this.connect) {
            Row({ space: 10 }) {
              ForEach(ORBS, (item: Collectible, index: number) => {
                Button(item.title).height(48).clickEffect(Theme.press)
                  .backgroundColor(index === this.choice ? Theme.blue : Color.White)
                  .fontColor(index === this.choice ? Color.White : Theme.ink)
                  .onClick(() => {
                    this.choice = index
                    this.phase = 'READY'
                    this.failed = false
                  })
              })
            }.enabled(!this.running() && !this.saving)
          }
          Text(this.message()).fontColor(Theme.muted).textAlign(TextAlign.Center)
          Button(this.running() ? '取消模拟' : this.failed ? '重试保存' : this.connect ? '模拟碰一碰' : '模拟传送')
            .height(54).width('90%').clickEffect(Theme.press)
            .backgroundColor(this.running() ? Theme.glass : Theme.blue)
            .fontColor(this.running() ? Theme.ink : Color.White)
            .shadow({ radius: 16, color: '#263864BB', offsetY: 6 })
            .animation({ duration: 200, curve: Curve.EaseOut })
            .enabled(!this.saving)
            .onClick(() => {
              if (this.running()) {
                this.cancel()
              } else {
                this.run()
              }
            })
        }.width('100%').constraintSize({ maxWidth: 520 }).padding(Theme.inset)
      }.width('100%').height('100%')
    }.linearGradient(Theme.sky).title(this.connect ? '碰一碰分享' : '隔空传送')
    .onWillHide(() => { this.cancel() })
  }
}
