import { preferences } from '@kit.ArkData'
import { common } from '@kit.AbilityKit'
import { TOKEN_KEY } from '../common/Constants'

@Entry
@Component
struct Index {
  build() {
    Column() {
      Text('家庭健康管家').fontSize(28).fontWeight(FontWeight.Bold).fontColor('#1890FF').margin({ bottom: 16 })
      Text('正在加载...').fontSize(14).fontColor('#999999')
    }.width('100%').height('100%').justifyContent(FlexAlign.Center)
  }

  aboutToAppear(): void { this.check() }

  private check(): void {
    try {
      const ctx = this.getUIContext().getHostContext()
      if (!ctx) { this.goLogin(); return }
      const abilityCtx = ctx as common.UIAbilityContext
      const s = preferences.getPreferencesSync(abilityCtx, { name: 'health_family' })
      const token: string = s.getSync(TOKEN_KEY, '') as string
      setTimeout(() => { this.getUIContext().getRouter().replaceUrl({ url: token ? 'pages/HomePage' : 'pages/LoginPage' }) }, 500)
    } catch (err) { this.goLogin() }
  }

  private goLogin(): void {
    setTimeout(() => { this.getUIContext().getRouter().replaceUrl({ url: 'pages/LoginPage' }) }, 500)
  }
}
