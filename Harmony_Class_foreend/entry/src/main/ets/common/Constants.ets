/**
 * 全局常量配置
 */

/** Mock 模式：true=本地模拟数据(无需后端)，false=连接真实后端 */
export const MOCK_MODE: boolean = false

/** 后端服务地址 */
export const BASE_URL: string = 'http://10.0.2.2:8080'

/** API 版本前缀 */
export const API_PREFIX: string = '/api/v1'

/** 完整 API 基础路径 */
export const API_BASE: string = BASE_URL + API_PREFIX

/** 请求超时时间（毫秒） */
export const HTTP_TIMEOUT: number = 15000

/** Token 存储 Key */
export const TOKEN_KEY: string = 'access_token'

/** 用户信息存储 Key */
export const USER_INFO_KEY: string = 'user_info'

/** 血压阈值 */
export class BloodPressureConfig {
  static readonly SYSTOLIC_MIN: number = 60
  static readonly SYSTOLIC_MAX: number = 250
  static readonly DIASTOLIC_MIN: number = 30
  static readonly DIASTOLIC_MAX: number = 180
  static readonly NORMAL_SYSTOLIC_MAX: number = 130
  static readonly NORMAL_DIASTOLIC_MAX: number = 85
  static readonly ELEVATED_SYSTOLIC_MAX: number = 139
  static readonly ELEVATED_DIASTOLIC_MAX: number = 89
}

/** 血糖阈值（mmol/L） */
export class BloodSugarConfig {
  static readonly MIN: number = 2.0
  static readonly MAX: number = 35.0
  static readonly FASTING_NORMAL_MAX: number = 6.1
  static readonly FASTING_HIGH_MAX: number = 6.9
  static readonly POSTPRANDIAL_MAX: number = 40.0
}

/** 体脂阈值 */
export class BodyFatConfig {
  static readonly WEIGHT_MIN: number = 20
  static readonly WEIGHT_MAX: number = 300
  static readonly FAT_RATE_MIN: number = 3
  static readonly FAT_RATE_MAX: number = 60
}
