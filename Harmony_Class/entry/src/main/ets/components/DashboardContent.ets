import { FamilyMember } from '../models/FamilyMember'
import { HealthRecord } from '../models/HealthRecord'
import { isDarkMode } from '../common/ColorUtils'

@Component
export struct DashboardContent {
  @Link sel: number
  @Prop members: FamilyMember[] = []
  @Prop records: HealthRecord[] = []
  @Prop sharedPermissionMap: Map<number, string> = new Map()
  onSelectMember?: (id: number) => void
  onNavDetail?: (memberId: number, type: string) => void

  private isShared(memberId: number): boolean {
    return this.sharedPermissionMap.has(memberId)
  }

  private permLabel(memberId: number): string {
    const perm = this.sharedPermissionMap.get(memberId)
    if (perm === 'edit') return '可编辑'
    if (perm === 'read') return '只读'
    return ''
  }

  private latest(type: string): HealthRecord | null {
    for (let i = this.records.length - 1; i >= 0; i--) { if (this.records[i].recordType === type) return this.records[i] }
    return null
  }
  private bpSystolic(): number { const r = this.latest('blood_pressure'); return r ? r.value1 : 0 }
  private bpDiastolic(): number { const r = this.latest('blood_pressure'); return r ? r.value2 : 0 }
  private sugarValue(): number { const r = this.latest('blood_sugar'); return r ? r.value1 : 0 }
  private fatValue(): number { const r = this.latest('body_fat'); return r ? r.value1 : 0 }
  private fatRate(): number { const r = this.latest('body_fat'); return r ? r.value2 : 0 }

  private bpColor(): string {
    const s = this.bpSystolic(); const d = this.bpDiastolic()
    if (s === 0 && d === 0) return isDarkMode() ? '#B0B0B0' : '#8E8E93'
    return s >= 140 || d >= 90 ? (isDarkMode() ? '#FF453A' : '#FF3B30') : s >= 130 || d >= 85 ? (isDarkMode() ? '#FFD60A' : '#FF9500') : (isDarkMode() ? '#30D158' : '#34C759')
  }
  private sugarColor(): string {
    const v = this.sugarValue(); if (v === 0) return isDarkMode() ? '#B0B0B0' : '#8E8E93'
    return v >= 7.0 ? (isDarkMode() ? '#FF453A' : '#FF3B30') : v >= 6.1 ? (isDarkMode() ? '#FFD60A' : '#FF9500') : (isDarkMode() ? '#30D158' : '#34C759')
  }
  private fatColor(): string { const v = this.fatValue(); return v > 0 ? (isDarkMode() ? '#0A84FF' : '#007AFF') : (isDarkMode() ? '#B0B0B0' : '#8E8E93') }

