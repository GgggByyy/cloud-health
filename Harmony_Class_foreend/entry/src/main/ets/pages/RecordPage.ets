import { RecordService, MemberService } from '../services/ApiService'
import { FamilyMember } from '../models/FamilyMember'
import { HealthRecord } from '../models/HealthRecord'
import { validateBloodPressure, validateBloodSugar, validateBodyFat, ValidationResult } from '../common/ValidatorUtils'

@Entry
@Component
struct RecordPage {
  @State mid: number = 0; @State type: string = 'blood_pressure'
  @State label: string = '血压'; @State members: FamilyMember[] = []; @State mname: string = ''
  @State v1: string = ''; @State v2: string = ''; @State fasting: boolean = true
  @State note: string = ''; @State err: string = ''; @State loading: boolean = false
  @State dateText: string = ''; @State timeText: string = ''

  aboutToAppear(): void {
    const p = this.getUIContext().getRouter().getParams() as Record<string, Object>
    if (p) { if (p['memberId']) this.mid = Number(p['memberId']); if (p['type']) { this.type = p['type'] as string; if (this.type === 'blood_pressure') this.label = '血压'; if (this.type === 'blood_sugar') this.label = '血糖'; if (this.type === 'body_fat') this.label = '体脂' } }
    const now = new Date(); const pad = (n: number) => String(n).padStart(2, '0')
    this.dateText = now.getFullYear() + '-' + pad(now.getMonth() + 1) + '-' + pad(now.getDate())
    this.timeText = pad(now.getHours()) + ':' + pad(now.getMinutes())
    this.loadMembers()
  }

  build() {
    Column() {
      Row() {
        SymbolGlyph($r('sys.symbol.chevron_left')).fontSize(22).fontColor(['#007AFF']).onClick(() => { this.getUIContext().getRouter().back() })
        Blank(); Text('录入' + this.label).fontSize(19).fontWeight(FontWeight.Medium); Blank()
        Text('').width(32)
      }.width('100%').padding(16).margin({ top: 24 })

      if (this.members.length > 0 && this.mid === 0) {
        Row({ space: 8 }) {
          ForEach(this.members, (m: FamilyMember) => {
            Text(m.name).fontSize(13).fontColor(this.mid === m.memberId ? Color.White : '#666666')
              .padding({ left: 12, right: 12, top: 6, bottom: 6 }).borderRadius(16)
              .backgroundColor(this.mid === m.memberId ? '#1890FF' : '#E8E8E8')
              .onClick(() => { this.mid = m.memberId; this.mname = m.name })
          }, (m: FamilyMember) => String(m.memberId))
        }.margin({ top: 16, bottom: 8 })
      }

      if (this.mid > 0) { Text('为 ' + this.mname + ' 录入').fontSize(14).fontColor('#999999').margin({ top: 8, bottom: 8 }) }

      Row({ space: 12 }) {
        Row() {
          SymbolGlyph($r('sys.symbol.calendar')).fontSize(16).fontColor(['#007AFF']).margin({ right: 6 })
          Text(this.dateText).fontSize(14).fontColor('#333333')
        }.padding({ left: 12, right: 12, top: 10, bottom: 10 }).borderRadius(8).backgroundColor(Color.White)
        .onClick(() => { this.showDatePicker() })
        Row() {
          SymbolGlyph($r('sys.symbol.clock')).fontSize(16).fontColor(['#007AFF']).margin({ right: 6 })
          Text(this.timeText).fontSize(14).fontColor('#333333')
        }.padding({ left: 12, right: 12, top: 10, bottom: 10 }).borderRadius(8).backgroundColor(Color.White)
        .onClick(() => { this.showTimePicker() })
      }.margin({ bottom: 16 })

      Column({ space: 14 }) {
        if (this.type === 'blood_pressure') {
          TextInput({ placeholder: '收缩压(高压) mmHg', text: this.v1 }).type(InputType.Number).onChange((v: string) => { this.v1 = v }).height(48).borderRadius(8).backgroundColor(Color.White)
          TextInput({ placeholder: '舒张压(低压) mmHg', text: this.v2 }).type(InputType.Number).onChange((v: string) => { this.v2 = v }).height(48).borderRadius(8).backgroundColor(Color.White)
        }
        if (this.type === 'blood_sugar') {
          Row({ space: 10 }) {
            Text('空腹').fontSize(14).fontColor(this.fasting ? Color.White : '#666666').padding({ left: 20, right: 20, top: 6, bottom: 6 }).borderRadius(16).backgroundColor(this.fasting ? '#1890FF' : '#E8E8E8').onClick(() => { this.fasting = true })
            Text('餐后').fontSize(14).fontColor(!this.fasting ? Color.White : '#666666').padding({ left: 20, right: 20, top: 6, bottom: 6 }).borderRadius(16).backgroundColor(!this.fasting ? '#1890FF' : '#E8E8E8').onClick(() => { this.fasting = false })
          }
          TextInput({ placeholder: '血糖值 mmol/L', text: this.v1 }).type(InputType.Number).onChange((v: string) => { this.v1 = v }).height(48).borderRadius(8).backgroundColor(Color.White)
        }
        if (this.type === 'body_fat') {
          TextInput({ placeholder: '体重(kg)', text: this.v1 }).type(InputType.Number).onChange((v: string) => { this.v1 = v }).height(48).borderRadius(8).backgroundColor(Color.White)
          TextInput({ placeholder: '体脂率(%)', text: this.v2 }).type(InputType.Number).onChange((v: string) => { this.v2 = v }).height(48).borderRadius(8).backgroundColor(Color.White)
        }
        TextInput({ placeholder: '备注(可选)', text: this.note }).onChange((v: string) => { this.note = v }).height(48).borderRadius(8).backgroundColor(Color.White).margin({ top: 16 })
        if (this.err) { Text(this.err).fontSize(13).fontColor('#FF4D4F') }
        Button(this.loading ? '保存中...' : '保存').width('100%').height(48).fontSize(16).fontColor(Color.White).backgroundColor('#1890FF').borderRadius(8).enabled(!this.loading).onClick(() => { this.save() })
      }.width('100%')
    }.width('100%').height('100%').backgroundColor('#F5F5F5').padding({ left: 16, right: 16 })
  }

