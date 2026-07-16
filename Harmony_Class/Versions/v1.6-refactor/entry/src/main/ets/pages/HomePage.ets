import { MemberService, RecordService, AlertService } from '../services/ApiService'
import { FamilyMember } from '../models/FamilyMember'
import { HealthRecord } from '../models/HealthRecord'

/**
 * 首页仪表盘 — 底部Tab导航
 */
@Entry
@Component
struct HomePage {
  @State currentTab: number = 0
  @State members: FamilyMember[] = []
  @State selectedMemberId: number = 0
  @State records: HealthRecord[] = []
  @State loading: boolean = false
  @State unreadAlertCount: number = 0

  aboutToAppear(): void {
    this.loadMembers()
    this.loadUnreadAlertCount()
  }

  build() {
    Tabs({ barPosition: BarPosition.End, index: this.currentTab }) {
      TabContent() {
        this.buildDashboard()
      }
      .tabBar('首页')

      TabContent() {
        this.buildRecordEntry()
      }
      .tabBar('录入')

      TabContent() {
        this.buildMemberList()
      }
      .tabBar('家人')

      TabContent() {
        this.buildProfileTab()
      }
      .tabBar(this.buildTabLabel('我的', this.unreadAlertCount))
    }
    .onChange((index: number) => {
      this.currentTab = index
      if (index === 0) {
        this.loadMembers()
        this.loadUnreadAlertCount()
      }
      if (index === 2) {
        this.loadMembers()
      }
      if (index === 3) {
        this.getUIContext().getRouter().replaceUrl({ url: 'pages/ProfilePage' })
      }
    })
    .width('100%')
    .height('100%')
  }

  // ==================== Tab 0: 首页仪表盘 ====================

