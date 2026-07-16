import { preferences } from '@kit.ArkData'
import { common } from '@kit.AbilityKit'
import { ShareInfo, ShareService, UserService, MemberService } from '../services/ApiService'
import { FamilyMember } from '../models/FamilyMember'
import { USER_INFO_KEY } from '../common/Constants'
import { validatePassword } from '../common/ValidatorUtils'

@Component
export struct SettingsContent {
  @Prop nickname: string = ''
  @Prop userGender: number = 0
  @Prop userAge: string = ''
  @Prop userHeight: string = ''
  @Prop myShared: ShareInfo[] = []
  @Prop sharedToMe: ShareInfo[] = []
  @State notifyOn: boolean = true
  @State showSheet: boolean = false
  @State sheetMode: number = 0
  @State editNickname: string = ''
  @State editGender: number = 0
  @State editAge: string = ''
  @State editHeight: string = ''
  @State shareTarget: string = ''
  @State shareMemberId: number = 0
  @State sharePermission: string = 'read'
  @State shareMembers: FamilyMember[] = []
  @State oldPwd: string = ''
  @State newPwd: string = ''
  @State confirmPwd: string = ''
  @State sheetErr: string = ''
  onLogout?: () => void
  onCancelShare?: (shareId: number) => void
  onRefreshUser?: () => void

  build() {
    Column() {
      Row() {
        Text('设置').fontSize(26).fontWeight(FontWeight.Bold).fontColor($r('app.color.text_primary'))
        Blank()
        Text('退出').fontSize(15).fontColor($r('app.color.theme_danger'))
          .onClick(() => { if (this.onLogout) this.onLogout() })
      }
      .width('100%').height(112)
      .padding({ left: 20, right: 20, top: 48, bottom: 16 })
      .backgroundColor('rgba(242,242,242,0.85)')
      .backgroundBlurStyle(BlurStyle.Regular)

      Scroll() {
        Column() {
          Row() {
            Column().width(48).height(48).borderRadius(24).backgroundColor($r('app.color.bg_info_light')).justifyContent(FlexAlign.Center)
            Column() {
              Text(this.nickname || '未登录').fontSize(17).fontWeight(FontWeight.Medium).fontColor($r('app.color.text_primary'))
              Text('家庭健康管家').fontSize(13).fontColor($r('app.color.text_tertiary')).margin({ top: 2 })
            }.alignItems(HorizontalAlign.Start).margin({ left: 14 })
            Blank()
            SymbolGlyph($r('sys.symbol.chevron_right')).fontSize(14).fontColor([$r('app.color.icon_tertiary')])
          }.width('100%').padding(16).borderRadius(12).backgroundColor($r('app.color.bg_card')).margin({ top: 16 })
          .onClick(() => { this.openSheet(1) })

          Row() {
            Text('修改密码').fontSize(14).fontColor($r('app.color.text_primary'))
            Blank()
            SymbolGlyph($r('sys.symbol.chevron_right')).fontSize(14).fontColor([$r('app.color.icon_tertiary')])
          }.width('100%').padding(16).borderRadius(12).backgroundColor($r('app.color.bg_card')).margin({ top: 12 })
          .onClick(() => { this.openSheet(3) })

          Text('共享给我的').fontSize(14).fontWeight(FontWeight.Medium).fontColor($r('app.color.text_primary')).margin({ top: 24, bottom: 8 }).alignSelf(ItemAlign.Start)
          if (this.sharedToMe.length === 0) {
            Text('暂无').fontSize(13).fontColor($r('app.color.icon_tertiary')).alignSelf(ItemAlign.Start)
          } else {
            Column({ space: 8 }) {
              ForEach(this.sharedToMe, (item: ShareInfo) => {
                Row() {
                  Column() {
                    Text(item.memberName).fontSize(14).fontColor($r('app.color.text_primary'))
                    Text('来自 ' + (item.ownerUsername || '')).fontSize(12).fontColor($r('app.color.text_tertiary')).margin({ top: 2 })
                  }.alignItems(HorizontalAlign.Start)
                  Blank()
                  Text(item.permissionType === 'read' ? '只读' : '可编辑').fontSize(12).fontColor($r('app.color.text_tertiary'))
                }.width('100%').padding(14).borderRadius(12).backgroundColor($r('app.color.bg_card'))
              }, (item: ShareInfo) => String(item.shareId))
            }
          }

          Text('我共享的').fontSize(14).fontWeight(FontWeight.Medium).fontColor($r('app.color.text_primary'))
          Row() {
            Text('+ 共享').fontSize(13).fontColor($r('app.color.theme_primary')).onClick(() => { this.openSheet(2) })
          }.margin({ top: 4, bottom: 8 }).width('100%')
          if (this.myShared.length === 0) {
            Text('暂无').fontSize(13).fontColor($r('app.color.icon_tertiary')).alignSelf(ItemAlign.Start)
          } else {
            Column({ space: 8 }) {
              ForEach(this.myShared, (item: ShareInfo) => {
                Row() {
                  Column() {
                    Text(item.memberName).fontSize(14).fontColor($r('app.color.text_primary'))
                    Text('共享给 ' + (item.targetUsername || '')).fontSize(12).fontColor($r('app.color.text_tertiary')).margin({ top: 2 })
                  }.alignItems(HorizontalAlign.Start).layoutWeight(1)
                  Button('取消').fontSize(12).fontColor($r('app.color.theme_danger'))
                    .backgroundColor($r('app.color.bg_danger_light')).borderRadius(6).height(28)
                    .onClick(() => { if (this.onCancelShare) this.onCancelShare(item.shareId) })
                }.width('100%').padding(14).borderRadius(12).backgroundColor($r('app.color.bg_card'))
              }, (item: ShareInfo) => String(item.shareId))
            }
          }

          Text('通知').fontSize(14).fontWeight(FontWeight.Medium).fontColor($r('app.color.text_primary')).margin({ top: 24, bottom: 8 }).alignSelf(ItemAlign.Start)
          Row() {
            Text('预警推送通知').fontSize(14).fontColor($r('app.color.text_primary'))
            Blank()
            Toggle({ type: ToggleType.Switch, isOn: this.notifyOn })
              .onChange((v: boolean) => { this.notifyOn = v })
          }.width('100%').padding(14).borderRadius(12).backgroundColor($r('app.color.bg_card'))

          Text('关于').fontSize(14).fontWeight(FontWeight.Medium).fontColor($r('app.color.text_primary')).margin({ top: 24, bottom: 8 }).alignSelf(ItemAlign.Start)
          Column() {
            Row() { Text('应用版本').fontSize(14).fontColor($r('app.color.text_primary')); Blank(); Text('v2.0.0').fontSize(14).fontColor($r('app.color.text_tertiary')) }.width('100%').padding(14)
            Divider().color($r('app.color.border_divider')).margin({ left: 14 })
            Row() { Text('开发团队').fontSize(14).fontColor($r('app.color.text_primary')); Blank(); Text('家庭健康管家团队').fontSize(14).fontColor($r('app.color.text_tertiary')) }.width('100%').padding(14)
          }.borderRadius(12).backgroundColor($r('app.color.bg_card'))
        }.padding({ left: 16, right: 16, bottom: 100 })
      }.layoutWeight(1)
    }
    .width('100%').height('100%').backgroundColor($r('app.color.bg_page'))
    .bindSheet($$this.showSheet, this.sheetBuilder(), {
      height: SheetSize.MEDIUM,
      dragBar: true,
      onDisappear: () => { this.showSheet = false }
    })
  }