  private async save(): Promise<void> {
    const v = this.validate(); if (!v.isValid) { this.err = v.message; return }
    if (this.mid === 0) { this.err = '请选择家庭成员'; return }
    this.loading = true; this.err = ''
    try {
      const r = new HealthRecord(); r.memberId = this.mid; r.recordType = this.type
      r.recordTime = this.dateText + ' ' + this.timeText
      r.value1 = Number(this.v1); r.value2 = Number(this.v2); r.note = this.note
      const resp = await RecordService.add(r)
      if (resp.code === 200) { this.showMsg('保存成功'); setTimeout(() => { this.getUIContext().getRouter().back() }, 800) }
      else { this.err = resp.message || '保存失败' }
    } catch (err) { this.err = '网络错误' }
    finally { this.loading = false }
  }

  private validate(): ValidationResult {
    const n1 = Number(this.v1); const n2 = Number(this.v2)
    if (this.type === 'blood_pressure') return validateBloodPressure(n1, n2)
    if (this.type === 'blood_sugar') return validateBloodSugar(n1, this.fasting)
    if (this.type === 'body_fat') return validateBodyFat(n1, n2)
    return ValidationResult.success()
  }

  private async loadMembers(): Promise<void> {
    try { const r = await MemberService.getList(); if (r.code === 200 && r.data) { this.members = r.data; for (let i = 0; i < this.members.length; i++) { if (this.members[i].memberId === this.mid) { this.mname = this.members[i].name } } } } catch (err) {}
  }
  private showMsg(m: string): void { this.getUIContext().getPromptAction().showToast({ message: m, duration: 2000 }) }

  private showDatePicker(): void {
    this.getUIContext().showDatePickerDialog({
      start: new Date('2020-1-1'),
      end: new Date('2030-12-31'),
      selected: new Date(),
      onDateAccept: (value: Date) => {
        const pad = (n: number) => String(n).padStart(2, '0')
        this.dateText = value.getFullYear() + '-' + pad(value.getMonth() + 1) + '-' + pad(value.getDate())
      }
    })
  }

  private showTimePicker(): void {
    this.getUIContext().showTimePickerDialog({
      selected: new Date(),
      onAccept: (value: TimePickerResult) => {
        const pad = (n: number) => String(n).padStart(2, '0')
        this.timeText = pad(value.hour ?? 0) + ':' + pad(value.minute ?? 0)
      }
    })
  }
}