  @Builder
  buildDashboard() {
    Column() {
      Text('家庭健康管家')
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor('#1890FF')
        .margin({ top: 40, bottom: 4 })

      Text('今日健康概览')
        .fontSize(14)
        .fontColor('#999999')
        .margin({ bottom: 16 })

      if (this.members.length > 0) {
        this.buildMemberSelector()
      }

      if (this.selectedMemberId > 0) {
        this.buildHealthCards()
      } else if (this.members.length === 0) {
        Column() {
          Text('暂无家庭成员')
            .fontSize(16)
            .fontColor('#999999')
            .margin({ top: 60 })
          Text('请先在"家人"页添加家庭成员')
            .fontSize(13)
            .fontColor('#999999')
            .margin({ top: 8 })
        }
      } else {
        Column() {
          Text('请选择一个家庭成员')
            .fontSize(16)
            .fontColor('#999999')
            .margin({ top: 60 })
        }
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
    .padding({ left: 16, right: 16 })
  }

  @Builder
  buildMemberSelector() {
    Row({ space: 12 }) {
      ForEach(this.members, (item: FamilyMember) => {
        Text(item.name)
          .fontSize(14)
          .fontWeight(this.selectedMemberId === item.memberId ? FontWeight.Bold : FontWeight.Normal)
          .fontColor(this.selectedMemberId === item.memberId ? Color.White : '#666666')
          .padding({ left: 16, right: 16, top: 8, bottom: 8 })
          .borderRadius(20)
          .backgroundColor(this.selectedMemberId === item.memberId ? '#1890FF' : '#E8E8E8')
          .onClick(() => {
            this.selectedMemberId = item.memberId
            this.loadHealthRecords(item.memberId)
          })
      }, (item: FamilyMember) => String(item.memberId))
    }
    .margin({ bottom: 20 })
  }

  @Builder
  buildHealthCards() {
    Column({ space: 12 }) {
      Text('最新健康数据')
        .fontSize(15)
        .fontWeight(FontWeight.Medium)
        .alignSelf(ItemAlign.Start)
        .margin({ bottom: 4 })

      this.buildHealthCard('血压', 'blood_pressure', 'mmHg')
      this.buildHealthCard('血糖', 'blood_sugar', 'mmol/L')
      this.buildHealthCard('体脂', 'body_fat', '')
    }
  }

  @Builder
  buildHealthCard(label: string, type: string, unit: string) {
    Row() {
      Column() {
        Text(label)
          .fontSize(14)
          .fontColor('#666666')
        Text(this.getRecordValue(type))
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.getAlertColor(type))
          .margin({ top: 4 })
        Text(unit)
          .fontSize(12)
          .fontColor('#999999')
      }
      .alignItems(HorizontalAlign.Start)

      Blank()

      Image($r('sys.media.ohos_ic_public_arrow_right'))
        .width(20)
        .height(20)
        .fillColor('#CCCCCC')
    }
    .width('100%')
    .padding(16)
    .borderRadius(12)
    .backgroundColor(Color.White)
    .onClick(() => {
      const url = 'pages/DataDetailPage?memberId=' + this.selectedMemberId + '&type=' + type
      this.getUIContext().getRouter().pushUrl({ url: url })
    })
  }

  private getRecordValue(type: string): string {
    const record = this.findLatestRecord(type)
    if (!record) return '--'
    let val = String(record.value1)
    if (type === 'blood_pressure' && record.value2 > 0) {
      val = record.value1 + '/' + record.value2
    }
    if (type === 'body_fat') {
      val = record.value1 + 'kg'
    }
    return val
  }

  private getAlertColor(type: string): string {
    const record = this.findLatestRecord(type)
    if (!record) return '#999999'
    if (type === 'blood_pressure') {
      if (record.value1 >= 140 || record.value2 >= 90) return '#FF4D4F'
      if (record.value1 >= 130 || record.value2 >= 85) return '#FAAD14'
      return '#52C41A'
    }
    if (type === 'blood_sugar') {
      if (record.value1 >= 7.0) return '#FF4D4F'
      if (record.value1 >= 6.1) return '#FAAD14'
      return '#52C41A'
    }
    return '#1890FF'
  }

  private findLatestRecord(type: string): HealthRecord {
    const filtered: HealthRecord[] = []
    for (let i = 0; i < this.records.length; i++) {
      if (this.records[i].recordType === type) {
        filtered.push(this.records[i])
      }
    }
    if (filtered.length > 0) {
      return filtered[filtered.length - 1]
    }
    return new HealthRecord()
  }

  // ==================== Tab 1: 数据录入 ====================

  @Builder
  buildRecordEntry() {
    Column() {
      Text('数据录入')
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor('#1890FF')
        .margin({ top: 40, bottom: 4 })

      Text('选择要录入的健康指标')
        .fontSize(14)
        .fontColor('#999999')
        .margin({ bottom: 30 })

      if (this.members.length === 0) {
        Text('请先在"家人"页添加成员')
          .fontSize(14)
          .fontColor('#FF4D4F')
          .margin({ top: 40 })
      }

      if (this.members.length > 0) {
        this.buildMemberSelector()

        Row({ space: 16 }) {
          this.buildTypeButton('血压', 'blood_pressure', '#1890FF')
          this.buildTypeButton('血糖', 'blood_sugar', '#52C41A')
          this.buildTypeButton('体脂', 'body_fat', '#FAAD14')
        }
        .margin({ top: 16 })
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
    .padding({ left: 16, right: 16 })
  }

  @Builder
  buildTypeButton(label: string, type: string, color: string) {
    Button(label)
      .fontSize(16)
      .fontColor(Color.White)
      .backgroundColor(color)
      .borderRadius(8)
      .height(60)
      .layoutWeight(1)
      .onClick(() => {
        let url = 'pages/RecordPage'
        if (this.selectedMemberId > 0) {
          url = url + '?memberId=' + this.selectedMemberId + '&type=' + type
        } else {
          url = url + '?type=' + type
        }
        this.getUIContext().getRouter().pushUrl({ url: url })
      })
  }

  // ==================== Tab 2: 家庭成员 ====================

  @Builder
  buildMemberList() {
    Column() {
      Text('家庭成员')
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor('#1890FF')
        .margin({ top: 40, bottom: 20 })

      List({ space: 12 }) {
        ForEach(this.members, (item: FamilyMember) => {
          ListItem() {
            Row() {
              Column() {
                Text(item.name)
                  .fontSize(16)
                  .fontWeight(FontWeight.Medium)
                Text(item.relation || '')
                  .fontSize(12)
                  .fontColor('#999999')
              }
              .alignItems(HorizontalAlign.Start)

              Blank()

              Text(item.age + '岁')
                .fontSize(13)
                .fontColor('#666666')
            }
            .width('100%')
            .padding(16)
            .borderRadius(12)
            .backgroundColor(Color.White)
            .onClick(() => {
              this.selectedMemberId = item.memberId
              this.currentTab = 0
            })
          }
        }, (item: FamilyMember) => String(item.memberId))
      }
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
    .padding({ left: 16, right: 16 })
  }

  // ==================== Tab 3: 个人中心 ====================

  @Builder
  buildProfileTab() {
    Column()
      .width('100%')
      .height('100%')
      .backgroundColor('#F5F5F5')
  }

  @Builder
  buildTabLabel(label: string, badge: number) {
    Row() {
      Text(label)
        .fontSize(12)
      if (badge > 0) {
        Text(String(badge))
          .fontSize(9)
          .fontColor(Color.White)
          .backgroundColor('#FF4D4F')
          .borderRadius(8)
          .width(16)
          .height(16)
          .textAlign(TextAlign.Center)
          .margin({ left: 2 })
      }
    }
  }

  // ==================== 数据加载 ====================

  private async loadMembers(): Promise<void> {
    try {
      const response = await MemberService.getList()
      if (response.isSuccess() && response.data) {
        this.members = response.data
        if (this.members.length > 0 && this.selectedMemberId === 0) {
          this.selectedMemberId = this.members[0].memberId
          this.loadHealthRecords(this.selectedMemberId)
        }
      }
    } catch (err) {
      // 静默处理
    }
  }

  private async loadHealthRecords(memberId: number): Promise<void> {
    try {
      const response = await RecordService.getList(memberId, '', '', '', 1, 30)
      if (response.isSuccess() && response.data) {
        this.records = response.data.records
      }
    } catch (err) {
      // 静默处理
    }
  }

  private async loadUnreadAlertCount(): Promise<void> {
    try {
      const response = await AlertService.getUnreadCount()
      if (response.isSuccess() && response.data !== null) {
        this.unreadAlertCount = response.data
      }
    } catch (err) {
      // 静默处理
    }
  }
}
