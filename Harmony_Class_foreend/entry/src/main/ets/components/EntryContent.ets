import { FamilyMember } from '../models/FamilyMember'

@Component
export struct EntryContent {
  @Link sel: number
  @Prop members: FamilyMember[] = []
  @Prop sharedPermissionMap: Map<number, string> = new Map()
  onSelectMember?: (id: number) => void
  onNavRecord?: (memberId: number, type: string) => void

  private isReadOnly(memberId: number): boolean {
    const perm = this.sharedPermissionMap.get(memberId)
    return perm === 'read'
  }

  @Builder typeBtn(label: string, type: string) {
    Button(label).fontSize(16).fontColor($r('app.color.text_on_primary'))
      .backgroundColor($r('app.color.theme_primary')).borderRadius(12).height(60).layoutWeight(1)
      .enabled(!this.isReadOnly(this.sel))
      .opacity(this.isReadOnly(this.sel) ? 0.4 : 1)
      .onClick(() => {
        let mid = this.sel
        if (mid === 0 && this.members.length > 0) mid = this.members[0].memberId
        if (this.onNavRecord) this.onNavRecord(mid, type)
      })
  }

  build() {
    Column() {
      Row() {
        Text('数据录入').fontSize(26).fontWeight(FontWeight.Bold).fontColor($r('app.color.text_primary'))
        Blank()
      }
      .width('100%').height(112)
      .padding({ left: 20, right: 20, top: 48, bottom: 16 })
      .backgroundColor('rgba(242,242,242,0.85)')
      .backgroundBlurStyle(BlurStyle.Regular)
      .borderWidth({ bottom: 0.5 })
      .borderColor($r('app.color.border_light'))

      Scroll() {
        Column() {
          if (this.members.length > 0) {
            Row({ space: 10 }) {
              ForEach(this.members, (m: FamilyMember) => {
                Text(m.name).fontSize(14).fontWeight(this.sel === m.memberId ? FontWeight.Medium : FontWeight.Normal)
                  .fontColor(this.sel === m.memberId ? $r('app.color.text_on_primary') : $r('app.color.text_primary'))
                  .padding({ left: 16, right: 16, top: 8, bottom: 8 }).borderRadius(20)
                  .backgroundColor(this.sel === m.memberId ? $r('app.color.theme_primary') : $r('app.color.bg_unselected'))
                  .onClick(() => { this.sel = m.memberId; if (this.onSelectMember) this.onSelectMember(m.memberId) })
              }, (m: FamilyMember) => String(m.memberId))
            }.margin({ bottom: 24 })
            if (this.isReadOnly(this.sel)) {
              Text('该成员为只读共享，无法录入数据').fontSize(13).fontColor($r('app.color.theme_warning')).margin({ bottom: 12 })
            }
            Row({ space: 12 }) {
              this.typeBtn('血压', 'blood_pressure')
              this.typeBtn('血糖', 'blood_sugar')
              this.typeBtn('体脂', 'body_fat')
            }
          } else { Text('请先添加家庭成员').fontSize(14).fontColor($r('app.color.theme_danger')).margin({ top: 40 }) }
        }.padding({ left: 16, right: 16 })
      }
      .layoutWeight(1)
    }
    .width('100%').height('100%').backgroundColor($r('app.color.bg_page'))
  }
}
