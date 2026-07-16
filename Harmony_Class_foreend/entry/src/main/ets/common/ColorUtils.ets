/**
 * 深色模式工具函数
 * AppStorage 为 ArkUI 全局单例，无需显式导入
 */

/** 当前是否为深色模式 */
export function isDarkMode(): boolean {
  const mode: number = AppStorage.get<number>('currentColorMode') ?? 0
  return mode === 1
}
