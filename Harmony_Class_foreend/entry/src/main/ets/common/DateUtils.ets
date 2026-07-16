/**
 * 日期格式化工具
 */

/**
 * 格式化日期为 yyyy-MM-dd
 */
export function formatDate(date: Date): string {
  const y = date.getFullYear()
  const m = String(date.getMonth() + 1).padStart(2, '0')
  const d = String(date.getDate()).padStart(2, '0')
  return `${y}-${m}-${d}`
}

/**
 * 格式化日期时间为 yyyy-MM-dd HH:mm:ss
 */
export function formatDateTime(date: Date): string {
  const y = date.getFullYear()
  const m = String(date.getMonth() + 1).padStart(2, '0')
  const d = String(date.getDate()).padStart(2, '0')
  const h = String(date.getHours()).padStart(2, '0')
  const min = String(date.getMinutes()).padStart(2, '0')
  const s = String(date.getSeconds()).padStart(2, '0')
  return `${y}-${m}-${d} ${h}:${min}:${s}`
}

/**
 * 获取本周起始日期（周一）
 */
export function getWeekStart(): Date {
  const now = new Date()
  const day = now.getDay()
  const diff = day === 0 ? 6 : day - 1
  now.setDate(now.getDate() - diff)
  now.setHours(0, 0, 0, 0)
  return now
}

/**
 * 获取本月起始日期
 */
export function getMonthStart(): Date {
  const now = new Date()
  now.setDate(1)
  now.setHours(0, 0, 0, 0)
  return now
}

/**
 * 解析 ISO 字符串为本地显示日期
 */
export function parseToLocalDate(isoString: string): string {
  if (!isoString) {
    return ''
  }
  const date = new Date(isoString)
  return formatDateTime(date)
}