  @Builder sheetBuilder() {
    if (this.sheetMode === 1) { this.profileSheet() }
    else if (this.sheetMode === 2) { this.shareSheet() }
    else if (this.sheetMode === 3) { this.passwordSheet() }
  }

  @Builder profileSheet() {
    Column() {
      Text('修改资料').fontSize(20).fontWeight(FontWeight.Bold).fontColor($r('app.color.text_primary')).margin({ bottom: 20 })
      TextInput({ placeholder: '昵称', text: this.editNickname }).onChange((v: string) => { this.editNickname = v; this.sheetErr = '' })
        .height(48).borderRadius(10)
      Row({ space: 12 }) {
        Text('性别').fontSize(14).fontColor($r('app.color.text_secondary')).width(48)
        Text('未知').fontSize(13).fontColor(this.editGender === 0 ? $r('app.color.text_on_primary') : $r('app.color.text_secondary'))
          .padding({ left: 14, right: 14, top: 6, bottom: 6 }).borderRadius(14)
          .backgroundColor(this.editGender === 0 ? $r('app.color.theme_primary') : $r('app.color.bg_unselected')).onClick(() => { this.editGender = 0 })
        Text('男').fontSize(13).fontColor(this.editGender === 1 ? $r('app.color.text_on_primary') : $r('app.color.text_secondary'))
          .padding({ left: 14, right: 14, top: 6, bottom: 6 }).borderRadius(14)
          .backgroundColor(this.editGender === 1 ? $r('app.color.theme_primary') : $r('app.color.bg_unselected')).onClick(() => { this.editGender = 1 })
        Text('女').fontSize(13).fontColor(this.editGender === 2 ? $r('app.color.text_on_primary') : $r('app.color.text_secondary'))
          .padding({ left: 14, right: 14, top: 6, bottom: 6 }).borderRadius(14)
          .backgroundColor(this.editGender === 2 ? $r('app.color.theme_primary') : $r('app.color.bg_unselected')).onClick(() => { this.editGender = 2 })
      }.margin({ top: 10 })
      Text('年龄').fontSize(13).fontColor($r('app.color.text_secondary')).margin({ top: 10 }).alignSelf(ItemAlign.Start)
      TextInput({ placeholder: '年龄', text: this.editAge }).type(InputType.Number).onChange((v: string) => { this.editAge = v })
        .height(48).borderRadius(10)
      Text('身高(cm)').fontSize(13).fontColor($r('app.color.text_secondary')).margin({ top: 10 }).alignSelf(ItemAlign.Start)
      TextInput({ placeholder: '身高(cm)', text: this.editHeight }).type(InputType.Number).onChange((v: string) => { this.editHeight = v })
        .height(48).borderRadius(10)
      if (this.sheetErr) { Text(this.sheetErr).fontSize(13).fontColor($r('app.color.theme_danger')).margin({ top: 10 }) }
      Button('保存').width('100%').height(48).fontSize(16).fontColor($r('app.color.text_on_primary')).backgroundColor($r('app.color.theme_primary')).borderRadius(10).margin({ top: 20 })
        .onClick(() => { this.saveProfile() })
    }.width('100%').padding({ left: 20, right: 20, top: 24 })
  }

