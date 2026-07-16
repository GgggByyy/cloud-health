/**
 * 统一 API 响应模型
 * 后端返回格式: { code: number, message: string, data: T }
 */
export class ApiResponse<T> {
  code: number = 0
  message: string = ''
  data: T | null = null

  /** 请求是否成功（code === 200） */
  isSuccess(): boolean {
    return this.code === 200
  }

  constructor(data?: ApiResponseInit<T>) {
    if (data) {
      this.code = data.code || 0
      this.message = data.message || ''
      this.data = data.data !== undefined ? data.data : null
    }
  }
}

/** ApiResponse 构造参数 */
interface ApiResponseInit<T> {
  code?: number
  message?: string
  data?: T | null
}

/** 分页响应 */
export class PageResponse<T> {
  total: number = 0
  records: T[] = []
  page: number = 1
  size: number = 10
}
