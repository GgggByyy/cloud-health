/**
 * 个人中心页 — 占位
 * 将在阶段4实现
 */
@Entry
@Component
struct ProfilePage {
  @State message: string = '个人中心页（待实现）'

  build() {
    Column() {
      Text(this.message)
        .fontSize(20)
        .fontColor('#999999')
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
  }
}
