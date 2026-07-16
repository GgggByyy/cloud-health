/**
 * 健康记录实体
 */
export class HealthRecord {
  recordId: number = 0
  memberId: number = 0
  recordType: string = ''
  value1: number = 0
  value2: number = 0
  recordTime: string = ''
  note: string = ''

  constructor(recordId?: number, memberId?: number, recordType?: string,
    value1?: number, value2?: number, recordTime?: string, note?: string) {
    if (recordId !== undefined) this.recordId = recordId
    if (memberId !== undefined) this.memberId = memberId
    if (recordType !== undefined) this.recordType = recordType
    if (value1 !== undefined) this.value1 = value1
    if (value2 !== undefined) this.value2 = value2
    if (recordTime !== undefined) this.recordTime = recordTime
    if (note !== undefined) this.note = note
  }
}
