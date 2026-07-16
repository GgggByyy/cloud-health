import { router } from '@kit.ArkUI'
import { MemberService, RecordService, AlertService } from '../services/ApiService'
import { FamilyMember } from '../models/FamilyMember'
import { HealthRecord } from '../models/HealthRecord'

@Entry
@Component
struct HomePage {
  @StorageLink('currentColorMode') colorMode: number = 0
  @State tab: number = 0
  @State members: FamilyMember[] = []
  @State sel: number = 0
  @State records: HealthRecord[] = []
  @State alertBadge: number = 0

  aboutToAppear(): void { this.loadAll() }

  build() {
    Tabs({ barPosition: BarPosition.End, index: this.tab }) {
      TabContent() { this.dashboard() }.tabBar(this.tabBar($r('sys.symbol.house'), '首页', 0))
      TabContent() { this.entryTab() }.tabBar(this.tabBar($r('sys.symbol.plus_circle'), '录入', 1))
      TabContent() { this.memberTab() }.tabBar(this.tabBar($r('sys.symbol.person_2'), '家人', 2))
      TabContent() { Column().width('100%').height('100%').backgroundColor('#F5F5F5') }
        .tabBar(this.tabBar($r('sys.symbol.person'), this.alertBadge > 0 ? '●' : '我的', 3))
    }.onChange((idx: number) => {
      this.tab = idx
      if (idx === 0) this.loadAll()
      if (idx === 3) router.pushUrl({ url: 'pages/ProfilePage' })
    })
  }

  @Builder tabBar(icon: Resource, label: string, idx: number) {
    Column() {
      SymbolGlyph(icon).fontSize(24)
        .fontColor([this.tab === idx ? '#007AFF' : '#8E8E93'])
      Text(label).fontSize(10).fontColor(this.tab === idx ? '#007AFF' : '#8E8E93')
    }
  }

  @Builder dashboard() {
    Column() {
      Text('家庭健康管家').fontSize(26).fontWeight(FontWeight.Bold).fontColor('#007AFF').margin({ top: 40, bottom: 16 })
      if (this.members.length > 0) {
        Row({ space: 10 }) {
          ForEach(this.members, (m: FamilyMember) => {
            Text(m.name).fontSize(14).fontWeight(this.sel === m.memberId ? FontWeight.Medium : FontWeight.Normal)
              .fontColor(this.sel === m.memberId ? Color.White : '#333333')
              .padding({ left: 16, right: 16, top: 8, bottom: 8 }).borderRadius(20)
              .backgroundColor(this.sel === m.memberId ? '#007AFF' : '#E8E8E8')
              .onClick(() => { this.sel = m.memberId; this.loadRecords() })
          }, (m: FamilyMember) => String(m.memberId))
        }.margin({ bottom: 20 })
      }
      if (this.sel > 0) {
        Column({ space: 12 }) {
          this.healthCard('血压', 'blood_pressure', 'mmHg')
          this.healthCard('血糖', 'blood_sugar', 'mmol/L')
          this.healthCard('体脂', 'body_fat', '')
        }
      } else {
        Text(this.members.length === 0 ? '请先添加家庭成员' : '请选择成员').fontSize(14).fontColor('#999999').margin({ top: 60 })
      }
    }.width('100%').height('100%').backgroundColor('#F5F5F5').padding({ left: 16, right: 16 })
  }

  @Builder healthCard(label: string, type: string, unit: string) {
    Row() {
      Column() {
        Text(label).fontSize(13).fontColor('#8E8E93')
        Text(this.latestValue(type)).fontSize(24).fontWeight(FontWeight.Bold).fontColor(this.alertColor(type)).margin({ top: 4 })
        if (unit) Text(unit).fontSize(11).fontColor('#8E8E93')
      }.alignItems(HorizontalAlign.Start)
      Blank()
      SymbolGlyph($r('sys.symbol.chevron_right')).fontSize(16).fontColor(['#C7C7CC'])
    }.width('100%').padding(16).borderRadius(12).backgroundColor(Color.White)
    .shadow({ radius: 4, color: '#1A000000', offsetY: 2 })
    .onClick(() => { router.pushUrl({ url: 'pages/DataDetailPage?memberId=' + this.sel + '&type=' + type }) })
  }

