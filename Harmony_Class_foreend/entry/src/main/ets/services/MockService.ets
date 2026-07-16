import { ApiResponse, PageResponse } from '../models/ApiResponse'
import { User } from '../models/User'
import { FamilyMember } from '../models/FamilyMember'
import { HealthRecord } from '../models/HealthRecord'
import { AlertRecord } from '../models/AlertRecord'
import { ShareInfo, LoginResponse } from '../services/ApiService'

export class MockService {
  static records: HealthRecord[] = []
  static loaded: boolean = false

  static handle(method: string, path: string, body?: object): ApiResponse<Object> {
    if (!MockService.loaded) { MockService.init(); MockService.loaded = true }

    let rsp: ApiResponse<Object> | null = null

    // 用户
    if (path === '/user/login' && method === 'POST') rsp = MockService.ok(MockService.mockLogin())
    else if (path === '/user/register' && method === 'POST') rsp = MockService.okNull()
    else if (path === '/user/info' && method === 'GET') rsp = MockService.ok(MockService.mockUser())
    else if (path === '/user/profile' && method === 'PUT') rsp = MockService.ok(body as Object)

    // 成员
    else if (path === '/member/list' && method === 'GET') rsp = MockService.ok(MockService.mockMembers())
    else if (path === '/member' && method === 'POST') rsp = MockService.ok(body as Object)
    else if (path.startsWith('/member/') && method === 'PUT') rsp = MockService.ok(body as Object)
    else if (path.startsWith('/member/') && method === 'DELETE') rsp = MockService.okNull()

    // 记录
    else if (path === '/record' && method === 'POST') { MockService.addMockRecord(body); rsp = MockService.ok(body as Object) }
    else if (path.startsWith('/record/list') && method === 'GET') rsp = MockService.ok(MockService.mockRecords(path))
    else if (path.startsWith('/record/stats') && method === 'GET') rsp = MockService.ok(MockService.mockStats())
    else if (path.startsWith('/record/') && method === 'PUT') rsp = MockService.ok(body as Object)
    else if (path.startsWith('/record/') && method === 'DELETE') rsp = MockService.okNull()

    // 预警
    else if (path.startsWith('/alert/list') && method === 'GET') rsp = MockService.ok(MockService.mockAlerts())
    else if (path.startsWith('/alert/unread-count') && method === 'GET') rsp = MockService.ok(2)
    else if (path.includes('/alert/') && path.endsWith('/read') && method === 'PUT') rsp = MockService.okNull()

    // 共享
    else if (path === '/share/my-shared' && method === 'GET') rsp = MockService.ok(MockService.mockShares())
    else if (path === '/share/shared-to-me' && method === 'GET') rsp = MockService.ok([] as ShareInfo[])
    else if (path === '/share' && method === 'POST') rsp = MockService.okNull()
    else if (path.startsWith('/share/') && method === 'DELETE') rsp = MockService.okNull()

    if (rsp === null) rsp = MockService.fail('未知: ' + path)
    return rsp
  }

  // ======== 数据 ========

  static init(): void {
    const now = new Date()
    const p = (n: number): string => String(n).padStart(2, '0')
    const dt = (off: number): string => {
      const d = new Date(now); d.setDate(d.getDate() - off)
      return d.getFullYear() + '-' + p(d.getMonth() + 1) + '-' + p(d.getDate()) + ' 08:00'
    }
    const add = (mid: number, type: string, v1: number, v2: number, day: number): void => {
      const rec = new HealthRecord()
      rec.recordId = MockService.records.length + 1; rec.memberId = mid
      rec.recordType = type; rec.value1 = v1; rec.value2 = v2; rec.recordTime = dt(day)
      MockService.records.push(rec)
    }
    for (let i = 0; i < 7; i++) { add(1, 'blood_pressure', 118 + i % 3, 76 + i % 3, i); add(1, 'blood_sugar', 5.2 + i * 0.05, 0, i) }
    for (let i = 0; i < 7; i++) { add(2, 'blood_pressure', 148 + i, 93 + i, i) }
    for (let i = 0; i < 7; i++) { add(3, 'blood_sugar', 7.5 + i * 0.2, 0, i) }
  }

