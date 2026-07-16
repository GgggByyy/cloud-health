import { RecordService } from '../services/ApiService'
import { HealthRecord } from '../models/HealthRecord'

/**
 * 数据详情/趋势页
 */
@Entry
@Component
struct DataDetailPage {
  @State memberId: number = 0
  @State recordType: string = 'blood_pressure'
  @State typeLabel: string = '血压'
  @State period: string = 'week'
  @State records: HealthRecord[] = []
  @State loading: boolean = false

  aboutToAppear(): void {
    const params = this.getUIContext().getRouter().getParams() as Record<string, Object>
    if (params) {
      if (params['memberId']) {
        this.memberId = Number(params['memberId'])
      }
      if (params['type']) {
        this.recordType = params['type'] as string
        this.updateLabel()
      }
    }
    this.loadRecords()
  }

  private updateLabel(): void {
    if (this.recordType === 'blood_pressure') this.typeLabel = '血压'
    if (this.recordType === 'blood_sugar') this.typeLabel = '血糖'
    if (this.recordType === 'body_fat') this.typeLabel = '体脂'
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
        Text(this.typeLabel + '详情')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
        Blank()
        Text('')
          .width(60)
      }
      .width('100%')
      .padding(16)
      .margin({ top: 24 })

      // 周期切换
      Row({ space: 12 }) {
        Text('本周')
          .fontSize(13)
          .fontColor(this.period === 'week' ? Color.White : '#666666')
          .padding({ left: 14, right: 14, top: 6, bottom: 6 })
          .borderRadius(14)
          .backgroundColor(this.period === 'week' ? '#1890FF' : '#E8E8E8')
          .onClick(() => {
            this.period = 'week'
            this.loadRecords()
          })

        Text('本月')
          .fontSize(13)
          .fontColor(this.period === 'month' ? Color.White : '#666666')
          .padding({ left: 14, right: 14, top: 6, bottom: 6 })
          .borderRadius(14)
          .backgroundColor(this.period === 'month' ? '#1890FF' : '#E8E8E8')
          .onClick(() => {
            this.period = 'month'
            this.loadRecords()
          })
      }
      .margin({ bottom: 16 })
      .padding({ left: 16 })

      // 趋势图表占位区域
      Column() {
        Text('趋势图表（即将支持）')
          .fontSize(14)
          .fontColor('#999999')
      }
      .width('100%')
      .height(200)
      .backgroundColor('#FAFAFA')
      .borderRadius(12)
      .justifyContent(FlexAlign.Center)
      .margin({ left: 16, right: 16, bottom: 16 })

      // 记录列表
      Text('历史记录')
        .fontSize(15)
        .fontWeight(FontWeight.Medium)
        .alignSelf(ItemAlign.Start)
        .margin({ left: 16, bottom: 8 })

      if (this.records.length === 0 && !this.loading) {
        Text('暂无记录')
          .fontSize(14)
          .fontColor('#999999')
          .margin({ top: 40 })
      }

      if (this.records.length > 0) {
        List({ space: 8 }) {
          ForEach(this.records, (item: HealthRecord) => {
            ListItem() {
              Row() {
                Column() {
                  Text(this.getRecordSummary(item))
                    .fontSize(15)
                    .fontWeight(FontWeight.Medium)
                    .fontColor('#333333')
                  Text(item.recordTime)
                    .fontSize(11)
                    .fontColor('#999999')
                    .margin({ top: 2 })
                }
                .alignItems(HorizontalAlign.Start)

                Blank()

                if (item.note) {
                  Text(item.note)
                    .fontSize(12)
                    .fontColor('#999999')
                    .maxLines(1)
                }
              }
              .width('100%')
              .padding(12)
              .borderRadius(8)
              .backgroundColor(Color.White)
            }
          }, (item: HealthRecord) => String(item.recordId))
        }
        .layoutWeight(1)
        .padding({ left: 16, right: 16 })
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }

  private getRecordSummary(item: HealthRecord): string {
    if (item.recordType === 'blood_pressure') {
      return '血压 ' + item.value1 + '/' + item.value2 + ' mmHg'
    }
    if (item.recordType === 'blood_sugar') {
      return '血糖 ' + item.value1 + ' mmol/L'
    }
    if (item.recordType === 'body_fat') {
      return '体重 ' + item.value1 + 'kg  体脂 ' + item.value2 + '%'
    }
    return item.value1 + ''
  }

  private async loadRecords(): Promise<void> {
    this.loading = true
    try {
      const response = await RecordService.getList(this.memberId, this.recordType, '', '', 1, 50)
      if (response.isSuccess() && response.data) {
        this.records = response.data.records
      }
    } catch (err) {
      // 静默处理
    } finally {
      this.loading = false
    }
  }
}
