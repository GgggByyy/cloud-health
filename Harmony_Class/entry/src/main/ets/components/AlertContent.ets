import { AlertRecord } from '../models/AlertRecord'
import { isDarkMode } from '../common/ColorUtils'

@Component
export struct AlertContent {
  @Prop alerts: AlertRecord[] = []
  @Prop visibleBadge: number = 0
  onClearAlerts?: () => void
  onMarkRead?: (alertId: number) => void

  private levelColor(level: string): string {
    if (level === 'high') return isDarkMode() ? '#FF453A' : '#FF3B30'
    if (level === 'medium') return isDarkMode() ? '#FFD60A' : '#FF9500'
    return isDarkMode() ? '#0A84FF' : '#007AFF'
  }
  private levelBg(level: string): string {
    if (level === 'high') return isDarkMode() ? '#2A1515' : '#FFF1F0'
    if (level === 'medium') return isDarkMode() ? '#2A2010' : '#FFF5E6'
    return isDarkMode() ? '#152A3A' : '#E6F2FF'
  }
  private typeLabel(type: string): string {
    if (type === 'high') return '偏高'; if (type === 'low') return '偏低'; return '异常'
  }

  build() {
    Column() {
      Row() {
        Text('预警中心').fontSize(26).fontWeight(FontWeight.Bold).fontColor($r('app.color.text_primary'))
        Blank()
        if (this.visibleBadge > 0) {
          SymbolGlyph($r('sys.symbol.checkmark_circle'))
            .fontSize(22)
            .fontColor([$r('app.color.theme_primary')])
            .onClick(() => { if (this.onClearAlerts) this.onClearAlerts() })
        }
      }
      .width('100%').height(112)
      .padding({ left: 20, right: 20, top: 48, bottom: 16 })
      .backgroundColor('rgba(242,242,242,0.85)')
      .backgroundBlurStyle(BlurStyle.Regular)
      .borderWidth({ bottom: 0.5 })
      .borderColor($r('app.color.border_light'))

      if (this.alerts.length === 0) {
        Column() {
          SymbolGlyph($r('sys.symbol.checkmark')).fontSize(40).fontColor([$r('app.color.theme_success')])
          Text('一切正常').fontSize(17).fontWeight(FontWeight.Medium).fontColor($r('app.color.text_primary')).margin({ top: 12 })
          Text('暂无健康预警').fontSize(14).fontColor($r('app.color.text_tertiary')).margin({ top: 4 })
        }.width('100%').layoutWeight(1).justifyContent(FlexAlign.Center)
      } else {
        List({ space: 8 }) {
          ForEach(this.alerts, (item: AlertRecord) => {
            ListItem() {
              Column() {
                Row() {
                  Text(this.typeLabel(item.alertType)).fontSize(11).fontWeight(FontWeight.Medium)
                    .fontColor(this.levelColor(item.alertLevel))
                    .padding({ left: 6, right: 6, top: 2, bottom: 2 }).borderRadius(4)
                    .backgroundColor(this.levelBg(item.alertLevel))
                  Blank()
                  Text(item.createdAt).fontSize(11).fontColor($r('app.color.text_tertiary'))
                }.width('100%')
                Text(item.alertMessage).fontSize(14).fontColor($r('app.color.text_primary')).margin({ top: 6 }).maxLines(2)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
              }
              .width('100%').alignItems(HorizontalAlign.Start)
              .padding({ left: 12, right: 12, top: 10, bottom: 10 }).borderRadius(10)
              .backgroundColor($r('app.color.bg_card'))
              .border({ width: { left: 3 }, color: this.levelColor(item.alertLevel) })
              .onClick(() => { if (this.onMarkRead) this.onMarkRead(item.alertId) })
            }
          }, (item: AlertRecord) => String(item.alertId))
        }.layoutWeight(1).padding({ left: 16, right: 16, top: 12 })
      }
    }.width('100%').height('100%').backgroundColor($r('app.color.bg_page'))
  }
}