  @Builder shareSheet() {
    Column() {
      Text('共享成员数据').fontSize(20).fontWeight(FontWeight.Bold).fontColor($r('app.color.text_primary')).margin({ bottom: 20 })
      TextInput({ placeholder: '目标用户名', text: this.shareTarget }).onChange((v: string) => { this.shareTarget = v; this.sheetErr = '' })
        .height(48).borderRadius(10)
      Text('选择成员').fontSize(13).fontColor($r('app.color.text_tertiary')).margin({ top: 14, bottom: 8 }).alignSelf(ItemAlign.Start)
      if (this.shareMembers.length === 0) {
        Text('暂无家庭成员').fontSize(13).fontColor($r('app.color.icon_tertiary'))
      } else {
        Row({ space: 8 }) {
          ForEach(this.shareMembers, (m: FamilyMember) => {
            Text(m.name).fontSize(13).fontColor(this.shareMemberId === m.memberId ? $r('app.color.text_on_primary') : $r('app.color.text_secondary'))
              .padding({ left: 12, right: 12, top: 6, bottom: 6 }).borderRadius(14)
              .backgroundColor(this.shareMemberId === m.memberId ? $r('app.color.theme_primary') : $r('app.color.bg_unselected'))
              .onClick(() => { this.shareMemberId = m.memberId })
          }, (m: FamilyMember) => String(m.memberId))
        }
      }
      Row({ space: 12 }) {
        Text('权限').fontSize(13).fontColor($r('app.color.text_secondary')).width(48)
        Text('只读').fontSize(13).fontColor(this.sharePermission === 'read' ? $r('app.color.text_on_primary') : $r('app.color.text_secondary'))
          .padding({ left: 14, right: 14, top: 6, bottom: 6 }).borderRadius(14)
          .backgroundColor(this.sharePermission === 'read' ? $r('app.color.theme_primary') : $r('app.color.bg_unselected')).onClick(() => { this.sharePermission = 'read' })
        Text('可编辑').fontSize(13).fontColor(this.sharePermission === 'edit' ? $r('app.color.text_on_primary') : $r('app.color.text_secondary'))
          .padding({ left: 14, right: 14, top: 6, bottom: 6 }).borderRadius(14)
          .backgroundColor(this.sharePermission === 'edit' ? $r('app.color.theme_primary') : $r('app.color.bg_unselected')).onClick(() => { this.sharePermission = 'edit' })
      }.margin({ top: 14 })
      if (this.sheetErr) { Text(this.sheetErr).fontSize(13).fontColor($r('app.color.theme_danger')).margin({ top: 10 }) }
      Button('共享').width('100%').height(48).fontSize(16).fontColor($r('app.color.text_on_primary')).backgroundColor($r('app.color.theme_primary')).borderRadius(10).margin({ top: 20 })
        .onClick(() => { this.doShare() })
    }.width('100%').padding({ left: 20, right: 20, top: 24 })
  }

