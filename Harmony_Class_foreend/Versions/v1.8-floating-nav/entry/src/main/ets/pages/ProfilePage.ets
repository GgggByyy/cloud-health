import { router } from '@kit.ArkUI'
import { preferences } from '@kit.ArkData'
import { AlertService, ShareService, ShareInfo } from '../services/ApiService'
import { AlertRecord } from '../models/AlertRecord'
import { TOKEN_KEY, USER_INFO_KEY } from '../common/Constants'

@Entry
@Component
struct ProfilePage {
  @State tab: number = 0
  @State alerts: AlertRecord[] = []
  @State myShared: ShareInfo[] = []
  @State sharedToMe: ShareInfo[] = []

  aboutToAppear(): void { this.loadData() }

  build() {
    Column() {
      Row() {
        SymbolGlyph($r('sys.symbol.chevron_left'))
          .fontSize(22).fontColor(['#007AFF'])
          .onClick(() => { router.back() })
        Blank()
        Text('个人中心').fontSize(19).fontWeight(FontWeight.Medium)
        Blank()
        Text('退出').fontSize(15).fontColor('#FF3B30').onClick(() => { this.logout() })
      }.width('100%').padding(16).margin({ top: 24 })

      Row({ space: 0 }) {
        ForEach(['预警', '共享', '我的'], (label: string, idx: number) => {
          Text(label).fontSize(15).fontWeight(this.tab === idx ? FontWeight.Medium : FontWeight.Normal)
            .fontColor(this.tab === idx ? '#007AFF' : '#8E8E93').padding({ bottom: 12 })
            .layoutWeight(1).textAlign(TextAlign.Center).onClick(() => { this.tab = idx })
        })
      }.width('100%').padding({ left: 16, right: 16 }).border({ width: { bottom: 1 }, color: '#E0E0E0' })

      if (this.tab === 0) { this.alertsTab() }
      if (this.tab === 1) { this.shareTab() }
      if (this.tab === 2) { this.meTab() }
    }.width('100%').height('100%').backgroundColor('#F5F5F5')
  }

  @Builder alertsTab() {
    List({ space: 10 }) {
      ForEach(this.alerts, (item: AlertRecord) => {
        ListItem() {
          Row() {
            Text(item.alertMessage).fontSize(14).fontColor('#333333').layoutWeight(1).maxLines(2)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
            Text(item.createdAt).fontSize(11).fontColor('#8E8E93').margin({ left: 8 })
          }.width('100%').padding(14).borderRadius(12).backgroundColor(Color.White)
          .onClick(() => { AlertService.markRead(item.alertId) })
        }
      }, (item: AlertRecord) => String(item.alertId))
    }.layoutWeight(1).padding({ left: 16, right: 16, top: 12 })
  }

  @Builder shareTab() {
    Column() {
      Text('我共享的').fontSize(14).fontWeight(FontWeight.Medium).padding({ left: 16, top: 12 }).alignSelf(ItemAlign.Start)
      List({ space: 8 }) {
        ForEach(this.myShared, (item: ShareInfo) => {
          ListItem() {
            Row() {
              Column() {
                Text(item.memberName).fontSize(14).fontColor('#333333')
                Text('共享给 ' + (item.targetUsername || '')).fontSize(12).fontColor('#8E8E93').margin({ top: 2 })
              }.alignItems(HorizontalAlign.Start).layoutWeight(1)
              Button('取消').fontSize(12).fontColor('#FF3B30').backgroundColor('#FFF1F0').borderRadius(6).height(28)
                .onClick(() => { ShareService.cancel(item.shareId).then(() => { this.loadShared() }) })
            }.width('100%').padding(14).borderRadius(12).backgroundColor(Color.White)
          }
        }, (item: ShareInfo) => String(item.shareId))
      }.layoutWeight(1).padding({ left: 16, right: 16 })

      Text('共享给我的').fontSize(14).fontWeight(FontWeight.Medium).padding({ left: 16, top: 8 }).alignSelf(ItemAlign.Start)
      List({ space: 8 }) {
        ForEach(this.sharedToMe, (item: ShareInfo) => {
          ListItem() {
            Row() {
              Column() {
                Text(item.memberName).fontSize(14).fontColor('#333333')
                Text('来自 ' + (item.ownerUsername || '')).fontSize(12).fontColor('#8E8E93').margin({ top: 2 })
              }.alignItems(HorizontalAlign.Start)
              Blank()
              Text(item.permissionType === 'read' ? '只读' : '可编辑').fontSize(12).fontColor('#8E8E93')
            }.width('100%').padding(14).borderRadius(12).backgroundColor(Color.White)
          }
        }, (item: ShareInfo) => String(item.shareId))
      }.layoutWeight(1).padding({ left: 16, right: 16, bottom: 12 })
    }
  }

  @Builder meTab() {
    Column() {
      Button('退出登录').width('100%').height(48).fontColor('#FF3B30').backgroundColor(Color.White).borderRadius(12)
        .onClick(() => { this.logout() })
    }.width('100%').height('100%').padding(16)
  }

  private async loadData(): Promise<void> {
    try { const a = await AlertService.getList(-1, -1, 1, 50); if (a.isSuccess() && a.data) this.alerts = a.data.records } catch (err) {}
    this.loadShared()
  }
  private async loadShared(): Promise<void> {
    try { const s = await ShareService.getMyShared(); if (s.isSuccess() && s.data) this.myShared = s.data; const t = await ShareService.getSharedToMe(); if (t.isSuccess() && t.data) this.sharedToMe = t.data } catch (err) {}
  }
  private logout(): void {
    try {
      const ctx = this.getUIContext().getHostContext()
      const store = preferences.getPreferencesSync(ctx, { name: 'health_family' })
      store.putSync(TOKEN_KEY, ''); store.putSync(USER_INFO_KEY, ''); store.flushSync()
    } catch (err) {}
    router.replaceUrl({ url: 'pages/LoginPage' })
  }
}
