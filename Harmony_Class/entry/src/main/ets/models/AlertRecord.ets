/**
 * 预警记录实体
 */
export class AlertRecord {
  alertId: number = 0
  memberId: number = 0
  recordId: number | null = null
  alertType: string = ''
  alertLevel: string = ''
  alertMessage: string = ''
  isRead: number = 0
  createdAt: string = ''

  constructor(alertId?: number, memberId?: number, recordId?: number, alertType?: string,
    alertLevel?: string, alertMessage?: string, isRead?: number, createdAt?: string) {
    if (alertId !== undefined) this.alertId = alertId
    if (memberId !== undefined) this.memberId = memberId
    if (recordId !== undefined) this.recordId = recordId
    if (alertType !== undefined) this.alertType = alertType
    if (alertLevel !== undefined) this.alertLevel = alertLevel
    if (alertMessage !== undefined) this.alertMessage = alertMessage
    if (isRead !== undefined) this.isRead = isRead
    if (createdAt !== undefined) this.createdAt = createdAt
  }
}
