import { httpService } from './HttpService'
import { ApiResponse, PageResponse } from '../models/ApiResponse'
import { User } from '../models/User'
import { FamilyMember } from '../models/FamilyMember'
import { HealthRecord } from '../models/HealthRecord'
import { AlertRecord } from '../models/AlertRecord'
import { SharedMember } from '../models/SharedMember'

// ========== 请求/响应辅助类 ==========

/** 登录响应 */
export class LoginResponse {
  token: string = ''
  user: User = new User()

  constructor(token?: string, user?: User) {
    if (token) this.token = token
    if (user) this.user = user
  }
}

/** 注册/修改密码请求 */
export class AuthBody {
  username: string = ''
  password: string = ''
  phone: string = ''

  constructor(username?: string, password?: string, phone?: string) {
    if (username) this.username = username
    if (password) this.password = password
    if (phone) this.phone = phone
  }
}

/** 修改密码请求 */
export class ChangePasswordBody {
  oldPassword: string = ''
  newPassword: string = ''

  constructor(oldPassword?: string, newPassword?: string) {
    if (oldPassword) this.oldPassword = oldPassword
    if (newPassword) this.newPassword = newPassword
  }
}

/** 修改资料请求 */
export class UpdateProfileBody {
  nickname: string = ''
  gender: number = 0
  age: number | null = null
  height: number | null = null

  constructor(nickname?: string, gender?: number, age?: number | null, height?: number | null) {
    if (nickname !== undefined) this.nickname = nickname
    if (gender !== undefined) this.gender = gender
    if (age !== undefined) this.age = age
    if (height !== undefined) this.height = height
  }
}

/** 查询参数 */
export class QueryParams {
  private values: Map<string, string> = new Map()

  set(key: string, value: string): void {
    this.values.set(key, value)
  }

  toRecord(): Record<string, string> {
    const result: Record<string, string> = {}
    const entries = this.values.entries()
    // Map.forEach avoids destructuring
    this.values.forEach((v: string, k: string) => {
      result[k] = v
    })
    return result
  }
}

/** 共享信息 */
export class ShareInfo {
  shareId: number = 0
  ownerUserId: number = 0
  targetUserId: number = 0
  memberId: number = 0
  permissionType: string = ''
  createdAt: string = ''
  memberName: string = ''
  targetUsername: string = ''
  ownerUsername: string = ''
}

/** 健康数据统计 */
export class HealthStats {
  avg: number = 0
  max: number = 0
  min: number = 0
  count: number = 0
}

/** 共享请求体 */
export class ShareBody {
  targetUsername: string = ''
  memberId: number = 0
  permissionType: string = ''

  constructor(targetUsername?: string, memberId?: number, permissionType?: string) {
    if (targetUsername) this.targetUsername = targetUsername
    if (memberId !== undefined) this.memberId = memberId
    if (permissionType) this.permissionType = permissionType
  }
}

// ========== 用户模块 ==========

export class UserService {
  static async register(username: string, password: string, phone: string): Promise<ApiResponse<User>> {
    const body = new AuthBody(username, password, phone)
    return httpService.post<User>('/user/register', body)
  }

  static async login(username: string, password: string): Promise<ApiResponse<LoginResponse>> {
    const body = new AuthBody(username, password, '')
    return httpService.post<LoginResponse>('/user/login', body)
  }

  static async getInfo(): Promise<ApiResponse<User>> {
    return httpService.get<User>('/user/info')
  }

  static async updateProfile(nickname: string, gender: number,
    age: number | null, height: number | null): Promise<ApiResponse<User>> {
    const body = new UpdateProfileBody(nickname, gender, age, height)
    return httpService.put<User>('/user/profile', body)
  }

  static async changePassword(oldPassword: string, newPassword: string): Promise<ApiResponse<null>> {
    const body = new ChangePasswordBody(oldPassword, newPassword)
    return httpService.put('/user/password', body)
  }
}