  @Builder memberPage(m: FamilyMember) {
    Column() {
      Row() {
        Text(m.name).fontSize(20).fontWeight(FontWeight.Bold).fontColor($r('app.color.text_primary'))
        if (this.isShared(m.memberId)) {
          Text('共享·' + this.permLabel(m.memberId)).fontSize(11).fontColor($r('app.color.text_on_primary'))
            .backgroundColor($r('app.color.theme_primary')).borderRadius(8)
            .padding({ left: 6, right: 6, top: 2, bottom: 2 }).margin({ left: 8 })
        }
      }.margin({ bottom: 20 })
      if (m.relation) Text(m.relation + (m.age !== null ? ' · ' + m.age + '岁' : '')).fontSize(13).fontColor($r('app.color.text_tertiary')).margin({ bottom: 16 })

      Column() {
        Text('血压').fontSize(13).fontColor($r('app.color.text_tertiary')).margin({ bottom: 8 })
        Row({ space: 16 }) {
          Gauge({ value: this.bpSystolic(), min: 60, max: 250 })
            .startAngle(210).endAngle(150)
            .colors([[this.bpColor(), 1]])
            .width(100).height(60)
          Column() {
            Text(this.bpSystolic() > 0 ? String(this.bpSystolic()) : '--').fontSize(28).fontWeight(FontWeight.Bold).fontColor(this.bpColor())
            Text('收缩压').fontSize(11).fontColor($r('app.color.text_tertiary'))
          }.alignItems(HorizontalAlign.Center)
          Column() {
            Text(this.bpDiastolic() > 0 ? String(this.bpDiastolic()) : '--').fontSize(28).fontWeight(FontWeight.Bold).fontColor(this.bpColor())
            Text('舒张压').fontSize(11).fontColor($r('app.color.text_tertiary'))
          }.alignItems(HorizontalAlign.Center)
        }
      }
      .width('100%').padding(16).borderRadius(12).backgroundColor($r('app.color.bg_card'))
      .shadow({ radius: 4, color: '#1A000000', offsetY: 2 })
      .margin({ bottom: 12 })
      .onClick(() => { if (this.onNavDetail) this.onNavDetail(m.memberId, 'blood_pressure') })

      Column() {
        Text('血糖').fontSize(13).fontColor($r('app.color.text_tertiary')).margin({ bottom: 8 })
        Row() {
          DataPanel({ type: DataPanelType.Circle, values: [this.sugarValue()], max: 35 })
            .width(80).height(80)
          Column() {
            Text(this.sugarValue() > 0 ? String(this.sugarValue()) : '--').fontSize(28).fontWeight(FontWeight.Bold).fontColor(this.sugarColor())
            Text('mmol/L').fontSize(11).fontColor($r('app.color.text_tertiary'))
          }.margin({ left: 16 }).alignItems(HorizontalAlign.Start)
          Blank()
          SymbolGlyph($r('sys.symbol.chevron_right')).fontSize(16).fontColor([$r('app.color.icon_tertiary')])
        }.width('100%')
      }
      .width('100%').padding(16).borderRadius(12).backgroundColor($r('app.color.bg_card'))
      .shadow({ radius: 4, color: '#1A000000', offsetY: 2 })
      .margin({ bottom: 12 })
      .onClick(() => { if (this.onNavDetail) this.onNavDetail(m.memberId, 'blood_sugar') })

      Column() {
        Text('体脂').fontSize(13).fontColor($r('app.color.text_tertiary')).margin({ bottom: 8 })
        Row() {
          Progress({ value: this.fatRate(), total: 60, type: ProgressType.Ring })
            .width(80).height(80)
            .color(this.fatColor())
          Column() {
            Text(this.fatValue() > 0 ? this.fatValue().toString() + 'kg' : '--').fontSize(20).fontWeight(FontWeight.Bold).fontColor(this.fatColor())
            Text('体脂率 ' + (this.fatRate() > 0 ? this.fatRate().toString() + '%' : '--')).fontSize(13).fontColor($r('app.color.text_tertiary')).margin({ top: 2 })
          }.margin({ left: 16 }).alignItems(HorizontalAlign.Start)
          Blank()
          SymbolGlyph($r('sys.symbol.chevron_right')).fontSize(16).fontColor([$r('app.color.icon_tertiary')])
        }.width('100%')
      }
      .width('100%').padding(16).borderRadius(12).backgroundColor($r('app.color.bg_card'))
      .shadow({ radius: 4, color: '#1A000000', offsetY: 2 })
      .margin({ bottom: 12 })
      .onClick(() => { if (this.onNavDetail) this.onNavDetail(m.memberId, 'body_fat') })
    }
    .width('100%').padding({ left: 16, right: 16 })
  }

  build() {
    Column() {
      Row() {
        Text('家庭健康管家').fontSize(26).fontWeight(FontWeight.Bold).fontColor($r('app.color.text_primary'))
        Blank()
      }
      .width('100%').height(112)
      .padding({ left: 20, right: 20, top: 48, bottom: 16 })
      .backgroundColor('rgba(242,242,242,0.85)')
      .backgroundBlurStyle(BlurStyle.Regular)
      .borderWidth({ bottom: 0.5 })
      .borderColor($r('app.color.border_light'))

      if (this.members.length === 0) {
        Text('请先添加家庭成员').fontSize(14).fontColor($r('app.color.text_secondary')).margin({ top: 60 })
      } else {
        Swiper() {
          ForEach(this.members, (m: FamilyMember) => {
            Scroll() {
              this.memberPage(m)
            }
          }, (m: FamilyMember) => String(m.memberId))
        }
        .indicator(Indicator.dot().bottom(8))
        .loop(false)
        .onChange((idx: number) => {
          if (idx < this.members.length) {
            this.sel = this.members[idx].memberId
            if (this.onSelectMember) this.onSelectMember(this.members[idx].memberId)
          }
        })
        .layoutWeight(1)
      }
    }
    .width('100%').height('100%').backgroundColor($r('app.color.bg_page'))
  }
}
