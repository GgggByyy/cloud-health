import { AlertService } from '../services/ApiService'
import { AlertRecord } from '../models/AlertRecord'

@Entry
@Component
struct ProfilePage {
  @State alerts: AlertRecord[] = []

  aboutToAppear(): void { this.loadAlerts() }

  build() {
    Column() {
      // 顶部栏 — 沉浸光感
      Row() {
        SymbolGlyph($r('sys.symbol.chevron_left')).fontSize(22).fontColor(['#007AFF'])
          .onClick(() => { this.getUIContext().getRouter().back() })
        Blank()
        Text('预警中心').fontSize(19).fontWeight(FontWeight.Medium)
        Blank()
        SymbolGlyph($r('sys.symbol.gearshape')).fontSize(22).fontColor(['#007AFF'])
          .onClick(() => { this.getUIContext().getRouter().pushUrl({ url: 'pages/SettingsPage' }) })
      }
      .width('100%')
      .height(112)
      .padding({ left: 20, right: 20, top: 48, bottom: 16 })
      .backgroundColor('rgba(242,242,242,0.85)')
      .backgroundBlurStyle(BlurStyle.Regular)
      .borderWidth({ bottom: 0.5 })
      .borderColor('#E0E0E0')

      // 预警列表
      if (this.alerts.length === 0) {
        Column() {
          Text('暂无预警').fontSize(15).fontColor('#8E8E93').margin({ top: 80 })
          Text('健康数据一切正常').fontSize(13).fontColor('#C7C7CC').margin({ top: 8 })
        }.width('100%').layoutWeight(1)
      } else {
        List({ space: 10 }) {
          ForEach(this.alerts, (item: AlertRecord) => {
            ListItem() {
              Row() {
                Column().width(4).height('100%').borderRadius(2).backgroundColor(this.levelColor(item.alertLevel))
                Column() {
                  Row() {
                    Text(this.typeLabel(item.alertType)).fontSize(12).fontWeight(FontWeight.Medium)
                      .fontColor(this.levelColor(item.alertLevel))
                      .padding({ left: 6, right: 6, top: 1, bottom: 1 }).borderRadius(4)
                      .backgroundColor(this.levelBg(item.alertLevel))
                    Blank()
                    Text(item.createdAt).fontSize(11).fontColor('#8E8E93')
                  }.width('100%')
                  Text(item.alertMessage).fontSize(14).fontColor('#333333').margin({ top: 6 }).maxLines(2)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                }.alignItems(HorizontalAlign.Start).layoutWeight(1).margin({ left: 12 })
              }.width('100%').padding(14).borderRadius(12).backgroundColor(Color.White)
              .onClick(() => { AlertService.markRead(item.alertId) })
            }
          }, (item: AlertRecord) => String(item.alertId))
        }.layoutWeight(1).padding({ left: 16, right: 16, top: 12 })
      }
    }.width('100%').height('100%').backgroundColor('#F5F5F5')
  }

  private levelColor(level: string): string {
    if (level === 'high') return '#FF3B30'
    if (level === 'medium') return '#FF9500'
    return '#007AFF'
  }
  private levelBg(level: string): string {
    if (level === 'high') return '#FFF1F0'
    if (level === 'medium') return '#FFF5E6'
    return '#E6F2FF'
  }
  private typeLabel(type: string): string {
    if (type === 'high') return '偏高'
    if (type === 'low') return '偏低'
    return '异常'
  }
  private async loadAlerts(): Promise<void> {
    try { const r = await AlertService.getList(-1, -1, 1, 100); if (r.code === 200 && r.data) this.alerts = r.data.records } catch (err) {}
  }
}
