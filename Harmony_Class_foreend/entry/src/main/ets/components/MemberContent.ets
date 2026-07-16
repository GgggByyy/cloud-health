import { FamilyMember } from '../models/FamilyMember'
import { MemberService } from '../services/ApiService'
import { validateNotEmpty } from '../common/ValidatorUtils'

@Component
export struct MemberContent {
  @Link sel: number
  @Prop members: FamilyMember[] = []
  @Prop sharedPermissionMap: Map<number, string> = new Map()
  onTabSwitch?: (tab: number) => void
  onRefresh?: () => void

  @State showAdd: boolean = false
  @State showEdit: boolean = false
  @State editMemberId: number = 0
  @State newName: string = ''
  @State newRelation: string = ''
  @State newAge: string = ''
  @State newGender: number = 0
  @State newChronic: string = ''
  @State isRefreshing: boolean = false
  @State err: string = ''

  private isShared(memberId: number): boolean {
    return this.sharedPermissionMap.has(memberId)
  }

  private permLabel(memberId: number): string {
    const perm = this.sharedPermissionMap.get(memberId)
    if (perm === 'edit') return '共享·可编辑'
    if (perm === 'read') return '共享·只读'
    return ''
  }

  build() {
    Column() {
      Row() {
        Text('家庭成员').fontSize(26).fontWeight(FontWeight.Bold).fontColor($r('app.color.text_primary'))
        Blank()
        Text('添加').fontSize(15).fontColor($r('app.color.theme_primary'))
          .onClick(() => {
            this.newName = ''; this.newRelation = ''; this.newAge = ''; this.newGender = 0; this.newChronic = ''; this.err = ''
            this.showAdd = true
          })
      }
      .width('100%').height(112)
      .padding({ left: 20, right: 20, top: 48, bottom: 16 })
      .backgroundColor('rgba(242,242,242,0.85)')
      .backgroundBlurStyle(BlurStyle.Regular)
      .borderWidth({ bottom: 0.5 })
      .borderColor($r('app.color.border_light'))

      if (this.showAdd) { this.memberForm('添加成员', () => { this.addMember() }) }
      if (this.showEdit) { this.memberForm('编辑成员', () => { this.updateMember() }) }

      Refresh({ refreshing: $$this.isRefreshing, builder: this.refreshBuilder() }) {
        List({ space: 10 }) {
          ForEach(this.members, (m: FamilyMember) => {
            ListItem() {
              Row() {
                Column() {
                  Row({ space: 4 }) {
                    Text(m.name).fontSize(16).fontWeight(FontWeight.Medium).fontColor($r('app.color.text_primary'))
                    if (this.isShared(m.memberId)) {
                      Text(this.permLabel(m.memberId)).fontSize(10).fontColor($r('app.color.text_on_primary'))
                        .backgroundColor($r('app.color.theme_primary')).borderRadius(6)
                        .padding({ left: 4, right: 4, top: 1, bottom: 1 })
                    }
                  }
                  Row({ space: 4 }) {
                    if (m.relation) Text(m.relation).fontSize(12).fontColor($r('app.color.text_tertiary'))
                    if (m.age !== null) Text(m.age + '岁').fontSize(12).fontColor($r('app.color.text_tertiary'))
                    if (m.chronicDisease) Text(m.chronicDisease).fontSize(12).fontColor($r('app.color.theme_warning'))
                  }.margin({ top: 2 })
                }.alignItems(HorizontalAlign.Start)
                Blank()
                if (!this.isShared(m.memberId)) {
                  SymbolGlyph($r('sys.symbol.chevron_right')).fontSize(14).fontColor([$r('app.color.icon_tertiary')]).margin({ left: 4 })
                  Text('删除').fontSize(12).fontColor($r('app.color.theme_danger')).margin({ left: 10 }).onClick(() => { this.confirmDelete(m) })
                }
              }.width('100%').padding(16).borderRadius(12).backgroundColor($r('app.color.bg_card'))
              .shadow({ radius: 2, color: '#0A000000', offsetY: 1 })
              .onClick(() => {
                if (this.isShared(m.memberId)) return
                this.openEdit(m)
              })
              .gesture(
                LongPressGesture().onAction(() => {
                  if (this.isShared(m.memberId)) return
                  this.confirmDelete(m)
                })
              )
            }
          }, (m: FamilyMember) => String(m.memberId))
        }.layoutWeight(1).padding({ left: 16, right: 16 }).margin({ top: 12 })
      }
      .onRefreshing(() => { if (this.onRefresh) this.onRefresh() })
      .layoutWeight(1)
    }.width('100%').height('100%').backgroundColor($r('app.color.bg_page'))
  }

  @Builder refreshBuilder() {
    Text('刷新中...').fontSize(14).fontColor($r('app.color.text_tertiary'))
  }