  @Builder passwordSheet() {
    Column() {
      Text('修改密码').fontSize(20).fontWeight(FontWeight.Bold).fontColor($r('app.color.text_primary')).margin({ bottom: 20 })
      TextInput({ placeholder: '旧密码', text: this.oldPwd }).type(InputType.Password).onChange((v: string) => { this.oldPwd = v; this.sheetErr = '' })
        .height(48).borderRadius(10)
      TextInput({ placeholder: '新密码(≥6位)', text: this.newPwd }).type(InputType.Password).onChange((v: string) => { this.newPwd = v; this.sheetErr = '' })
        .height(48).borderRadius(10).margin({ top: 10 })
      TextInput({ placeholder: '确认新密码', text: this.confirmPwd }).type(InputType.Password).onChange((v: string) => { this.confirmPwd = v; this.sheetErr = '' })
        .height(48).borderRadius(10).margin({ top: 10 })
      if (this.sheetErr) { Text(this.sheetErr).fontSize(13).fontColor($r('app.color.theme_danger')).margin({ top: 10 }) }
      Button('确认修改').width('100%').height(48).fontSize(16).fontColor($r('app.color.text_on_primary')).backgroundColor($r('app.color.theme_primary')).borderRadius(10).margin({ top: 20 })
        .onClick(() => { this.changePassword() })
    }.width('100%').padding({ left: 20, right: 20, top: 24 })
  }

  private openSheet(mode: number): void {
    this.sheetErr = ''
    if (mode === 1) { this.editNickname = this.nickname; this.editGender = this.userGender; this.editAge = this.userAge; this.editHeight = this.userHeight }
    if (mode === 2) {
      this.shareTarget = ''; this.shareMemberId = 0; this.sharePermission = 'read'
      MemberService.getList().then((r) => { if (r.code === 200 && r.data) { this.shareMembers = r.data; if (this.shareMembers.length > 0) this.shareMemberId = this.shareMembers[0].memberId } })
    }
    if (mode === 3) { this.oldPwd = ''; this.newPwd = ''; this.confirmPwd = '' }
    this.showSheet = true
    this.sheetMode = mode
  }

  private async saveProfile(): Promise<void> {
    this.sheetErr = ''
    try {
      const ageVal: number | null = this.editAge ? parseInt(this.editAge) : null
      const heightVal: number | null = this.editHeight ? Number(this.editHeight) : null
      const r = await UserService.updateProfile(this.editNickname, this.editGender, ageVal, heightVal)
      if (r.code === 200 && r.data) {
        try {
          const ctx = this.getUIContext().getHostContext()
          if (ctx) {
            const store = preferences.getPreferencesSync(ctx as common.UIAbilityContext, { name: 'health_family' })
            store.putSync(USER_INFO_KEY, JSON.stringify(r.data)); store.flushSync()
          }
        } catch (err) {}
        this.showSheet = false; this.showMsg('保存成功'); if (this.onRefreshUser) this.onRefreshUser()
      }
      else { this.sheetErr = r.message || '保存失败' }
    } catch (err) { this.sheetErr = '网络错误' }
  }

  private async doShare(): Promise<void> {
    if (!this.shareTarget) { this.sheetErr = '请输入目标用户名'; return }
    if (this.shareMemberId === 0) { this.sheetErr = '请选择成员'; return }
    this.sheetErr = ''
    try {
      const r = await ShareService.share(this.shareTarget, this.shareMemberId, this.sharePermission)
      if (r.code === 200) { this.showSheet = false; this.showMsg('共享成功') }
      else { this.sheetErr = r.message || '共享失败' }
    } catch (err) { this.sheetErr = '网络错误' }
  }

  private async changePassword(): Promise<void> {
    if (!validatePassword(this.newPwd).isValid) { this.sheetErr = '新密码至少6位'; return }
    if (this.newPwd !== this.confirmPwd) { this.sheetErr = '两次密码不一致'; return }
    this.sheetErr = ''
    try {
      const r = await UserService.changePassword(this.oldPwd, this.newPwd)
      if (r.code === 200) { this.showSheet = false; this.showMsg('密码修改成功') }
      else { this.sheetErr = r.message || '修改失败' }
    } catch (err) { this.sheetErr = '网络错误' }
  }

  private showMsg(m: string): void {
    try { this.getUIContext().getPromptAction().showToast({ message: m, duration: 2000 }) } catch (err) {}
  }
}
