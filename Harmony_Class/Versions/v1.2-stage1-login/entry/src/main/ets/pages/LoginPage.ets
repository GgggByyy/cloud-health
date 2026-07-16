import { preferences } from '@kit.ArkData'
import { promptAction } from '@kit.ArkUI'
import { UserService, LoginResponse } from '../services/ApiService'
import { TOKEN_KEY, USER_INFO_KEY } from '../common/Constants'
import { validateNotEmpty, validatePassword, ValidationResult } from '../common/ValidatorUtils'

/**
 * 登录注册页
 */
@Entry
@Component
struct LoginPage {
  @State mode: string = 'login'
  @State loginUsername: string = ''
  @State loginPassword: string = ''
  @State regUsername: string = ''
  @State regPassword: string = ''
  @State regConfirmPassword: string = ''
  @State regPhone: string = ''
  @State loading: boolean = false
  @State errorMsg: string = ''

  build() {
    Column() {
      Text('家庭健康管家')
        .fontSize(24)
        .fontWeight(FontWeight.Bold)
        .fontColor('#1890FF')
        .margin({ top: 60, bottom: 8 })

      Text(this.mode === 'login' ? '欢迎回来' : '创建账号')
        .fontSize(16)
        .fontColor('#666666')
        .margin({ bottom: 40 })

      if (this.mode === 'login') {
        this.buildLoginForm()
      }

      if (this.mode === 'register') {
        this.buildRegisterForm()
      }

      Row() {
        Text(this.mode === 'login' ? '还没有账号？' : '已有账号？')
          .fontSize(14)
          .fontColor('#999999')
        Text(this.mode === 'login' ? '立即注册' : '立即登录')
          .fontSize(14)
          .fontColor('#1890FF')
          .onClick(() => {
            this.switchMode()
          })
      }
      .margin({ top: 24 })
      .justifyContent(FlexAlign.Center)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
    .padding({ left: 32, right: 32 })
  }

  @Builder
  buildLoginForm() {
    Column({ space: 16 }) {
      TextInput({ placeholder: '请输入用户名', text: this.loginUsername })
        .onChange((value: string) => {
          this.loginUsername = value
          this.errorMsg = ''
        })
        .height(48)
        .borderRadius(8)
        .backgroundColor(Color.White)

      TextInput({ placeholder: '请输入密码', text: this.loginPassword })
        .type(InputType.Password)
        .onChange((value: string) => {
          this.loginPassword = value
          this.errorMsg = ''
        })
        .height(48)
        .borderRadius(8)
        .backgroundColor(Color.White)

      if (this.errorMsg) {
        Text(this.errorMsg)
          .fontSize(13)
          .fontColor('#FF4D4F')
      }

      Button(this.loading ? '登录中...' : '登 录')
        .width('100%')
        .height(48)
        .fontSize(16)
        .fontColor(Color.White)
        .backgroundColor('#1890FF')
        .borderRadius(8)
        .enabled(!this.loading)
        .onClick(() => {
          this.handleLogin()
        })
    }
    .width('100%')
  }

  @Builder
  buildRegisterForm() {
    Column({ space: 16 }) {
      TextInput({ placeholder: '请输入用户名', text: this.regUsername })
        .onChange((value: string) => {
          this.regUsername = value
          this.errorMsg = ''
        })
        .height(48)
        .borderRadius(8)
        .backgroundColor(Color.White)

      TextInput({ placeholder: '请输入手机号', text: this.regPhone })
        .type(InputType.PhoneNumber)
        .onChange((value: string) => {
          this.regPhone = value
          this.errorMsg = ''
        })
        .height(48)
        .borderRadius(8)
        .backgroundColor(Color.White)

      TextInput({ placeholder: '请输入密码（不少于6位）', text: this.regPassword })
        .type(InputType.Password)
        .onChange((value: string) => {
          this.regPassword = value
          this.errorMsg = ''
        })
        .height(48)
        .borderRadius(8)
        .backgroundColor(Color.White)

      TextInput({ placeholder: '请确认密码', text: this.regConfirmPassword })
        .type(InputType.Password)
        .onChange((value: string) => {
          this.regConfirmPassword = value
          this.errorMsg = ''
        })
        .height(48)
        .borderRadius(8)
        .backgroundColor(Color.White)

      if (this.errorMsg) {
        Text(this.errorMsg)
          .fontSize(13)
          .fontColor('#FF4D4F')
      }

      Button(this.loading ? '注册中...' : '注 册')
        .width('100%')
        .height(48)
        .fontSize(16)
        .fontColor(Color.White)
        .backgroundColor('#52C41A')
        .borderRadius(8)
        .enabled(!this.loading)
        .onClick(() => {
          this.handleRegister()
        })
    }
    .width('100%')
  }

  private switchMode(): void {
    this.mode = this.mode === 'login' ? 'register' : 'login'
    this.errorMsg = ''
  }

  private async handleLogin(): Promise<void> {
    const userCheck: ValidationResult = validateNotEmpty(this.loginUsername, '用户名')
    if (!userCheck.isValid) {
      this.errorMsg = userCheck.message
      return
    }
    const passCheck: ValidationResult = validatePassword(this.loginPassword)
    if (!passCheck.isValid) {
      this.errorMsg = passCheck.message
      return
    }

    this.loading = true
    this.errorMsg = ''

    try {
      const response = await UserService.login(this.loginUsername, this.loginPassword)
      if (response.isSuccess() && response.data) {
        const loginData: LoginResponse = response.data
        this.saveToken(loginData.token)
        this.saveUserInfo(loginData.user)
        this.getUIContext().getRouter().replaceUrl({ url: 'pages/HomePage' })
      } else {
        this.errorMsg = response.message || '登录失败，请检查用户名和密码'
      }
    } catch {
      this.errorMsg = '网络请求失败，请检查网络连接'
    } finally {
      this.loading = false
    }
  }

  private async handleRegister(): Promise<void> {
    const userCheck: ValidationResult = validateNotEmpty(this.regUsername, '用户名')
    if (!userCheck.isValid) {
      this.errorMsg = userCheck.message
      return
    }
    const passCheck: ValidationResult = validatePassword(this.regPassword)
    if (!passCheck.isValid) {
      this.errorMsg = passCheck.message
      return
    }
    if (this.regPassword !== this.regConfirmPassword) {
      this.errorMsg = '两次输入的密码不一致'
      return
    }

    this.loading = true
    this.errorMsg = ''

    try {
      const response = await UserService.register(this.regUsername, this.regPassword, this.regPhone)
      if (response.isSuccess()) {
        this.showToast('注册成功，请登录')
        this.switchMode()
        this.loginUsername = this.regUsername
      } else {
        this.errorMsg = response.message || '注册失败，请稍后再试'
      }
    } catch {
      this.errorMsg = '网络请求失败，请检查网络连接'
    } finally {
      this.loading = false
    }
  }

  private saveToken(token: string): void {
    try {
      const context = this.getUIContext().getHostContext()
      const store = preferences.getPreferencesSync(context, { name: 'health_family' })
      store.putSync(TOKEN_KEY, token)
      store.flushSync()
    } catch {
      console.error('[LoginPage] Token 存储失败')
    }
  }

  private saveUserInfo(user: object): void {
    try {
      const context = this.getUIContext().getHostContext()
      const store = preferences.getPreferencesSync(context, { name: 'health_family' })
      store.putSync(USER_INFO_KEY, JSON.stringify(user))
      store.flushSync()
    } catch {
      console.error('[LoginPage] 用户信息存储失败')
    }
  }

  private showToast(message: string): void {
    this.getUIContext().getPromptAction().showToast({
      message: message,
      duration: 2000,
    })
  }
}
