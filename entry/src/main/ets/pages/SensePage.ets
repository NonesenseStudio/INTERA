import { LightStage } from '../components/LightStage'
import { FloatingOrb } from '../components/FloatingOrb'
import { Theme } from '../components/Theme'
import { HandMode } from '../models/Interaction'
import { HandSenseService, SenseState } from '../services/HandSenseService'

@Component
export struct SensePage {
  @Prop @Watch('visibilityChanged') active: boolean = true
  @State private hand: HandMode = HandMode.NONE
  @State private state: SenseState = 'idle'
  @State private mock: boolean = false
  private service: HandSenseService = new HandSenseService()
  private modes: HandMode[] = [HandMode.LEFT, HandMode.BOTH, HandMode.RIGHT, HandMode.NONE, HandMode.UNKNOWN]

  private visibilityChanged(): void {
    if (!this.active && !this.mock) this.stop()
  }

  aboutToDisappear(): void { this.service.stop() }

  private listening(): boolean {
    return this.state === 'waiting' || this.state === 'live'
  }

  private stop(): void {
    this.state = this.service.stop() ? 'idle' : 'error'
    this.hand = HandMode.NONE
  }

  private toggle(): void {
    if (this.listening()) {
      this.stop()
      return
    }
    if (!this.active) return
    this.state = 'waiting'
    const result = this.service.start((hand: HandMode) => {
      this.hand = hand
      this.state = 'live'
    })
    if (result !== 'waiting') this.state = result
  }

  private titleText(): string {
    if (this.mock || this.state === 'live') return this.hand === HandMode.UNKNOWN ? '暂未识别' : this.hand
    switch (this.state) {
      case 'waiting': return '正在识别握姿…'
      case 'unsupported': return '此设备不支持智感握姿'
      case 'denied': return '未获得手势检测权限'
      case 'error': return '握姿感知异常'
      default: return '握住手机，试着换手'
    }
  }

  private hint(): string {
    if (this.mock) return '点选下方握姿，预览光球的变化。'
    if (this.listening()) return '单手时光球随手移动，双手时放大。'
    if (this.state === 'unsupported') return '可以切换到模拟模式，体验不同握姿。'
    if (this.state !== 'idle') return '请稍后重试，或切换到模拟模式。'
    return '光球会跟随握姿移动。离开页面或切到后台后，感知自动停止。'
  }

  private displacement(): number {
    return this.hand === HandMode.LEFT ? -60 : this.hand === HandMode.RIGHT ? 60 : 0
  }

  build() {
    NavDestination() {
      Scroll() {
        Column({ space: 14 }) {
          Text(this.mock ? '模拟握姿 · MOCK' : this.listening() ? '正在感知 · REAL' : '设备感知')
            .fontColor(Theme.blue).fontSize(14).fontWeight(FontWeight.Medium)
          Stack() {
            LightStage({ shift: this.displacement(), energy: this.hand === HandMode.BOTH })
            FloatingOrb({ diameter: 120 })
              .translate({ x: this.displacement() })
              .scale({ x: this.hand === HandMode.BOTH ? 1.28 : 1, y: this.hand === HandMode.BOTH ? 1.28 : 1 })
              .opacity(this.hand === HandMode.UNKNOWN ? 0.55 : 1)
              .animation({ duration: Theme.motion, curve: Curve.EaseInOut })
          }.width('100%').height(244).hitTestBehavior(HitTestMode.None)
          Text(this.titleText()).fontSize(23).fontWeight(FontWeight.Medium).fontColor(Theme.ink).textAlign(TextAlign.Center)
          Text(this.hint()).fontColor(Theme.muted).fontSize(15).lineHeight(23).constraintSize({ minHeight: 46 }).textAlign(TextAlign.Center)
          if (this.mock) {
            Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.Center }) {
              ForEach(this.modes, (mode: HandMode) => {
                Button(mode).height(48).fontSize(15).clickEffect(Theme.press).margin(4)
                  .backgroundColor(this.hand === mode ? Theme.blue : Color.White)
                  .fontColor(this.hand === mode ? Color.White : Theme.ink)
                  .onClick(() => { this.hand = mode })
              })
            }.padding(8).borderRadius(26).backgroundColor('#74FFFFFF')
          } else if (this.state !== 'unsupported') {
            Button(this.listening() ? '停止感知' : this.state === 'idle' ? '开始感知' : '重新尝试')
              .height(50).width('88%').backgroundColor(Theme.blue).fontColor(Color.White)
              .clickEffect(Theme.press).onClick(() => { this.toggle() })
          }
          Button(this.mock ? '返回设备感知' : '切换到模拟模式')
            .height(48).backgroundColor(Color.Transparent).fontColor(Theme.blue).fontSize(16)
            .onClick(() => {
              this.stop()
              if (this.state === 'idle') this.mock = !this.mock
            })
        }.width('100%').constraintSize({ maxWidth: 520 }).padding(Theme.inset)
      }.width('100%').height('100%')
    }.linearGradient(Theme.sky).title('智感握姿').onWillHide(() => { if (!this.mock) this.stop() })
  }
}