  static mockUser(): User {
    const u = new User(); u.userId = 1; u.username = 'debug'; u.nickname = '测试'; u.phone = '13800000000'; u.gender = 1; u.age = 30; u.height = 170
    return u
  }

  static mockMembers(): FamilyMember[] {
    const m1 = new FamilyMember(); m1.memberId = 1; m1.name = '本人'; m1.gender = 1; m1.age = 30; m1.relation = '本人'
    const m2 = new FamilyMember(); m2.memberId = 2; m2.name = '父亲'; m2.gender = 1; m2.age = 65; m2.relation = '父亲'; m2.chronicDisease = '高血压'
    const m3 = new FamilyMember(); m3.memberId = 3; m3.name = '母亲'; m3.gender = 2; m3.age = 62; m3.relation = '母亲'; m3.chronicDisease = '高血糖'
    return [m1, m2, m3]
  }

  static mockShares(): ShareInfo[] {
    const s = new ShareInfo(); s.shareId = 1; s.ownerUserId = 1; s.targetUserId = 2; s.memberId = 2; s.memberName = '父亲'; s.permissionType = 'read'; s.targetUsername = 'wife'; s.ownerUsername = 'debug'
    return [s]
  }

  static mockLogin(): LoginResponse {
    return new LoginResponse('mock_token_abc123', MockService.mockUser())
  }

  static mockRecords(path: string): PageResponse<HealthRecord> {
    const getp = (key: string): string | null => {
      const idx = path.indexOf(key + '=')
      if (idx < 0) return null
      const vs = idx + key.length + 1; const end = path.indexOf('&', vs)
      return end > 0 ? path.substring(vs, end) : path.substring(vs)
    }
    let arr = MockService.records
    const mid = getp('memberId')
    if (mid) { const midNum = Number(mid); const tmp: HealthRecord[] = []; for (let i = 0; i < arr.length; i++) { if (arr[i].memberId === midNum) tmp.push(arr[i]) }; arr = tmp }
    const type = getp('recordType')
    if (type && type.length > 0) { const tmp: HealthRecord[] = []; for (let i = 0; i < arr.length; i++) { if (arr[i].recordType === type) tmp.push(arr[i]) }; arr = tmp }
    const resp = new PageResponse<HealthRecord>(); resp.records = arr; resp.total = arr.length; resp.page = 1; resp.size = 50
    return resp
  }

  static mockAlerts(): PageResponse<AlertRecord> {
    const a1 = new AlertRecord(); a1.alertId = 1; a1.memberId = 2; a1.alertType = 'high'; a1.alertLevel = 'medium'; a1.alertMessage = '父亲血压偏高: 152/97'; a1.isRead = 0; a1.createdAt = '2025-07-13'
    const a2 = new AlertRecord(); a2.alertId = 2; a2.memberId = 3; a2.alertType = 'high'; a2.alertLevel = 'high'; a2.alertMessage = '母亲血糖偏高: 8.2 mmol/L'; a2.isRead = 0; a2.createdAt = '2025-07-13'
    const resp = new PageResponse<AlertRecord>(); resp.records = [a1, a2]; resp.total = 2
    return resp
  }

  static mockStats(): Object {
    const s: Record<string, number> = { 'avg': 118, 'max': 135, 'min': 105, 'count': 7 }
    return s as Object
  }

  static addMockRecord(body?: object): void {
    if (!body) return
    const b = body as Record<string, Object>
    const rec = new HealthRecord()
    rec.recordId = Date.now(); rec.memberId = Number(b['memberId']); rec.recordType = b['recordType'] as string
    rec.value1 = Number(b['value1']); rec.value2 = Number(b['value2'] || 0)
    rec.recordTime = b['recordTime'] as string; rec.note = (b['note'] as string) || ''
    MockService.records.unshift(rec)
  }

  // ======== 响应工厂 ========
  static ok(data: Object): ApiResponse<Object> {
    const r = new ApiResponse<Object>({ code: 200, message: 'success', data: data })
    return r
  }
  static okNull(): ApiResponse<Object> {
    const r = new ApiResponse<Object>({ code: 200, message: 'success', data: null })
    return r
  }
  static fail(msg: string): ApiResponse<Object> {
    const r = new ApiResponse<Object>({ code: 500, message: msg, data: null })
    return r
  }
}
