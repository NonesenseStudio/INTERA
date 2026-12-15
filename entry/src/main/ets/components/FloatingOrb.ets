import { Theme } from './Theme'

@Component
export struct FloatingOrb {
  @Prop diameter: number = 154
  @Prop tint: string = Theme.violet
  @State private lift: boolean = false
  floating: boolean = false

  build() {
    Stack() {
      Column().width('100%').height('100%').borderRadius(this.diameter)
        .radialGradient({ center: ['39%', '32%'], radius: '73%',
          colors: [['#FAFEFF', 0], ['#BEF6FF', 0.28], [Theme.ice, 0.47],
            ['#739BFF', 0.66], [this.tint, 0.81], ['#EFFAFF', 0.99]] })
        .shadow({ radius: this.diameter * 0.19, color: '#5786A5FF', offsetY: this.diameter * 0.09 })
      Column().width('98%').height('98%').borderRadius(this.diameter)
        .linearGradient({ angle: 148, colors: [['#FAFFFFFF', 0], ['#00FFFFFF', 0.29],
          ['#0AFFFFFF', 0.56], ['#A0FFFFFF', 0.83], ['#40CCF8FF', 1]] })
        .border({ width: 1.3, color: '#DEFFFFFF' })
      Column().width('85%').height('81%').borderRadius(this.diameter)
        .radialGradient({ center: ['60%', '70%'], radius: '65%',
          colors: [[this.tint, 0], ['#00FFFFFF', 0.78], ['#83FFFFFF', 1]] })
        .opacity(0.68)
      Column().width('65%').height('29%').borderRadius(this.diameter)
        .linearGradient({ angle: 176, colors: [['#F0FFFFFF', 0], ['#00FFFFFF', 1]] })
        .rotate({ angle: -26 }).translate({ x: -this.diameter * 0.11, y: -this.diameter * 0.25 })
      Column().width('37%').height('8%').borderRadius(this.diameter)
        .radialGradient({ center: ['50%', '50%'], radius: '50%',
          colors: [['#F0FFFFFF', 0], ['#00FFFFFF', 1]] })
        .rotate({ angle: -34 }).translate({ x: this.diameter * 0.24, y: this.diameter * 0.29 })
    }
    .width(this.diameter).height(this.diameter)
    .translate({ y: this.lift ? -8 : 0 })
    .animation({ duration: 3200, curve: Curve.EaseInOut, iterations: this.floating ? -1 : 1,
      playMode: PlayMode.Alternate })
    .onAppear(() => { this.lift = this.floating })
  }
}
