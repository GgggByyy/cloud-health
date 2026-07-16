/**
 * 数据详情/趋势图页 — 占位
 * 将在阶段3实现
 */
@Entry
@Component
struct DataDetailPage {
  @State message: string = '数据详情页（待实现）'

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
