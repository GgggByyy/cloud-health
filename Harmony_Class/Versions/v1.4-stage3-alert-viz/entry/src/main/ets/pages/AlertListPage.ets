/**
 * 预警记录列表页 — 占位
 * 将在阶段3实现
 */
@Entry
@Component
struct AlertListPage {
  @State message: string = '预警记录页（待实现）'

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
