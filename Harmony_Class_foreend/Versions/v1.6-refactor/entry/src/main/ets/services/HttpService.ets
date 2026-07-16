import http from '@ohos.net.http'
import { BusinessError } from '@ohos.base'
import { ApiResponse } from '../models/ApiResponse'
import { API_BASE, HTTP_TIMEOUT, TOKEN_KEY } from '../common/Constants'
import { preferences } from '@kit.ArkData'
import { common } from '@kit.AbilityKit'

/**
 * HTTP 服务封装
 * 统一处理 Token、超时、JSON 解析、错误处理
 *
 * 使用前需调用 HttpService.init(context) 初始化上下文
 */
export class HttpService {
  private baseUrl: string = API_BASE
  private appContext: common.UIAbilityContext | null = null

  /**
   * 初始化服务，传入 AbilityContext
   * 应在 EntryAbility.onCreate() 中调用
   */
  init(context: common.UIAbilityContext): void {
    this.appContext = context
  }

  /**
   * GET 请求
   */
  async get<T>(path: string, params?: Record<string, string>): Promise<ApiResponse<T>> {
    let url = this.baseUrl + path
    if (params) {
      const query = this.buildQuery(params)
      url += '?' + query
    }
    return this.request<T>(http.RequestMethod.GET, url)
  }

  /**
   * POST 请求
   */
  async post<T>(path: string, body?: object): Promise<ApiResponse<T>> {
    return this.request<T>(http.RequestMethod.POST, this.baseUrl + path, body)
  }

  /**
   * PUT 请求
   */
  async put<T>(path: string, body?: object): Promise<ApiResponse<T>> {
    return this.request<T>(http.RequestMethod.PUT, this.baseUrl + path, body)
  }

  /**
   * DELETE 请求
   */
  async delete<T>(path: string): Promise<ApiResponse<T>> {
    return this.request<T>(http.RequestMethod.DELETE, this.baseUrl + path)
  }

  /**
   * 构建查询字符串
   */
  private buildQuery(params: Record<string, string>): string {
    const parts: string[] = []
    const keys = Object.keys(params)
    for (let i = 0; i < keys.length; i++) {
      const k = keys[i]
      const v = params[k]
      parts.push(encodeURIComponent(k) + '=' + encodeURIComponent(v))
    }
    return parts.join('&')
  }

  /**
   * 底层请求方法
   */
  private async request<T>(
    method: http.RequestMethod,
    url: string,
    body?: object
  ): Promise<ApiResponse<T>> {
    const httpRequest = http.createHttp()

    try {
      const token = this.getToken()

      const header: Record<string, string> = {
        'Content-Type': 'application/json',
      }

      if (token) {
        header['Authorization'] = 'Bearer ' + token
      }

      const requestOptions: http.HttpRequestOptions = {
        method: method,
        header: header,
        connectTimeout: HTTP_TIMEOUT,
        readTimeout: HTTP_TIMEOUT,
      }

      if (body) {
        requestOptions.extraData = JSON.stringify(body)
      }

      const response = await httpRequest.request(url, requestOptions)

      const resultStr = response.result as string
      if (!resultStr) {
        const emptyResp = new ApiResponse<T>({ code: -1, message: '服务器返回空数据', data: null })
        return emptyResp
      }

      const parsed = JSON.parse(resultStr) as ApiResponse<T>
      return parsed
    } catch (err) {
      const error = err as BusinessError
      console.error('[HttpService] ' + method + ' ' + url + ' 失败: ' + error.code + ' ' + error.message)
      const failResp = new ApiResponse<T>({
        code: -1,
        message: '网络请求失败: ' + (error.message || '未知错误'),
        data: null
      })
      return failResp
    } finally {
      httpRequest.destroy()
    }
  }

  /**
   * 从本地存储获取 Token
   */
  private getToken(): string {
    if (!this.appContext) {
      console.warn('[HttpService] 未初始化 context，无法读取 Token')
      return ''
    }
    try {
      const store = preferences.getPreferencesSync(this.appContext, { name: 'health_family' })
      const token: string = store.getSync(TOKEN_KEY, '') as string
      return token
    } catch {
      return ''
    }
  }
}

/** 全局单例 */
export const httpService = new HttpService()
