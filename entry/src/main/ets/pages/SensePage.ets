import { LightStage } from '../components/LightStage'
import { FloatingOrb } from '../components/FloatingOrb'
import { Theme } from '../components/Theme'
import { HandMode } from '../models/Interaction'

@Component
export struct SensePage {
  @State private hand: HandMode = HandMode.NONE
  private modes: HandMode[] = [HandMode.LEFT, HandMode.BOTH, HandMode.RIGHT, HandMode.NONE, HandMode.UNKNOWN]

  private displacement(): number {
    return this.hand === HandMode.LEFT ? -60 : this.hand === HandMode.RIGHT ? 60 : 0
  }

  build() {
    NavDestination() {
      Scroll() {
        Column({ space: 14 }) {
          Text('模拟握姿 · MOCK').fontColor(Theme.blue).fontSize(14).fontWeight(FontWeight.Medium)
          Stack() {
            LightStage({ shift: this.displacement(), energy: this.hand === HandMode.BOTH })
            FloatingOrb({ diameter: 120 })
              .translate({ x: this.displacement() })
              .scale({ x: this.hand === HandMode.BOTH ? 1.28 : 1, y: this.hand === HandMode.BOTH ? 1.28 : 1 })
              .opacity(this.hand === HandMode.UNKNOWN ? 0.55 : 1)
              .animation({ duration: Theme.motion, curve: Curve.EaseInOut })
          }.width('100%').height(280)
          Text(this.hand).fontSize(26).fontWeight(FontWeight.Medium).fontColor(Theme.ink).margin({ bottom: 12 })
          Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.Center }) {
            ForEach(this.modes, (mode: HandMode) => {
              Button(mode).height(48).clickEffect(Theme.press).margin(5)
                .backgroundColor(this.hand === mode ? Theme.blue : Color.White)
                .fontColor(this.hand === mode ? Color.White : Theme.ink)
                .animation({ duration: 200, curve: Curve.EaseOut })
                .onClick(() => { this.hand = mode })
            })
          }.padding(10).borderRadius(26).backgroundColor('#74FFFFFF')
          .border({ width: 1, color: Theme.glass })
          Text('点选握姿查看光球变化，未开启设备监听。').fontColor(Theme.muted).fontSize(14)
        }.width('100%').constraintSize({ maxWidth: 520 }).padding(Theme.inset)
      }.width('100%').height('100%').linearGradient(Theme.sky)
    }.title('智感握姿')
  }
}
