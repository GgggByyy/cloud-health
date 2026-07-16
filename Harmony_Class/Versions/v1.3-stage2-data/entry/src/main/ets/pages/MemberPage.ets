/**
 * 家庭成员管理页 — 占位
 * 将在阶段2实现
 */
@Entry
@Component
struct MemberPage {
  @State message: string = '家庭成员管理页（待实现）'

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
