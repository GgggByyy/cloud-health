import { preferences } from '@kit.ArkData'
import { common } from '@kit.AbilityKit'
import { UserService, LoginResponse } from '../services/ApiService'
import { TOKEN_KEY, USER_INFO_KEY, MOCK_MODE } from '../common/Constants'
import { validateNotEmpty, validatePassword } from '../common/ValidatorUtils'
import { BusinessError } from '@kit.BasicServicesKit'

@Entry
@Component
struct LoginPage {
  @State mode: string = 'login'
  @State u: string = ''; @State p: string = ''
  @State ru: string = ''; @State rp: string = ''; @State cp: string = ''; @State ph: string = ''
  @State loading: boolean = false; @State err: string = ''

  build() {
    Column() {
      Text('家庭健康管家').fontSize(24).fontWeight(FontWeight.Bold).fontColor('#1890FF').margin({ top: 60, bottom: 8 })
      Text(this.mode === 'login' ? '欢迎回来' : '创建账号').fontSize(16).fontColor('#666666').margin({ bottom: 36 })

      Column({ space: 14 }) {
        if (this.mode === 'login') {
          TextInput({ placeholder: '用户名', text: this.u }).onChange((v: string) => { this.u = v; this.err = '' }).height(48).borderRadius(8).backgroundColor(Color.White)
          TextInput({ placeholder: '密码', text: this.p }).type(InputType.Password).onChange((v: string) => { this.p = v; this.err = '' }).height(48).borderRadius(8).backgroundColor(Color.White)
        } else {
          TextInput({ placeholder: '用户名', text: this.ru }).onChange((v: string) => { this.ru = v; this.err = '' }).height(48).borderRadius(8).backgroundColor(Color.White)
          TextInput({ placeholder: '手机号', text: this.ph }).type(InputType.PhoneNumber).onChange((v: string) => { this.ph = v }).height(48).borderRadius(8).backgroundColor(Color.White)
          TextInput({ placeholder: '密码(≥6位)', text: this.rp }).type(InputType.Password).onChange((v: string) => { this.rp = v; this.err = '' }).height(48).borderRadius(8).backgroundColor(Color.White)
          TextInput({ placeholder: '确认密码', text: this.cp }).type(InputType.Password).onChange((v: string) => { this.cp = v; this.err = '' }).height(48).borderRadius(8).backgroundColor(Color.White)
        }
        if (this.err) { Text(this.err).fontSize(13).fontColor('#FF4D4F') }
        Button(this.loading ? '请稍候...' : (this.mode === 'login' ? '登 录' : '注 册'))
          .width('100%').height(48).fontSize(16).fontColor(Color.White)
          .backgroundColor(this.mode === 'login' ? '#1890FF' : '#52C41A').borderRadius(8).enabled(!this.loading)
          .onClick(() => { this.mode === 'login' ? this.doLogin() : this.doRegister() })
        Row() {
          Text(this.mode === 'login' ? '没有账号？' : '已有账号？').fontSize(13).fontColor('#999999')
          Text(this.mode === 'login' ? '立即注册' : '立即登录').fontSize(13).fontColor('#1890FF').onClick(() => { this.mode = this.mode === 'login' ? 'register' : 'login'; this.err = '' })
        }.justifyContent(FlexAlign.Center)

        if (MOCK_MODE) {
          Button('⚡ 调试登录（免注册）').width('100%').height(40).fontSize(13).fontColor('#FAAD14')
            .backgroundColor('#FFFBE6').border({ width: 1, color: '#FAAD14' }).borderRadius(8).margin({ top: 20 })
            .onClick(() => { this.debugLogin() })
        }
      }.width('100%')
    }.width('100%').height('100%').backgroundColor('#F5F5F5').padding({ left: 32, right: 32 })
  }

  private async doLogin(): Promise<void> {
    if (!validateNotEmpty(this.u, '用户名').isValid) { this.err = '请输入用户名'; return }
    if (!validatePassword(this.p).isValid) { this.err = '密码至少6位'; return }
    this.loading = true; this.err = ''
    try {
      const r = await UserService.login(this.u, this.p)
      if (r.code === 200 && r.data) { this.save(r.data); await this.getUIContext().getRouter().replaceUrl({ url: 'pages/HomePage' }) }
      else { this.err = r.message || '登录失败' }
    } catch (err) {
      const e = err as BusinessError
      this.err = '登录异常: ' + (e.message || String(err))
    } finally { this.loading = false }
  }

  private async doRegister(): Promise<void> {
    if (!validateNotEmpty(this.ru, '用户名').isValid) { this.err = '请输入用户名'; return }
    if (!validatePassword(this.rp).isValid) { this.err = '密码至少6位'; return }
    if (this.rp !== this.cp) { this.err = '密码不一致'; return }
    this.loading = true; this.err = ''
    try {
      const r = await UserService.register(this.ru, this.rp, this.ph)
      if (r.code === 200) { this.showMsg('注册成功'); this.mode = 'login'; this.u = this.ru }
      else { this.err = r.message || '注册失败' }
    } catch (err) {
      const e = err as BusinessError
      this.err = '注册异常: ' + (e.message || String(err))
    } finally { this.loading = false }
  }

  private save(data: LoginResponse): void {
    try {
      const ctx = this.getUIContext().getHostContext()
      if (!ctx) { return }
      const abilityCtx = ctx as common.UIAbilityContext
      const s = preferences.getPreferencesSync(abilityCtx, { name: 'health_family' })
      s.putSync(TOKEN_KEY, data.token); s.putSync(USER_INFO_KEY, JSON.stringify(data.user)); s.flushSync()
    } catch (err) {}
  }

  private showMsg(m: string): void { this.getUIContext().getPromptAction().showToast({ message: m, duration: 2000 }) }

  private async debugLogin(): Promise<void> {
    const fake: Record<string, Object> = { 'userId': 1, 'username': 'debug', 'nickname': '测试用户', 'phone': '13800000000', 'gender': 1, 'age': 30, 'height': 170 }
    try {
      const ctx = this.getUIContext().getHostContext()
      if (ctx) {
        const abilityCtx = ctx as common.UIAbilityContext
        const s = preferences.getPreferencesSync(abilityCtx, { name: 'health_family' })
        s.putSync(TOKEN_KEY, 'mock_token_abc123'); s.putSync(USER_INFO_KEY, JSON.stringify(fake)); s.flushSync()
      }
    } catch (err) {}
    await this.getUIContext().getRouter().replaceUrl({ url: 'pages/HomePage' })
  }
}
