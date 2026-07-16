import { AlertService } from '../services/ApiService'
import { AlertRecord } from '../models/AlertRecord'

/**
 * 预警记录列表页
 */
@Entry
@Component
struct AlertListPage {
  @State alerts: AlertRecord[] = []
  @State loading: boolean = false
  @State total: number = 0
  @State page: number = 1
  @State filterMemberId: number = -1
  @State filterIsRead: number = -1

  aboutToAppear(): void {
    this.loadAlerts()
  }

  build() {
    Column() {
      // 顶部栏
      Row() {
        Button('← 返回')
          .fontSize(14)
          .backgroundColor('#00000000')
          .fontColor('#1890FF')
          .onClick(() => {
            this.getUIContext().getRouter().back()
          })
        Blank()
        Text('预警记录')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
        Blank()
        Text('')
          .width(60)
      }
      .width('100%')
      .padding(16)
      .margin({ top: 24 })

      // 筛选切换
      Row({ space: 12 }) {
        Text('全部')
          .fontSize(13)
          .fontColor(this.filterIsRead === -1 ? Color.White : '#666666')
          .padding({ left: 14, right: 14, top: 6, bottom: 6 })
          .borderRadius(14)
          .backgroundColor(this.filterIsRead === -1 ? '#1890FF' : '#E8E8E8')
          .onClick(() => {
            this.filterIsRead = -1
            this.page = 1
            this.loadAlerts()
          })

        Text('未读')
          .fontSize(13)
          .fontColor(this.filterIsRead === 0 ? Color.White : '#666666')
          .padding({ left: 14, right: 14, top: 6, bottom: 6 })
          .borderRadius(14)
          .backgroundColor(this.filterIsRead === 0 ? '#1890FF' : '#E8E8E8')
          .onClick(() => {
            this.filterIsRead = 0
            this.page = 1
            this.loadAlerts()
          })

        Text('已读')
          .fontSize(13)
          .fontColor(this.filterIsRead === 1 ? Color.White : '#666666')
          .padding({ left: 14, right: 14, top: 6, bottom: 6 })
          .borderRadius(14)
          .backgroundColor(this.filterIsRead === 1 ? '#1890FF' : '#E8E8E8')
          .onClick(() => {
            this.filterIsRead = 1
            this.page = 1
            this.loadAlerts()
          })
      }
      .margin({ bottom: 16 })
      .padding({ left: 16 })

      // 预警列表
      if (this.alerts.length === 0 && !this.loading) {
        Column() {
          Text('暂无预警记录')
            .fontSize(15)
            .fontColor('#999999')
            .margin({ top: 80 })
          Text('您的健康数据一切正常')
            .fontSize(13)
            .fontColor('#CCCCCC')
            .margin({ top: 8 })
        }
        .width('100%')
        .layoutWeight(1)
      }

      if (this.alerts.length > 0) {
        List({ space: 10 }) {
          ForEach(this.alerts, (item: AlertRecord) => {
            ListItem() {
              this.buildAlertItem(item)
            }
          }, (item: AlertRecord) => String(item.alertId))
        }
        .layoutWeight(1)
        .padding({ left: 16, right: 16 })
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }

  @Builder
  buildAlertItem(item: AlertRecord) {
    Row() {
      // 左侧等级色条
      Column()
        .width(4)
        .height('100%')
        .borderRadius(2)
        .backgroundColor(this.getLevelColor(item.alertLevel))

      Column() {
        Row() {
          Text(this.getTypeLabel(item.alertType))
            .fontSize(13)
            .fontWeight(FontWeight.Medium)
            .fontColor(this.getLevelColor(item.alertLevel))
            .padding({ left: 6, right: 6, top: 2, bottom: 2 })
            .borderRadius(4)
            .backgroundColor(this.getLevelBg(item.alertLevel))

          Blank()

          Text(item.isRead === 1 ? '已读' : '新')
            .fontSize(11)
            .fontColor(item.isRead === 1 ? '#CCCCCC' : '#1890FF')
        }
        .width('100%')

        Text(item.alertMessage)
          .fontSize(14)
          .fontColor('#333333')
          .margin({ top: 8 })
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })

        Text(item.createdAt)
          .fontSize(11)
          .fontColor('#999999')
          .margin({ top: 6 })
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      .margin({ left: 12 })
    }
    .width('100%')
    .padding(14)
    .borderRadius(12)
    .backgroundColor(Color.White)
    .onClick(() => {
      this.markAsRead(item)
    })
  }

  private getLevelColor(level: string): string {
    if (level === 'high') return '#FF4D4F'
    if (level === 'medium') return '#FAAD14'
    return '#1890FF'
  }

  private getLevelBg(level: string): string {
    if (level === 'high') return '#FFF1F0'
    if (level === 'medium') return '#FFFBE6'
    return '#E6F7FF'
  }

  private getTypeLabel(alertType: string): string {
    if (alertType === 'high') return '偏高'
    if (alertType === 'low') return '偏低'
    if (alertType === 'abnormal') return '异常'
    return alertType
  }

  private async markAsRead(item: AlertRecord): Promise<void> {
    if (item.isRead === 1) return
    try {
      await AlertService.markRead(item.alertId)
      item.isRead = 1
    } catch (err) {
      // 静默处理
    }
  }

  private async loadAlerts(): Promise<void> {
    this.loading = true
    try {
      const response = await AlertService.getList(this.filterMemberId, this.filterIsRead, this.page, 20)
      if (response.isSuccess() && response.data) {
        this.alerts = response.data.records
        this.total = response.data.total
      }
    } catch (err) {
      // 静默处理
    } finally {
      this.loading = false
    }
  }
}