  private latestValue(type: string): string {
    const r = this.latest(type); if (!r || r.recordId === 0) return '--'
    if (type === 'blood_pressure') return r.value1 + '/' + r.value2
    if (type === 'body_fat') return r.value1 + 'kg'
    return String(r.value1)
  }
  private alertColor(type: string): string {
    const r = this.latest(type); if (!r || r.recordId === 0) return '#8E8E93'
    if (type === 'blood_pressure') return r.value1 >= 140 || r.value2 >= 90 ? '#FF3B30' : r.value1 >= 130 || r.value2 >= 85 ? '#FF9500' : '#34C759'
    if (type === 'blood_sugar') return r.value1 >= 7.0 ? '#FF3B30' : r.value1 >= 6.1 ? '#FF9500' : '#34C759'
    return '#007AFF'
  }
  private latest(type: string): HealthRecord | null {
    for (let i = this.records.length - 1; i >= 0; i--) { if (this.records[i].recordType === type) return this.records[i] }
    return null
  }

  @Builder entryTab() {
    Column() {
      Text('数据录入').fontSize(26).fontWeight(FontWeight.Bold).fontColor('#007AFF').margin({ top: 40, bottom: 20 })
      if (this.members.length > 0) {
        Row({ space: 10 }) {
          ForEach(this.members, (m: FamilyMember) => {
            Text(m.name).fontSize(14).fontWeight(this.sel === m.memberId ? FontWeight.Medium : FontWeight.Normal)
              .fontColor(this.sel === m.memberId ? Color.White : '#333333')
              .padding({ left: 16, right: 16, top: 8, bottom: 8 }).borderRadius(20)
              .backgroundColor(this.sel === m.memberId ? '#007AFF' : '#E8E8E8')
              .onClick(() => { this.sel = m.memberId })
          }, (m: FamilyMember) => String(m.memberId))
        }.margin({ bottom: 24 })
        Row({ space: 12 }) {
          this.typeBtn('血压', 'blood_pressure')
          this.typeBtn('血糖', 'blood_sugar')
          this.typeBtn('体脂', 'body_fat')
        }
      } else { Text('请先添加家庭成员').fontSize(14).fontColor('#FF3B30').margin({ top: 40 }) }
    }.width('100%').height('100%').backgroundColor('#F5F5F5').padding({ left: 16, right: 16 })
  }

  @Builder typeBtn(label: string, type: string) {
    Button(label).fontSize(16).fontColor(Color.White).backgroundColor('#007AFF').borderRadius(12).height(60).layoutWeight(1)
      .onClick(() => { router.pushUrl({ url: 'pages/RecordPage?memberId=' + this.sel + '&type=' + type }) })
  }

  @Builder memberTab() {
    Column() {
      Text('家庭成员').fontSize(26).fontWeight(FontWeight.Bold).fontColor('#007AFF').margin({ top: 40, bottom: 16 })
      List({ space: 10 }) {
        ForEach(this.members, (m: FamilyMember) => {
          ListItem() {
            Row() {
              Column() {
                Text(m.name).fontSize(16).fontWeight(FontWeight.Medium).fontColor('#333333')
                if (m.relation) Text(m.relation).fontSize(12).fontColor('#8E8E93').margin({ top: 2 })
              }.alignItems(HorizontalAlign.Start)
              Blank()
              Text(m.age + '岁').fontSize(14).fontColor('#8E8E93')
              SymbolGlyph($r('sys.symbol.chevron_right')).fontSize(14).fontColor(['#C7C7CC']).margin({ left: 4 })
            }.width('100%').padding(16).borderRadius(12).backgroundColor(Color.White)
            .shadow({ radius: 2, color: '#0A000000', offsetY: 1 })
            .onClick(() => { this.sel = m.memberId; this.tab = 0 })
          }
        }, (m: FamilyMember) => String(m.memberId))
      }.layoutWeight(1)
    }.width('100%').height('100%').backgroundColor('#F5F5F5').padding({ left: 16, right: 16 })
  }

  private async loadAll(): Promise<void> {
    try { const r = await MemberService.getList(); if (r.isSuccess() && r.data) { this.members = r.data; if (this.members.length > 0 && this.sel === 0) { this.sel = this.members[0].memberId; this.loadRecords() } } } catch (err) {}
    try { const a = await AlertService.getUnreadCount(); if (a.isSuccess() && a.data !== null) this.alertBadge = a.data } catch (err) {}
  }
  private async loadRecords(): Promise<void> {
    try { const r = await RecordService.getList(this.sel, '', '', '', 1, 30); if (r.isSuccess() && r.data) this.records = r.data.records } catch (err) {}
  }
}
