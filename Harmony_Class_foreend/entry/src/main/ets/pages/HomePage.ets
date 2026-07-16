import { HdsTabs, HdsTabsController, hdsMaterial } from '@kit.UIDesignKit'
import { preferences } from '@kit.ArkData'
import { common } from '@kit.AbilityKit'
import { vibrator } from '@kit.SensorServiceKit'
import { MemberService, RecordService, AlertService, ShareService, ShareInfo } from '../services/ApiService'
import { FamilyMember } from '../models/FamilyMember'
import { HealthRecord } from '../models/HealthRecord'
import { AlertRecord } from '../models/AlertRecord'
import { SharedMember } from '../models/SharedMember'
import { TOKEN_KEY, USER_INFO_KEY } from '../common/Constants'
import { DashboardContent } from '../components/DashboardContent'
import { EntryContent } from '../components/EntryContent'
import { MemberContent } from '../components/MemberContent'
import { AlertContent } from '../components/AlertContent'
import { SettingsContent } from '../components/SettingsContent'

@Entry
@Component
struct HomePage {
  @StorageLink('currentColorMode') colorMode: number = 0
  private controller: HdsTabsController = new HdsTabsController()
  @State tab: number = 0
  @State members: FamilyMember[] = []
  @State sel: number = 0
  @State records: HealthRecord[] = []
  @State alertBadge: number = 0
  @State clearedUntil: number = 0
  @State visibleBadge: number = 0
  @State alerts: AlertRecord[] = []
  @State nickname: string = ''
  @State userGender: number = 0
  @State userAge: string = ''
  @State userHeight: string = ''
  @State myShared: ShareInfo[] = []
  @State sharedToMe: ShareInfo[] = []
  @State sharedMembers: SharedMember[] = []
  @State sharedPermissionMap: Map<number, string> = new Map()

  aboutToAppear(): void { this.loadAll() }