  @Builder memberForm(title: string, onSave: () => void) {
    Column() {
      Text(title).fontSize(16).fontWeight(FontWeight.Medium).fontColor($r('app.color.text_primary')).margin({ bottom: 12 })
      TextInput({ placeholder: '姓名', text: this.newName })
        .onChange((v: string) => { this.newName = v; this.err = '' })
        .height(44).borderRadius(8).backgroundColor($r('app.color.bg_card'))
      Row({ space: 12 }) {
        Text('性别').fontSize(14).fontColor($r('app.color.text_secondary')).width(48)
        Text('未知').fontSize(13).fontColor(this.newGender === 0 ? $r('app.color.text_on_primary') : $r('app.color.text_secondary'))
          .padding({ left: 14, right: 14, top: 6, bottom: 6 }).borderRadius(14)
          .backgroundColor(this.newGender === 0 ? $r('app.color.theme_primary') : $r('app.color.bg_unselected')).onClick(() => { this.newGender = 0 })
        Text('男').fontSize(13).fontColor(this.newGender === 1 ? $r('app.color.text_on_primary') : $r('app.color.text_secondary'))
          .padding({ left: 14, right: 14, top: 6, bottom: 6 }).borderRadius(14)
          .backgroundColor(this.newGender === 1 ? $r('app.color.theme_primary') : $r('app.color.bg_unselected')).onClick(() => { this.newGender = 1 })
        Text('女').fontSize(13).fontColor(this.newGender === 2 ? $r('app.color.text_on_primary') : $r('app.color.text_secondary'))
          .padding({ left: 14, right: 14, top: 6, bottom: 6 }).borderRadius(14)
          .backgroundColor(this.newGender === 2 ? $r('app.color.theme_primary') : $r('app.color.bg_unselected')).onClick(() => { this.newGender = 2 })
      }.margin({ top: 8 })
      TextInput({ placeholder: '关系(如:父亲/母亲/本人)', text: this.newRelation })
        .onChange((v: string) => { this.newRelation = v })
        .height(44).borderRadius(8).backgroundColor($r('app.color.bg_card')).margin({ top: 8 })
      TextInput({ placeholder: '年龄', text: this.newAge })
        .onChange((v: string) => { this.newAge = v })
        .type(InputType.Number)
        .height(44).borderRadius(8).backgroundColor($r('app.color.bg_card')).margin({ top: 8 })
      TextInput({ placeholder: '慢性病(可选)', text: this.newChronic })
        .onChange((v: string) => { this.newChronic = v })
        .height(44).borderRadius(8).backgroundColor($r('app.color.bg_card')).margin({ top: 8 })
      if (this.err) { Text(this.err).fontSize(13).fontColor($r('app.color.theme_danger')).margin({ top: 8 }) }
      Row({ space: 12 }) {
        Button('取消').fontSize(14).fontColor($r('app.color.text_tertiary')).backgroundColor($r('app.color.bg_unselected')).borderRadius(8).height(40).layoutWeight(1)
          .onClick(() => { this.showAdd = false; this.showEdit = false; this.err = '' })
        Button('保存').fontSize(14).fontColor($r('app.color.text_on_primary')).backgroundColor($r('app.color.theme_primary')).borderRadius(8).height(40).layoutWeight(1)
          .onClick(() => { onSave() })
      }.margin({ top: 12 })
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 12, bottom: 12 })
    .backgroundColor($r('app.color.bg_card'))
    .borderWidth({ bottom: 0.5 })
    .borderColor($r('app.color.border_light'))
  }

  private openEdit(m: FamilyMember): void {
    this.editMemberId = m.memberId; this.newName = m.name; this.newRelation = m.relation
    this.newAge = m.age !== null ? String(m.age) : ''; this.newGender = m.gender; this.newChronic = m.chronicDisease
    this.err = ''; this.showEdit = true
  }

  private confirmDelete(m: FamilyMember): void {
    this.getUIContext().showAlertDialog({
      title: '删除成员',
      message: '确定要删除 ' + m.name + ' 吗？相关健康数据将被保留。',
      primaryButton: { value: '删除', action: () => { MemberService.delete(m.memberId).then(() => { if (this.onRefresh) this.onRefresh() }) } },
      secondaryButton: { value: '取消', action: () => {} }
    })
  }

  private addMember(): void {
    if (!validateNotEmpty(this.newName, '姓名').isValid) { this.err = '请输入姓名'; return }
    const age: number | null = this.newAge ? parseInt(this.newAge) : null
    const m = new FamilyMember(0, 0, this.newName, this.newGender, age, this.newRelation, this.newChronic)
    MemberService.add(m).then((r) => {
      if (r.code === 200) { this.showAdd = false; this.showMsg('添加成功'); if (this.onRefresh) this.onRefresh() }
      else { this.err = r.message || '添加失败' }
    })
  }

  private updateMember(): void {
    if (!validateNotEmpty(this.newName, '姓名').isValid) { this.err = '请输入姓名'; return }
    const age: number | null = this.newAge ? parseInt(this.newAge) : null
    const m = new FamilyMember(this.editMemberId, 0, this.newName, this.newGender, age, this.newRelation, this.newChronic)
    MemberService.update(this.editMemberId, m).then((r) => {
      if (r.code === 200) { this.showEdit = false; this.showMsg('修改成功'); if (this.onRefresh) this.onRefresh() }
      else { this.err = r.message || '修改失败' }
    })
  }

  private showMsg(m: string): void {
    try { this.getUIContext().getPromptAction().showToast({ message: m, duration: 2000 }) } catch (err) {}
  }
}
