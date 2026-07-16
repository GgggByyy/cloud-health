import { promptAction } from '@kit.ArkUI'
import { RecordService, MemberService } from '../services/ApiService'
import { FamilyMember } from '../models/FamilyMember'
import { HealthRecord } from '../models/HealthRecord'
import { validateBloodPressure, validateBloodSugar, validateBodyFat, ValidationResult } from '../common/ValidatorUtils'

/**
 * 数据录入页
 * 路由参数：memberId, type (blood_pressure / blood_sugar / body_fat)
 */
@Entry
@Component
struct RecordPage {
  @State memberId: number = 0
  @State recordType: string = 'blood_pressure'
  @State typeLabel: string = '血压'
  @State members: FamilyMember[] = []
  @State selectedName: string = ''

  @State systolic: string = ''
  @State diastolic: string = ''
  @State sugarValue: string = ''
  @State isFasting: boolean = true
  @State weight: string = ''
  @State fatRate: string = ''

  @State recordTime: string = ''
  @State note: string = ''
  @State loading: boolean = false
  @State errorMsg: string = ''

  aboutToAppear(): void {
    const params = this.getUIContext().getRouter().getParams() as Record<string, Object>
    if (params) {
      if (params['memberId']) {
        this.memberId = Number(params['memberId'])
      }
      if (params['type']) {
        this.recordType = params['type'] as string
        this.updateTypeLabel()
      }
    }
    const now = new Date()
    const mm = String(now.getMonth() + 1).padStart(2, '0')
    const dd = String(now.getDate()).padStart(2, '0')
    const hh = String(now.getHours()).padStart(2, '0')
    const mi = String(now.getMinutes()).padStart(2, '0')
    this.recordTime = now.getFullYear() + '-' + mm + '-' + dd + ' ' + hh + ':' + mi

    this.loadMembers()
  }

  private updateTypeLabel(): void {
    if (this.recordType === 'blood_pressure') this.typeLabel = '血压'
    if (this.recordType === 'blood_sugar') this.typeLabel = '血糖'
    if (this.recordType === 'body_fat') this.typeLabel = '体脂'
  }

  private getMemberName(): string {
    for (let i = 0; i < this.members.length; i++) {
      if (this.members[i].memberId === this.memberId) {
        return this.members[i].name
      }
    }
    return ''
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
        Text('录入' + this.typeLabel)
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
        Blank()
        Text('')
          .width(60)
      }
      .width('100%')
      .padding(16)
      .margin({ top: 24 })

      if (this.members.length > 0 && this.memberId === 0) {
        this.buildMemberSelector()
      }

      if (this.memberId > 0) {
        Text('为 ' + this.getMemberName() + ' 录入')
          .fontSize(14)
          .fontColor('#999999')
          .margin({ top: 8, bottom: 20 })
      }

      if (this.recordType === 'blood_pressure') {
        this.buildBloodPressureForm()
      }
      if (this.recordType === 'blood_sugar') {
        this.buildBloodSugarForm()
      }
      if (this.recordType === 'body_fat') {
        this.buildBodyFatForm()
      }

      if (this.memberId > 0) {
        this.buildSubmitArea()
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
    .padding({ left: 16, right: 16 })
  }

  @Builder
  buildMemberSelector() {
    Row({ space: 8 }) {
      ForEach(this.members, (item: FamilyMember) => {
        Text(item.name)
          .fontSize(13)
          .padding({ left: 12, right: 12, top: 6, bottom: 6 })
          .borderRadius(16)
          .fontColor(this.memberId === item.memberId ? Color.White : '#666666')
          .backgroundColor(this.memberId === item.memberId ? '#1890FF' : '#E8E8E8')
          .onClick(() => {
            this.memberId = item.memberId
          })
      }, (item: FamilyMember) => String(item.memberId))
    }
    .margin({ top: 16, bottom: 8 })
  }

  @Builder
  buildBloodPressureForm() {
    Column({ space: 16 }) {
      TextInput({ placeholder: '收缩压（高压）mmHg', text: this.systolic })
        .type(InputType.Number)
        .onChange((value: string) => { this.systolic = value })
        .height(48)
        .borderRadius(8)
        .backgroundColor(Color.White)

      TextInput({ placeholder: '舒张压（低压）mmHg', text: this.diastolic })
        .type(InputType.Number)
        .onChange((value: string) => { this.diastolic = value })
        .height(48)
        .borderRadius(8)
        .backgroundColor(Color.White)

      Text('正常范围：收缩压 <130，舒张压 <85')
        .fontSize(12)
        .fontColor('#999999')
    }
    .width('100%')
  }

