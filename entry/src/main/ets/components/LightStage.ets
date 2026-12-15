import { Theme } from './Theme'

@Component
export struct LightStage {
  @Prop shift: number = 0
  @Prop energy: boolean = false
  @Prop tint: string = '#899EFF'

  build() {
    Stack() {
      Column().width(384).height(320)
        .radialGradient({ center: ['50%', '50%'], radius: '50%',
          colors: [['#E2FFFFFF', 0], [this.tint, 0.44], ['#00CBDFFF', 1]] })
        .opacity(this.energy ? 0.75 : 0.42)
        .translate({ x: this.shift })
        .animation({ duration: Theme.motion, curve: Curve.EaseInOut })
      ForEach([0, 1], (i: number) => {
        Column().width(i === 0 ? 254 : 312).height(i === 0 ? 132 : 168)
          .borderRadius(160).border({ width: 1, color: i === 0 ? '#EBFFFFFF' : '#96FFFFFF' })
          .rotate({ angle: this.energy ? -8 : -22 })
          .scale({ x: this.energy ? 0.8 : 1, y: this.energy ? 1.12 : 1 })
          .animation({ duration: 540, curve: Curve.EaseInOut })
      })
      Column().width(184).height(24)
        .radialGradient({ center: ['50%', '50%'], radius: '50%',
          colors: [['#466A84E4', 0], ['#006A84E4', 1]] })
        .translate({ x: this.shift, y: 104 })
        .animation({ duration: Theme.motion, curve: Curve.EaseInOut })
    }.width('100%').height('100%').hitTestBehavior(HitTestMode.None)
  }
}
