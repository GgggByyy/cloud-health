import { RecordService } from '../services/ApiService'
import { HealthRecord } from '../models/HealthRecord'

@Entry
@Component
struct DataDetailPage {
  @State mid: number = 0; @State type: string = 'blood_pressure'
  @State label: string = '血压'; @State unit: string = 'mmHg'
  @State period: string = 'week'
  @State records: HealthRecord[] = []
  private settings: RenderingContextSettings = new RenderingContextSettings(true)
  private canvasCtx: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.settings)
  @State redraw: number = 0

  aboutToAppear(): void {
    const p = this.getUIContext().getRouter().getParams() as Record<string, Object>
    if (p) {
      if (p['memberId']) this.mid = Number(p['memberId'])
      if (p['type']) {
        this.type = p['type'] as string
        if (this.type === 'blood_pressure') { this.label = '血压'; this.unit = 'mmHg' }
        if (this.type === 'blood_sugar') { this.label = '血糖'; this.unit = 'mmol/L' }
        if (this.type === 'body_fat') { this.label = '体脂'; this.unit = 'kg / %' }
      }
    }
    this.load()
  }

  build() {
    Column() {
      Row() {
        SymbolGlyph($r('sys.symbol.chevron_left')).fontSize(22).fontColor([$r('app.color.icon_primary')])
          .onClick(() => { this.getUIContext().getRouter().back() })
        Blank()
        Text(this.label + '详情').fontSize(19).fontWeight(FontWeight.Medium).fontColor($r('app.color.text_primary'))
        Blank()
        Text('').width(32)
      }.width('100%').height(92)
      .padding({ left: 16, right: 16, top: 48, bottom: 12 })
      .backgroundColor('rgba(242,242,242,0.85)').backgroundBlurStyle(BlurStyle.Regular)
      .borderWidth({ bottom: 0.5 }).borderColor($r('app.color.border_light'))

      Row({ space: 8 }) {
        Text('本周').fontSize(13)
          .fontColor(this.period === 'week' ? $r('app.color.text_on_primary') : $r('app.color.text_secondary'))
          .padding({ left: 14, right: 14, top: 6, bottom: 6 }).borderRadius(14)
          .backgroundColor(this.period === 'week' ? $r('app.color.theme_primary') : $r('app.color.bg_unselected'))
          .onClick(() => { this.period = 'week'; this.redraw++; this.drawChart() })
        Text('本月').fontSize(13)
          .fontColor(this.period === 'month' ? $r('app.color.text_on_primary') : $r('app.color.text_secondary'))
          .padding({ left: 14, right: 14, top: 6, bottom: 6 }).borderRadius(14)
          .backgroundColor(this.period === 'month' ? $r('app.color.theme_primary') : $r('app.color.bg_unselected'))
          .onClick(() => { this.period = 'month'; this.redraw++; this.drawChart() })
      }.margin({ top: 12, bottom: 12 }).padding({ left: 16 }).width('100%')

      if (this.records.length === 0) {
        Text('暂无数据').fontSize(14).fontColor($r('app.color.text_secondary')).margin({ top: 60 })
      } else {
        Canvas(this.canvasCtx)
          .width('100%').height(240)
          .backgroundColor($r('app.color.bg_card'))
          .borderRadius(12).margin({ left: 16, right: 16 })
          .onReady(() => { this.drawChart() })
      }

      if (this.records.length > 0) {
        Text('历史记录').fontSize(14).fontWeight(FontWeight.Medium).fontColor($r('app.color.text_primary'))
          .margin({ left: 16, top: 16, bottom: 8 }).alignSelf(ItemAlign.Start)
      }

      List({ space: 8 }) {
        ForEach(this.records, (r: HealthRecord) => {
          ListItem() {
            Row() {
              Text(this.summary(r)).fontSize(14).fontColor($r('app.color.text_primary'))
              this.levelTag(r)
              Blank()
              Text(this.shortTime(r.recordTime)).fontSize(11).fontColor($r('app.color.text_tertiary'))
            }.width('100%').padding(12).borderRadius(8).backgroundColor($r('app.color.bg_card'))
          }
        }, (r: HealthRecord) => String(r.recordId))
      }.layoutWeight(1).padding({ left: 16, right: 16, top: 4 })
    }.width('100%').height('100%').backgroundColor($r('app.color.bg_page'))
  }

  private drawChart(): void {
    const ctx = this.canvasCtx
    const W = 340; const H = 240
    const padLeft = 36; const padRight = 12; const padTop = 24; const padBottom = 36
    const chartW = W - padLeft - padRight
    const chartH = H - padTop - padBottom

    ctx.clearRect(0, 0, W, H)

    const limit = this.period === 'week' ? 7 : 20
    const data = this.records.slice(0, limit).reverse()

    if (data.length === 0) {
      ctx.fillStyle = '#999999'
      ctx.font = '14px sans-serif'
      ctx.fillText('暂无数据', W / 2 - 28, H / 2)
      return
    }

    const vals1: number[] = data.map((r: HealthRecord): number => r.value1)
    const vals2: number[] = this.type === 'blood_pressure' ? data.map((r: HealthRecord): number => r.value2) : []
    const allVals: number[] = vals1.concat(vals2).filter((v: number): boolean => v > 0)
    const maxVal = allVals.length > 0 ? Math.max(...allVals) : 1
    const yMax = this.ceilNice(maxVal * 1.2)
    const ySteps = 4

    // Grid lines
    ctx.strokeStyle = '#E8E8E8'
    ctx.lineWidth = 0.5
    for (let i = 0; i <= ySteps; i++) {
      const y = padTop + (chartH / ySteps) * i
      ctx.beginPath()
      ctx.moveTo(padLeft, y)
      ctx.lineTo(W - padRight, y)
      ctx.stroke()

      ctx.fillStyle = '#8E8E93'
      ctx.font = '10px sans-serif'
      const val = Math.round(yMax - (yMax / ySteps) * i)
      ctx.fillText(String(val), padLeft - 30, y + 4)
    }

    if (this.period === 'week') {
      this.drawBars(ctx, vals1, vals2, chartW, chartH, padLeft, padTop, yMax, data.length)
    } else {
      this.drawLine(ctx, vals1, chartW, chartH, padLeft, padTop, yMax, data.length)
    }

    // Day labels
    ctx.fillStyle = '#8E8E93'
    ctx.font = '10px sans-serif'
    const step = chartW / (data.length - 1 || 1)
    const weekLabels = ['一', '二', '三', '四', '五', '六', '日']
    for (let i = 0; i < data.length; i++) {
      const x = padLeft + (this.period === 'week' ? (chartW / (data.length)) * (i + 0.5) : step * i)
      ctx.fillText(this.period === 'week' ? weekLabels[i % 7] : String(i + 1), x - 4, H - 8)
    }
  }

  private drawBars(ctx: CanvasRenderingContext2D, v1: number[], v2: number[], cw: number, ch: number, ox: number, oy: number, yMax: number, n: number): void {
    const barW = v2.length > 0 ? cw / n * 0.35 : cw / n * 0.5
    const gap = v2.length > 0 ? cw / n * 0.15 : cw / n * 0.25
    for (let i = 0; i < n; i++) {
      const x0 = ox + (cw / n) * i + gap
      const h1 = (v1[i] / yMax) * ch
      ctx.fillStyle = '#007AFF'
      ctx.fillRect(x0, oy + ch - h1, barW, h1 - 1)
      ctx.fillStyle = '#007AFF'
      ctx.font = '9px sans-serif'
      ctx.fillText(v1[i] > 0 ? String(Math.round(v1[i])) : '', x0 + 2, oy + ch - h1 - 2)

      if (v2.length > 0) {
        const x1 = x0 + barW + 4
        const h2 = (v2[i] / yMax) * ch
        ctx.fillStyle = '#34C759'
        ctx.fillRect(x1, oy + ch - h2, barW, h2 - 1)
        ctx.fillText(v2[i] > 0 ? String(Math.round(v2[i])) : '', x1 + 2, oy + ch - h2 - 2)
      }
    }
  }

  private drawLine(ctx: CanvasRenderingContext2D, vals: number[], cw: number, ch: number, ox: number, oy: number, yMax: number, n: number): void {
    if (n < 2) return
    const step = cw / (n - 1)
    
    // Fill area
    ctx.beginPath()
    ctx.moveTo(ox, oy + ch)
    for (let i = 0; i < n; i++) {
      const x = ox + step * i
      const y = oy + ch - (vals[i] / yMax) * ch
      ctx.lineTo(x, y)
    }
    ctx.lineTo(ox + step * (n - 1), oy + ch)
    ctx.closePath()
    ctx.fillStyle = 'rgba(0,122,255,0.1)'
    ctx.fill()

    // Line
    ctx.beginPath()
    ctx.strokeStyle = '#007AFF'
    ctx.lineWidth = 2
    for (let i = 0; i < n; i++) {
      const x = ox + step * i
      const y = oy + ch - (vals[i] / yMax) * ch
      if (i === 0) ctx.moveTo(x, y); else ctx.lineTo(x, y)
    }
    ctx.stroke()

    // Dots
    for (let i = 0; i < n; i++) {
      const x = ox + step * i
      const y = oy + ch - (vals[i] / yMax) * ch
      ctx.beginPath()
      ctx.arc(x, y, 4, 0, 2 * Math.PI)
      ctx.fillStyle = '#007AFF'
      ctx.fill()
      ctx.fillStyle = '#FFFFFF'
      ctx.beginPath()
      ctx.arc(x, y, 2, 0, 2 * Math.PI)
      ctx.fill()
    }
  }

  private ceilNice(v: number): number {
    const mag = Math.pow(10, Math.floor(Math.log10(v)))
    return Math.ceil(v / mag) * mag
  }

  @Builder levelTag(r: HealthRecord) {
    if (this.type === 'blood_pressure') {
      if (r.value1 >= 140 || r.value2 >= 90) {
        Text('偏高').fontSize(10).fontColor($r('app.color.theme_danger')).padding({ left: 6, right: 6, top: 1, bottom: 1 }).margin({ left: 6 }).borderRadius(4).backgroundColor($r('app.color.bg_danger_light'))
      } else if (r.value1 >= 130 || r.value2 >= 85) {
        Text('偏高').fontSize(10).fontColor($r('app.color.theme_warning')).padding({ left: 6, right: 6, top: 1, bottom: 1 }).margin({ left: 6 }).borderRadius(4).backgroundColor($r('app.color.bg_warning_light'))
      }
    } else if (this.type === 'blood_sugar') {
      if (r.value1 >= 7.0) {
        Text('偏高').fontSize(10).fontColor($r('app.color.theme_danger')).padding({ left: 6, right: 6, top: 1, bottom: 1 }).margin({ left: 6 }).borderRadius(4).backgroundColor($r('app.color.bg_danger_light'))
      } else if (r.value1 >= 6.1) {
        Text('偏高').fontSize(10).fontColor($r('app.color.theme_warning')).padding({ left: 6, right: 6, top: 1, bottom: 1 }).margin({ left: 6 }).borderRadius(4).backgroundColor($r('app.color.bg_warning_light'))
      }
    }
  }

  private summary(r: HealthRecord): string {
    if (r.recordType === 'blood_pressure') return r.value1 + '/' + r.value2
    if (r.recordType === 'blood_sugar') return String(r.value1)
    return r.value1 + 'kg / ' + r.value2 + '%'
  }

  private shortTime(t: string): string {
    if (t && t.length >= 16) return t.substring(5, 16)
    return t || ''
  }

  private async load(): Promise<void> {
    try {
      const r = await RecordService.getList(this.mid, this.type, '', '', 1, 50)
      if (r.code === 200 && r.data && r.data.records) this.records = r.data.records
    } catch (err) {}
  }
}
