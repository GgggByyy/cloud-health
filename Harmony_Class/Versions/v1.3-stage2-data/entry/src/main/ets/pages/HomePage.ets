/**
 * 首页仪表盘 — 占位
 * 将在阶段2实现
 */
@Entry
@Component
struct HomePage {
  @State message: string = '首页仪表盘（待实现）'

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
