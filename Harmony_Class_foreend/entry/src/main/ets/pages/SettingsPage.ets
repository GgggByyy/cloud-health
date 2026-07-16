import { preferences } from '@kit.ArkData'
import { common } from '@kit.AbilityKit'
import { ShareService, ShareInfo } from '../services/ApiService'
import { TOKEN_KEY, USER_INFO_KEY } from '../common/Constants'

@Entry
@Component
struct SettingsPage {
  @State myShared: ShareInfo[] = []
  @State sharedToMe: ShareInfo[] = []
  @State nickname: string = '未登录'

  aboutToAppear(): void { this.loadData() }

  build() {
    Column() {
      Row() {
        SymbolGlyph($r('sys.symbol.chevron_left')).fontSize(22).fontColor([$r('app.color.theme_primary')])
          .onClick(() => { this.getUIContext().getRouter().back() })
        Blank()
        Text('设置').fontSize(19).fontWeight(FontWeight.Medium).fontColor($r('app.color.text_primary'))
        Blank()
        Text('退出').fontSize(15).fontColor($r('app.color.theme_danger')).onClick(() => { this.logout() })
      }
      .width('100%').height(112)
      .padding({ left: 20, right: 20, top: 48, bottom: 16 })
      .backgroundColor('rgba(242,242,242,0.85)')
      .backgroundBlurStyle(BlurStyle.Regular)

      Row() {
        Column().width(48).height(48).borderRadius(24).backgroundColor($r('app.color.bg_info_light')).justifyContent(FlexAlign.Center)
        Column() {
          Text(this.nickname).fontSize(17).fontWeight(FontWeight.Medium).fontColor($r('app.color.text_primary'))
          Text('家庭健康管家').fontSize(13).fontColor($r('app.color.text_tertiary')).margin({ top: 2 })
        }.alignItems(HorizontalAlign.Start).margin({ left: 14 })
        Blank()
        SymbolGlyph($r('sys.symbol.chevron_right')).fontSize(14).fontColor([$r('app.color.icon_tertiary')])
      }.width('100%').padding(16).borderRadius(12).backgroundColor($r('app.color.bg_card'))
      .margin({ left: 16, right: 16, top: 16 })

      Text('共享给我的').fontSize(14).fontWeight(FontWeight.Medium).fontColor($r('app.color.text_primary'))
        .margin({ left: 16, top: 24, bottom: 8 }).alignSelf(ItemAlign.Start)

      if (this.sharedToMe.length === 0) {
        Text('暂无').fontSize(13).fontColor($r('app.color.icon_tertiary')).margin({ left: 16 }).alignSelf(ItemAlign.Start)
      } else {
        List({ space: 8 }) {
          ForEach(this.sharedToMe, (item: ShareInfo) => {
            ListItem() {
              Row() {
                Column() {
                  Text(item.memberName).fontSize(14).fontColor($r('app.color.text_primary'))
                  Text('来自 ' + (item.ownerUsername || '')).fontSize(12).fontColor($r('app.color.text_tertiary')).margin({ top: 2 })
                }.alignItems(HorizontalAlign.Start)
                Blank()
                Text(item.permissionType === 'read' ? '只读' : '可编辑').fontSize(12).fontColor($r('app.color.text_tertiary'))
              }.width('100%').padding(14).borderRadius(12).backgroundColor($r('app.color.bg_card'))
            }
          }, (item: ShareInfo) => String(item.shareId))
        }.padding({ left: 16, right: 16 })
      }

      Text('我共享的').fontSize(14).fontWeight(FontWeight.Medium).fontColor($r('app.color.text_primary'))
        .margin({ left: 16, top: 20, bottom: 8 }).alignSelf(ItemAlign.Start)

      if (this.myShared.length === 0) {
        Text('暂无').fontSize(13).fontColor($r('app.color.icon_tertiary')).margin({ left: 16 }).alignSelf(ItemAlign.Start)
      } else {
        List({ space: 8 }) {
          ForEach(this.myShared, (item: ShareInfo) => {
            ListItem() {
              Row() {
                Column() {
                  Text(item.memberName).fontSize(14).fontColor($r('app.color.text_primary'))
                  Text('共享给 ' + (item.targetUsername || '')).fontSize(12).fontColor($r('app.color.text_tertiary')).margin({ top: 2 })
                }.alignItems(HorizontalAlign.Start).layoutWeight(1)
                Button('取消').fontSize(12).fontColor($r('app.color.theme_danger'))
                  .backgroundColor($r('app.color.bg_danger_light')).borderRadius(6).height(28)
                  .onClick(() => { ShareService.cancel(item.shareId).then(() => { this.loadShared() }) })
              }.width('100%').padding(14).borderRadius(12).backgroundColor($r('app.color.bg_card'))
            }
          }, (item: ShareInfo) => String(item.shareId))
        }.padding({ left: 16, right: 16 })
      }
    }
    .width('100%').height('100%').backgroundColor($r('app.color.bg_page'))
  }

  private async loadData(): Promise<void> {
    try {
      const ctx = this.getUIContext().getHostContext()
      if (!ctx) { return }
      const store = preferences.getPreferencesSync(ctx as common.UIAbilityContext, { name: 'health_family' })
      const userStr: string = store.getSync(USER_INFO_KEY, '') as string
      if (userStr) {
        const user = JSON.parse(userStr) as Record<string, Object>
        this.nickname = (user['nickname'] as string) || '未设置昵称'
      }
    } catch (err) {}
    this.loadShared()
  }
  private async loadShared(): Promise<void> {
    try { const s = await ShareService.getMyShared(); if (s.code === 200 && s.data) this.myShared = s.data; const t = await ShareService.getSharedToMe(); if (t.code === 200 && t.data) this.sharedToMe = t.data } catch (err) {}
  }
  private logout(): void {
    try {
      const ctx = this.getUIContext().getHostContext()
      if (!ctx) { return }
      const store = preferences.getPreferencesSync(ctx as common.UIAbilityContext, { name: 'health_family' })
      store.putSync(TOKEN_KEY, ''); store.putSync(USER_INFO_KEY, ''); store.flushSync()
    } catch (err) {}
    this.getUIContext().getRouter().replaceUrl({ url: 'pages/LoginPage' })
  }
}