// ========== 家庭成员模块 ==========

export class MemberService {
  static async getList(): Promise<ApiResponse<FamilyMember[]>> {
    return httpService.get<FamilyMember[]>('/member/list')
  }

  static async getSharedToMe(): Promise<ApiResponse<SharedMember[]>> {
    return httpService.get<SharedMember[]>('/member/shared-to-me')
  }

  static async add(member: FamilyMember): Promise<ApiResponse<FamilyMember>> {
    return httpService.post<FamilyMember>('/member', member)
  }

  static async update(memberId: number, member: FamilyMember): Promise<ApiResponse<FamilyMember>> {
    return httpService.put<FamilyMember>('/member/' + memberId, member)
  }

  static async delete(memberId: number): Promise<ApiResponse<null>> {
    return httpService.delete('/member/' + memberId)
  }
}

// ========== 健康记录模块 ==========

export class RecordService {
  static async add(record: HealthRecord): Promise<ApiResponse<HealthRecord>> {
    return httpService.post<HealthRecord>('/record', record)
  }

  static async getList(memberId: number, recordType: string,
    startDate: string, endDate: string, page: number, size: number): Promise<ApiResponse<PageResponse<HealthRecord>>> {
    const params = new QueryParams()
    params.set('memberId', String(memberId))
    params.set('page', String(page))
    params.set('size', String(size))
    if (recordType) params.set('recordType', recordType)
    if (startDate) params.set('startDate', startDate)
    if (endDate) params.set('endDate', endDate)
    return httpService.get('/record/list', params.toRecord())
  }

  static async update(recordId: number, record: HealthRecord): Promise<ApiResponse<HealthRecord>> {
    return httpService.put<HealthRecord>('/record/' + recordId, record)
  }

  static async delete(recordId: number): Promise<ApiResponse<null>> {
    return httpService.delete('/record/' + recordId)
  }

  static async getStats(memberId: number, recordType: string,
    period: string): Promise<ApiResponse<HealthStats>> {
    const params = new QueryParams()
    params.set('memberId', String(memberId))
    params.set('recordType', recordType)
    params.set('period', period)
    return httpService.get<HealthStats>('/record/stats', params.toRecord())
  }
}

// ========== 预警模块 ==========

export class AlertService {
  static async getList(memberId: number, isRead: number,
    page: number, size: number): Promise<ApiResponse<PageResponse<AlertRecord>>> {
    const params = new QueryParams()
    params.set('page', String(page))
    params.set('size', String(size))
    if (memberId >= 0) params.set('memberId', String(memberId))
    if (isRead >= 0) params.set('isRead', String(isRead))
    return httpService.get('/alert/list', params.toRecord())
  }

  static async markRead(alertId: number): Promise<ApiResponse<null>> {
    return httpService.put('/alert/' + alertId + '/read')
  }

  static async getUnreadCount(memberId?: number): Promise<ApiResponse<number>> {
    const params: Record<string, string> = {}
    if (memberId !== undefined && memberId >= 0) params['memberId'] = String(memberId)
    return httpService.get<number>('/alert/unread-count', params)
  }
}

// ========== 共享模块 ==========

export class ShareService {
  static async share(targetUsername: string, memberId: number,
    permissionType: string): Promise<ApiResponse<ShareInfo>> {
    const body = new ShareBody(targetUsername, memberId, permissionType)
    return httpService.post<ShareInfo>('/share', body)
  }

  static async getMyShared(): Promise<ApiResponse<ShareInfo[]>> {
    return httpService.get<ShareInfo[]>('/share/my-shared')
  }

  static async getSharedToMe(): Promise<ApiResponse<ShareInfo[]>> {
    return httpService.get<ShareInfo[]>('/share/shared-to-me')
  }

  static async cancel(shareId: number): Promise<ApiResponse<null>> {
    return httpService.delete('/share/' + shareId)
  }
}