  // ==================== 页签自定义构建器 ====================
  @Builder
  tabItem(icon: Resource, label: string, index: number) {
    Column() {
      SymbolGlyph(icon)
        .fontColor([this.tab === index ? $r('app.color.tab_active') : $r('app.color.tab_inactive')])
        .fontSize(24)
      Text(label)
        .fontSize(10)
        .fontColor(this.tab === index ? $r('app.color.tab_active') : $r('app.color.tab_inactive'))
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
  }

  @Builder
  alertTabItem() {
    Column() {
      Stack({ alignContent: Alignment.TopEnd }) {
        SymbolGlyph($r('sys.symbol.bell'))
          .fontColor([this.tab === 3 ? $r('app.color.tab_active') : $r('app.color.tab_inactive')])
          .fontSize(24)
        if (this.visibleBadge > 0) {
          Text(this.visibleBadge > 99 ? '99+' : this.visibleBadge.toString())
            .fontSize(9)
            .fontColor($r('app.color.text_on_primary'))
            .backgroundColor($r('app.color.badge_bg'))
            .borderRadius(8)
            .constraintSize({ minWidth: 16 })
            .height(16)
            .textAlign(TextAlign.Center)
            .padding({ left: 3, right: 3 })
            .offset({ x: 10, y: -4 })
        }
      }
      Text('预警')
        .fontSize(10)
        .fontColor(this.tab === 3 ? $r('app.color.tab_active') : $r('app.color.tab_inactive'))
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
  }

  @Builder homeTabBar() { this.tabItem($r('sys.symbol.house'), '首页', 0) }
  @Builder entryTabBar() { this.tabItem($r('sys.symbol.plus_circle'), '录入', 1) }
  @Builder memberTabBar() { this.tabItem($r('sys.symbol.person_2'), '家人', 2) }
  @Builder settingsTabBar() { this.tabItem($r('sys.symbol.gearshape'), '设置', 4) }

  build() {
    HdsTabs({ controller: this.controller }) {
      TabContent() {
        DashboardContent({
          sel: $sel,
          members: this.members,
          records: this.records,
          sharedPermissionMap: this.sharedPermissionMap,
          onSelectMember: (id: number) => { this.loadRecords() },
          onNavDetail: (memberId: number, type: string) => {
            this.getUIContext().getRouter().pushUrl({ url: 'pages/DataDetailPage', params: { memberId: memberId, type: type } })
          }
        })
      }.tabBar(this.homeTabBar)

      TabContent() {
        EntryContent({
          sel: $sel,
          members: this.members,
          sharedPermissionMap: this.sharedPermissionMap,
          onSelectMember: (id: number) => {},
          onNavRecord: (memberId: number, type: string) => {
            this.getUIContext().getRouter().pushUrl({ url: 'pages/RecordPage', params: { memberId: memberId, type: type } })
          }
        })
      }.tabBar(this.entryTabBar)

      TabContent() {
        MemberContent({
          sel: $sel,
          members: this.members,
          sharedPermissionMap: this.sharedPermissionMap,
          onTabSwitch: (tab: number) => { this.tab = tab },
          onRefresh: () => { this.loadAll() }
        })
      }.tabBar(this.memberTabBar)

      TabContent() {
        AlertContent({
          alerts: this.alerts,
          visibleBadge: this.visibleBadge,
          onClearAlerts: () => { this.clearAlerts() },
          onMarkRead: (alertId: number) => { AlertService.markRead(alertId) }
        })
      }.tabBar(this.alertTabItem)

      TabContent() {
        SettingsContent({
          nickname: this.nickname,
          userGender: this.userGender,
          userAge: this.userAge,
          userHeight: this.userHeight,
          myShared: this.myShared,
          sharedToMe: this.sharedToMe,
          onLogout: () => { this.logout() },
          onCancelShare: (shareId: number) => {
            ShareService.cancel(shareId).then(() => { this.loadShared() })
          },
          onRefreshUser: () => { this.loadShared() }
        })
      }.tabBar(this.settingsTabBar)
    }
    .barOverlap(true)
    .barPosition(BarPosition.End)
    .vertical(false)
    .barFloatingStyle({
      barWidth: { smallWidth: 264, mediumWidth: 320, largeWidth: 400 },
      barBottomMargin: 16,
      barSideMargin: 8,
      systemMaterialEffect: {
        materialType: hdsMaterial.MaterialType.ADAPTIVE,
        materialLevel: hdsMaterial.MaterialLevel.ADAPTIVE
      }
    })
    .onChange((idx: number) => {
      this.tab = idx
      try { vibrator.startVibration({ type: 'time', duration: 15 }, { usage: 'touch' }) } catch (e) {}
      if (idx === 0) this.loadAll()
      if (idx === 1 && this.members.length > 0 && this.sel === 0) this.sel = this.members[0].memberId
      if (idx === 3) this.loadAlerts()
      if (idx === 4) this.loadShared()
    })
    .width('100%')
    .height('100%')
  }

  // ==================== 数据加载 ====================
  private async loadAll(): Promise<void> {
    try { const r = await MemberService.getList(); if (r.code === 200 && r.data) { this.members = r.data } } catch (err) {}
    try {
      const s = await MemberService.getSharedToMe()
      if (s.code === 200 && s.data) {
        this.sharedMembers = s.data
        const permMap = new Map<number, string>()
        const converted: FamilyMember[] = []
        for (let i = 0; i < s.data.length; i++) {
          const sm = s.data[i]
          permMap.set(sm.memberId, sm.permissionType)
          const fm = new FamilyMember(sm.memberId, sm.userId, sm.name, sm.gender, sm.age, sm.relation, sm.chronicDisease)
          converted.push(fm)
        }
        this.sharedPermissionMap = permMap
        // Merge shared members into members list (avoid duplicates)
        const ownIds = new Set<number>()
        for (let i = 0; i < this.members.length; i++) { ownIds.add(this.members[i].memberId) }
        for (let i = 0; i < converted.length; i++) {
          if (!ownIds.has(converted[i].memberId)) { this.members = [...this.members, converted[i]] }
        }
      }
    } catch (err) {}
    if (this.members.length > 0 && this.sel === 0) { this.sel = this.members[0].memberId; this.loadRecords() }
    try { const a = await AlertService.getUnreadCount(); if (a.code === 200 && a.data !== null) this.alertBadge = a.data } catch (err) {}
  }
  private async loadRecords(): Promise<void> {
    try { const r = await RecordService.getList(this.sel, '', '', '', 1, 30); if (r.code === 200 && r.data) this.records = r.data.records } catch (err) {}
  }
  private async loadAlerts(): Promise<void> {
    try { const r = await AlertService.getList(-1, -1, 1, 100); if (r.code === 200 && r.data) { this.alerts = r.data.records; this.updateVisibleBadge() } } catch (err) {}
  }
  private updateVisibleBadge(): void {
    this.visibleBadge = this.alerts.filter((a: AlertRecord): boolean => a.alertId > this.clearedUntil).length
  }
  private clearAlerts(): void {
    let maxId = 0
    for (let i = 0; i < this.alerts.length; i++) { if (this.alerts[i].alertId > maxId) maxId = this.alerts[i].alertId }
    this.clearedUntil = maxId
    this.visibleBadge = 0
  }
  private async loadShared(): Promise<void> {
    try {
      const ctx = this.getUIContext().getHostContext()
      if (!ctx) { return }
      const store = preferences.getPreferencesSync(ctx as common.UIAbilityContext, { name: 'health_family' })
      const userStr: string = store.getSync(USER_INFO_KEY, '') as string
      if (userStr) { const user = JSON.parse(userStr) as Record<string, Object>; this.nickname = (user['nickname'] as string) || '未设置昵称'; this.userGender = (user['gender'] as number) ?? 0; this.userAge = user['age'] != null ? String(user['age']) : ''; this.userHeight = user['height'] != null ? String(user['height']) : '' }
    } catch (err) {}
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
