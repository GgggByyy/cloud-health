import { ShareService } from '../services/ApiService'
import { ShareInfo } from '../services/ApiService'

/**
 * 共享管理页
 */
@Entry
@Component
struct SharePage {
  @State currentTab: number = 0
  @State myShared: ShareInfo[] = []
  @State sharedToMe: ShareInfo[] = []
  @State loading: boolean = false

  aboutToAppear(): void {
    this.loadData()
  }

  build() {
    Column() {
      Row() {
        Button('← 返回')
          .fontSize(14)
          .backgroundColor('#00000000')
          .fontColor('#1890FF')
          .onClick(() => {
            this.getUIContext().getRouter().back()
          })
        Blank()
        Text('共享管理')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
        Blank()
        // 添加共享按钮
        Button('+ 添加')
          .fontSize(14)
          .fontColor('#1890FF')
          .backgroundColor('#00000000')
          .onClick(() => {
            this.showAddShareDialog()
          })
      }
      .width('100%')
      .padding(16)
      .margin({ top: 24 })

      // Tab切换
      Row({ space: 0 }) {
        Text('我共享的')
          .fontSize(15)
          .fontWeight(this.currentTab === 0 ? FontWeight.Bold : FontWeight.Normal)
          .fontColor(this.currentTab === 0 ? '#1890FF' : '#999999')
          .padding({ bottom: 12 })
          .layoutWeight(1)
          .textAlign(TextAlign.Center)
          .onClick(() => { this.currentTab = 0 })

        Text('共享给我的')
          .fontSize(15)
          .fontWeight(this.currentTab === 1 ? FontWeight.Bold : FontWeight.Normal)
          .fontColor(this.currentTab === 1 ? '#1890FF' : '#999999')
          .padding({ bottom: 12 })
          .layoutWeight(1)
          .textAlign(TextAlign.Center)
          .onClick(() => { this.currentTab = 1 })
      }
      .width('100%')
      .padding({ left: 16, right: 16 })
      .border({ width: { bottom: 1 }, color: '#E8E8E8' })

      // 列表区域
      if (this.currentTab === 0) {
        this.buildMySharedList()
      } else {
        this.buildSharedToMeList()
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }

  @Builder
  buildMySharedList() {
    if (this.myShared.length === 0) {
      Column() {
        Text('暂无共享记录')
          .fontSize(15)
          .fontColor('#999999')
          .margin({ top: 80 })
        Text('点击右上角"+"添加共享')
          .fontSize(13)
          .fontColor('#CCCCCC')
          .margin({ top: 8 })
      }
      .width('100%')
      .layoutWeight(1)
    } else {
      List({ space: 10 }) {
        ForEach(this.myShared, (item: ShareInfo) => {
          ListItem() {
            Row() {
              Column() {
                Text(item.memberName || '成员')
                  .fontSize(16)
                  .fontWeight(FontWeight.Medium)
                  .fontColor('#333333')
                Text('共享给：' + (item.targetUsername || ''))
                  .fontSize(12)
                  .fontColor('#999999')
                  .margin({ top: 4 })
                Text('权限：' + (item.permissionType === 'read' ? '只读' : '可编辑'))
                  .fontSize(12)
                  .fontColor('#999999')
                  .margin({ top: 2 })
              }
              .alignItems(HorizontalAlign.Start)

              Blank()

              Button('取消共享')
                .fontSize(12)
                .fontColor('#FF4D4F')
                .backgroundColor('#FFF1F0')
                .borderRadius(6)
                .height(32)
                .onClick(() => {
                  this.showCancelDialog(item)
                })
            }
            .width('100%')
            .padding(14)
            .borderRadius(10)
            .backgroundColor(Color.White)
          }
        }, (item: ShareInfo) => String(item.shareId))
      }
      .layoutWeight(1)
      .padding({ left: 16, right: 16, top: 12 })
    }
  }

  @Builder
  buildSharedToMeList() {
    if (this.sharedToMe.length === 0) {
      Column() {
        Text('暂无他人共享给您')
          .fontSize(15)
          .fontColor('#999999')
          .margin({ top: 80 })
      }
      .width('100%')
      .layoutWeight(1)
    } else {
      List({ space: 10 }) {
        ForEach(this.sharedToMe, (item: ShareInfo) => {
          ListItem() {
            Row() {
              Column() {
                Text(item.memberName || '成员')
                  .fontSize(16)
                  .fontWeight(FontWeight.Medium)
                  .fontColor('#333333')
                Text('来自：' + (item.ownerUsername || ''))
                  .fontSize(12)
                  .fontColor('#999999')
                  .margin({ top: 4 })
                Text('权限：' + (item.permissionType === 'read' ? '只读' : '可编辑'))
                  .fontSize(12)
                  .fontColor('#999999')
                  .margin({ top: 2 })
              }
              .alignItems(HorizontalAlign.Start)

              Blank()

              Text('查看数据 ›')
                .fontSize(13)
                .fontColor('#1890FF')
            }
            .width('100%')
            .padding(14)
            .borderRadius(10)
            .backgroundColor(Color.White)
          }
        }, (item: ShareInfo) => String(item.shareId))
      }
      .layoutWeight(1)
      .padding({ left: 16, right: 16, top: 12 })
    }
  }

  // ========== 对话框 ==========

  private showAddShareDialog(): void {
    // 使用系统 AlertDialog — 简化版：直接执行预置操作
    // 完整版需要自定义弹窗输入用户名/选择成员/选择权限
    // 此处演示基础流程
    this.getUIContext().showAlertDialog({
      title: '添加共享',
      message: '请输入对方用户名、选择成员和权限（完整功能需自定义对话框）',
      primaryButton: { value: '知道了', action: () => {} },
    })
  }

  private showCancelDialog(item: ShareInfo): void {
    this.getUIContext().showAlertDialog({
      title: '确认取消',
      message: '确定要取消对 ' + (item.targetUsername || '该用户') + ' 的共享吗？',
      primaryButton: { value: '确定', action: () => { this.cancelShare(item) } },
      secondaryButton: { value: '取消', action: () => {} },
    })
  }

  // ========== 数据操作 ==========

  private async cancelShare(item: ShareInfo): Promise<void> {
    try {
      await ShareService.cancel(item.shareId)
      this.loadMyShared()
    } catch (err) {
      // 静默处理
    }
  }

  private async loadData(): Promise<void> {
    this.loadMyShared()
    this.loadSharedToMe()
  }

  private async loadMyShared(): Promise<void> {
    try {
      const response = await ShareService.getMyShared()
      if (response.isSuccess() && response.data) {
        this.myShared = response.data
      }
    } catch (err) {
      // 静默处理
    }
  }

  private async loadSharedToMe(): Promise<void> {
    try {
      const response = await ShareService.getSharedToMe()
      if (response.isSuccess() && response.data) {
        this.sharedToMe = response.data
      }
    } catch (err) {
      // 静默处理
    }
  }
}
