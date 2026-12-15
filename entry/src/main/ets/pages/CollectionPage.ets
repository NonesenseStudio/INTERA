import { Theme } from '../components/Theme'
import { FloatingOrb } from '../components/FloatingOrb'
import { DemoRecord } from '../models/Interaction'
import { CollectionService } from '../services/CollectionService'

@Component
export struct CollectionPage {
  @State private rows: DemoRecord[] = []
  @State private loading: boolean = true
  @State private error: boolean = false
  private disposed: boolean = false

  aboutToAppear(): void { this.loadRows() }
  aboutToDisappear(): void { this.disposed = true }

  private async loadRows(): Promise<void> {
    this.loading = true
    this.error = false
    try {
      const rows = await CollectionService.list(this.getUIContext().getHostContext())
      if (!this.disposed) {
        this.rows = rows
      }
    } catch {
      if (!this.disposed) {
        this.error = true
      }
    } finally {
      if (!this.disposed) {
        this.loading = false
      }
    }
  }

  build() {
    NavDestination() {
      Column({ space: 16 }) {
        if (this.loading) {
          Text('正在读取收藏…').fontColor(Theme.muted)
        } else if (this.error) {
          Text('无法读取本机收藏').fontColor(Theme.ink)
          Button('重新加载').clickEffect(Theme.press).onClick(() => { this.loadRows() })
        } else if (this.rows.length === 0) {
          FloatingOrb({ diameter: 100 }).margin({ bottom: 14 })
          Text('还没有收藏').fontColor(Theme.ink).fontSize(22)
          Text('完成模拟传送或碰一碰后，收藏会出现在这里。').fontColor(Theme.muted).textAlign(TextAlign.Center)
        } else {
          List({ space: 12 }) {
            ForEach(this.rows, (row: DemoRecord) => {
              ListItem() {
                Row({ space: 18 }) {
                  FloatingOrb({ diameter: 46, tint: row.content.id === 'orb.ice' ? Theme.blue : Theme.violet })
                  Column({ space: 7 }) {
                    Text(row.content.title).fontSize(19).fontColor(Theme.ink)
                    Text((row.source === 'CONNECT' ? '碰一碰分享' : '隔空传送') + ' · ' + row.mode)
                      .fontColor(Theme.blue)
                    Text(new Date(row.createdAt).toLocaleString('zh-CN')).fontColor(Theme.muted).fontSize(13)
                  }.layoutWeight(1).alignItems(HorizontalAlign.Start)
                }.width('100%').padding(18).border({ width: 1, color: Color.White })
                .backgroundColor(Theme.glass).borderRadius(Theme.inset)
              }
            })
          }.layoutWeight(1).width('100%')
        }
      }.width('100%').height('100%').justifyContent(FlexAlign.Center)
      .padding(Theme.inset)
    }.linearGradient(Theme.sky).title('我的收藏')
  }
}