  @Builder
  buildBloodSugarForm() {
    Column({ space: 16 }) {
      Row({ space: 12 }) {
        Text('空腹')
          .fontSize(14)
          .fontColor(this.isFasting ? Color.White : '#666666')
          .padding({ left: 20, right: 20, top: 8, bottom: 8 })
          .borderRadius(16)
          .backgroundColor(this.isFasting ? '#1890FF' : '#E8E8E8')
          .onClick(() => { this.isFasting = true })

        Text('餐后')
          .fontSize(14)
          .fontColor(!this.isFasting ? Color.White : '#666666')
          .padding({ left: 20, right: 20, top: 8, bottom: 8 })
          .borderRadius(16)
          .backgroundColor(!this.isFasting ? '#1890FF' : '#E8E8E8')
          .onClick(() => { this.isFasting = false })
      }

      TextInput({ placeholder: '血糖值 mmol/L', text: this.sugarValue })
        .type(InputType.Number)
        .onChange((value: string) => { this.sugarValue = value })
        .height(48)
        .borderRadius(8)
        .backgroundColor(Color.White)

      Text(this.isFasting ? '空腹正常值：<6.1 mmol/L' : '餐后正常值：<7.8 mmol/L')
        .fontSize(12)
        .fontColor('#999999')
    }
    .width('100%')
  }

  @Builder
  buildBodyFatForm() {
    Column({ space: 16 }) {
      TextInput({ placeholder: '体重（kg）', text: this.weight })
        .type(InputType.Number)
        .onChange((value: string) => { this.weight = value })
        .height(48)
        .borderRadius(8)
        .backgroundColor(Color.White)

      TextInput({ placeholder: '体脂率（%）', text: this.fatRate })
        .type(InputType.Number)
        .onChange((value: string) => { this.fatRate = value })
        .height(48)
        .borderRadius(8)
        .backgroundColor(Color.White)

      Text('正常体脂率：男性10-20%，女性18-28%')
        .fontSize(12)
        .fontColor('#999999')
    }
    .width('100%')
  }

  @Builder
  buildSubmitArea() {
    Column({ space: 12 }) {
      TextInput({ placeholder: '备注（可选）', text: this.note })
        .onChange((value: string) => { this.note = value })
        .height(48)
        .borderRadius(8)
        .backgroundColor(Color.White)
        .margin({ top: 30 })

      if (this.errorMsg) {
        Text(this.errorMsg)
          .fontSize(13)
          .fontColor('#FF4D4F')
      }

      Button(this.loading ? '保存中...' : '保 存')
        .width('100%')
        .height(48)
        .fontSize(16)
        .fontColor(Color.White)
        .backgroundColor('#1890FF')
        .borderRadius(8)
        .enabled(!this.loading)
        .onClick(() => {
          this.handleSave()
        })
    }
    .width('100%')
  }

  private async handleSave(): Promise<void> {
    const validation = this.validateData()
    if (!validation.isValid) {
      this.errorMsg = validation.message
      return
    }

    if (this.memberId === 0) {
      this.errorMsg = '请先选择家庭成员'
      return
    }

    this.loading = true
    this.errorMsg = ''

    try {
      const record = new HealthRecord()
      record.memberId = this.memberId
      record.recordType = this.recordType
      record.recordTime = this.recordTime
      record.note = this.note

      if (this.recordType === 'blood_pressure') {
        record.value1 = Number(this.systolic)
        record.value2 = Number(this.diastolic)
      }
      if (this.recordType === 'blood_sugar') {
        record.value1 = Number(this.sugarValue)
        record.value2 = 0
      }
      if (this.recordType === 'body_fat') {
        record.value1 = Number(this.weight)
        record.value2 = Number(this.fatRate)
      }

      const response = await RecordService.add(record)
      if (response.isSuccess()) {
        this.showToast('保存成功')
        setTimeout(() => {
          this.getUIContext().getRouter().back()
        }, 800)
      } else {
        this.errorMsg = response.message || '保存失败'
      }
    } catch {
      this.errorMsg = '网络请求失败'
    } finally {
      this.loading = false
    }
  }

  private validateData(): ValidationResult {
    if (this.recordType === 'blood_pressure') {
      return validateBloodPressure(Number(this.systolic), Number(this.diastolic))
    }
    if (this.recordType === 'blood_sugar') {
      return validateBloodSugar(Number(this.sugarValue), this.isFasting)
    }
    if (this.recordType === 'body_fat') {
      return validateBodyFat(Number(this.weight), Number(this.fatRate))
    }
    return ValidationResult.success()
  }

  private async loadMembers(): Promise<void> {
    try {
      const response = await MemberService.getList()
      if (response.isSuccess() && response.data) {
        this.members = response.data
      }
    } catch {
      // 静默处理
    }
  }

  private showToast(message: string): void {
    this.getUIContext().getPromptAction().showToast({
      message: message,
      duration: 2000,
    })
  }
}
