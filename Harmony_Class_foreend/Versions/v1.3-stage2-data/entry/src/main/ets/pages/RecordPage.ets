/**
 * 数据录入页 — 占位
 * 将在阶段2实现
 */
@Entry
@Component
struct RecordPage {
  @State message: string = '数据录入页（待实现）'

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
