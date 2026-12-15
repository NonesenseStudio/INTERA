import { FloatingOrb } from '../components/FloatingOrb'
import { Theme, LightButton } from '../components/Theme'
import { LightStage } from '../components/LightStage'
import { SensePage } from './SensePage'
import { SharePage } from './SharePage'
import { CollectionPage } from './CollectionPage'

@Entry
@Component
struct Index {
  private surface: LightButton = new LightButton()
  private paths: NavPathStack = new NavPathStack()
  @State private home: boolean = true
  @State private active: boolean = true

  onPageShow(): void { this.active = true }
  onPageHide(): void { this.active = false }

  @Builder
  destination(name: string) {
    if (name === 'SENSE') {
      SensePage({ active: this.active })
    } else if (name === 'TRANSFER' || name === 'CONNECT') {
      SharePage({ connect: name === 'CONNECT', active: this.active })
    } else if (name === 'COLLECTION') {
      CollectionPage()
    } else {
      NavDestination() {
        Text('暂无接收内容，请返回首页。').fontColor(Theme.muted)
      }.title('接收内容').linearGradient(Theme.sky)
    }
  }

  @Builder
  moduleCard(name: string, title: string, tint: string) {
    Button({ type: ButtonType.Normal }) {
      Row({ space: 16 }) {
        Stack() {
          if (name === 'SENSE') {
            ForEach([0, 1, 2, 3, 4], (i: number) => {
              Column().width(3).height(29 - Math.abs(2 - i) * 9).borderRadius(2)
                .backgroundColor(Color.White).translate({ x: (i - 2) * 5 })
            })
          } else if (name === 'TRANSFER') {
            ForEach([0, 1, 2], (i: number) => {
              Column().width(11).height(11)
                .border({ width: { top: 2.4, right: 2.4 }, color: Color.White })
                .translate({ x: i * 5 - 5, y: 5 - i * 5 }).opacity(0.4 + i * 0.3)
            })
          } else {
            ForEach([-1, 1], (side: number) => {
              Column().width(18).height(18).borderRadius(10)
                .border({ width: 2.2, color: Color.White })
                .translate({ x: side * 5, y: side * -3 })
            })
          }
        }.width(44).height(44).borderRadius(16)
        .linearGradient({ angle: 150, colors: [[tint, 0], [name === 'CONNECT' ? '#158F9E' :
          name === 'SENSE' ? '#346FE7' : '#7556DE', 1]] })
        Column({ space: 3 }) {
          Text(title).fontSize(18).fontWeight(FontWeight.Medium).fontColor(Theme.ink)
          Text(name === 'SENSE' ? '换手时，光球跟着移动' : '本机模拟 · MOCK').fontSize(13).fontColor(Theme.muted)
        }.alignItems(HorizontalAlign.Start).layoutWeight(1)
        Column().width(9).height(9).rotate({ angle: 45 })
          .border({ width: { top: 1.7, right: 1.7 }, color: Theme.muted })
      }.width('100%').padding({ left: 20, right: 20, top: 15, bottom: 15 })
    }
    .borderRadius(24).width('100%').backgroundColor(Theme.glass).attributeModifier(this.surface)
    .onClick(() => { this.paths.pushPathByName(name, null) })
  }

  build() {
    Navigation(this.paths) {
      Scroll() {
        Column({ space: 10 }) {
          Row() {
            Text('HARMONY').letterSpacing(3).fontSize(16).fontWeight(FontWeight.Bold).fontColor(Theme.ink)
            Blank()
            Button('我的收藏').backgroundColor(Theme.glass).attributeModifier(this.surface).fontColor(Theme.ink).fontSize(15).height(44)
              .onClick(() => { this.paths.pushPathByName('COLLECTION', null) })
          }.width('100%')
          Stack() {
            LightStage()
            if (this.home && this.active) {
              FloatingOrb({ floating: true })
            }
          }.height(244).width('100%').hitTestBehavior(HitTestMode.None)
          Text('交互之间').fontSize(34).letterSpacing(4).fontWeight(FontWeight.Medium).fontColor(Theme.ink)
          Text('让设备之间，产生新的可能。').fontSize(14).fontColor(Theme.muted).margin({ bottom: 14 })
          this.moduleCard('SENSE', '智感握姿', Theme.ice)
          this.moduleCard('TRANSFER', '隔空传送', Theme.violet)
          this.moduleCard('CONNECT', '碰一碰分享', '#65DDD1')
        }.width('100%').constraintSize({ maxWidth: 520 }).padding(Theme.inset)
      }.height('100%').width('100%')
    }
    .linearGradient(Theme.sky)
    .mode(NavigationMode.Stack)
    .hideTitleBar(true)
    .navDestination(this.destination)
    .onNavBarStateChange((visible: boolean) => { this.home = visible })
  }
}
