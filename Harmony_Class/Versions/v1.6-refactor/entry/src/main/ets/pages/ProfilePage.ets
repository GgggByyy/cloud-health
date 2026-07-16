import { preferences } from '@kit.ArkData'
import { TOKEN_KEY, USER_INFO_KEY } from '../common/Constants'
import { User } from '../models/User'
import { AlertService } from '../services/ApiService'

/**
 * 个人中心页
 */
@Entry
@Component
struct ProfilePage {
  @State user: User = new User()
  @State unreadAlertCount: number = 0

  aboutToAppear(): void {
    this.loadUserInfo()
    this.loadUnreadCount()
  }

  build() {
    Column() {
      // 顶部栏
      Text('个人中心')
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor('#1890FF')
        .margin({ top: 40, bottom: 24 })

      // 用户头像区域
      Column() {
        Column()
          .width(64)
          .height(64)
          .borderRadius(32)
          .backgroundColor('#E6F7FF')
          .justifyContent(FlexAlign.Center)
          .margin({ bottom: 12 })

        Text(this.user.nickname || this.user.username || '未设置昵称')
          .fontSize(18)
          .fontWeight(FontWeight.Medium)

        Text(this.user.phone || '')
          .fontSize(13)
          .fontColor('#999999')
          .margin({ top: 4 })
      }
      .width('100%')
      .padding({ top: 20, bottom: 20 })

      // 功能菜单
      List({ space: 1 }) {
        ListItem() {
          this.buildMenuItem('预警记录', String(this.unreadAlertCount), () => {
            this.getUIContext().getRouter().pushUrl({ url: 'pages/AlertListPage' })
          })
        }

        ListItem() {
          this.buildMenuItem('个人信息', '', () => {
            // 待实现
          })
        }

        ListItem() {
          this.buildMenuItem('修改密码', '', () => {
            // 待实现
          })
        }

        ListItem() {
          this.buildMenuItem('共享管理', '', () => {
            this.getUIContext().getRouter().pushUrl({ url: 'pages/SharePage' })
          })
        }

        ListItem() {
          this.buildMenuItem('退出登录', '', () => {
            this.handleLogout()
          })
        }
      }
      .margin({ top: 16 })
      .borderRadius(12)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
    .padding({ left: 16, right: 16 })
  }

  @Builder
  buildMenuItem(title: string, badge: string, onClick: () => void) {
    Row() {
      Text(title)
        .fontSize(15)
        .fontColor('#333333')

      Blank()

      if (badge && badge !== '0') {
        Text(badge)
          .fontSize(12)
          .fontColor(Color.White)
          .backgroundColor('#FF4D4F')
          .padding({ left: 8, right: 8, top: 2, bottom: 2 })
          .borderRadius(10)
      }

      Text('›')
        .fontSize(18)
        .fontColor('#CCCCCC')
        .margin({ left: 8 })
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 16, bottom: 16 })
    .backgroundColor(Color.White)
    .onClick(onClick)
  }

  private async loadUserInfo(): Promise<void> {
    try {
      const context = this.getUIContext().getHostContext()
      const store = preferences.getPreferencesSync(context, { name: 'health_family' })
      const userStr: string = store.getSync(USER_INFO_KEY, '') as string
      if (userStr) {
        const parsed = JSON.parse(userStr) as User
        this.user = parsed
      }
    } catch (err) {
      // 静默处理
    }
  }

  private async loadUnreadCount(): Promise<void> {
    try {
      const response = await AlertService.getUnreadCount()
      if (response.isSuccess() && response.data !== null) {
        this.unreadAlertCount = response.data
      }
    } catch (err) {
      // 静默处理
    }
  }

  private handleLogout(): void {
    try {
      const context = this.getUIContext().getHostContext()
      const store = preferences.getPreferencesSync(context, { name: 'health_family' })
      store.putSync(TOKEN_KEY, '')
      store.putSync(USER_INFO_KEY, '')
      store.flushSync()
    } catch (err) {
      // 静默处理
    }
    this.getUIContext().getRouter().replaceUrl({ url: 'pages/LoginPage' })
  }
}
