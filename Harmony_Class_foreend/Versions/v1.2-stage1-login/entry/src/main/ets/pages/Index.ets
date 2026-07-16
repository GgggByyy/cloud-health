import { preferences } from '@kit.ArkData'
import { TOKEN_KEY } from '../common/Constants'

/**
 * 启动页 — 判断登录状态并跳转
 */
@Entry
@Component
struct Index {
  build() {
    Column() {
      Text('家庭健康管家')
        .fontSize(28)
        .fontWeight(FontWeight.Bold)
        .fontColor('#1890FF')
        .margin({ bottom: 16 })

      Text('正在加载...')
        .fontSize(14)
        .fontColor('#999999')
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
  }

  aboutToAppear(): void {
    this.checkLoginStatus()
  }

  private checkLoginStatus(): void {
    try {
      const context = this.getUIContext().getHostContext()
      const store = preferences.getPreferencesSync(context, { name: 'health_family' })
      const token: string = store.getSync(TOKEN_KEY, '') as string

      setTimeout(() => {
        if (token && token.length > 0) {
          this.getUIContext().getRouter().replaceUrl({ url: 'pages/HomePage' })
        } else {
          this.getUIContext().getRouter().replaceUrl({ url: 'pages/LoginPage' })
        }
      }, 500)
    } catch {
      setTimeout(() => {
        this.getUIContext().getRouter().replaceUrl({ url: 'pages/LoginPage' })
      }, 500)
    }
  }
}
