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
      const query = Object.entries(params)
        .map(([k, v]) => `${encodeURIComponent(k)}=${encodeURIComponent(v)}`)
        .join('&')
      url += '?' + query
    }
    return this.request<T>('GET', url)
  }

  /**
   * POST 请求
   */
  async post<T>(path: string, body?: object): Promise<ApiResponse<T>> {
    return this.request<T>('POST', this.baseUrl + path, body)
  }

  /**
   * PUT 请求
   */
  async put<T>(path: string, body?: object): Promise<ApiResponse<T>> {
    return this.request<T>('PUT', this.baseUrl + path, body)
  }

  /**
   * DELETE 请求
   */
  async delete<T>(path: string): Promise<ApiResponse<T>> {
    return this.request<T>('DELETE', this.baseUrl + path)
  }

  /**
   * 底层请求方法
   */
  private async request<T>(method: string, url: string, body?: object): Promise<ApiResponse<T>> {
    const httpRequest = http.createHttp()

    try {
      const token = await this.getToken()

      const requestOptions: http.HttpRequestOptions = {
        method: method as http.RequestMethod,
        header: {
          'Content-Type': 'application/json',
        },
        connectTimeout: HTTP_TIMEOUT,
        readTimeout: HTTP_TIMEOUT,
      }

      if (token) {
        requestOptions.header!['Authorization'] = `Bearer ${token}`
      }

      if (body) {
        requestOptions.extraData = JSON.stringify(body)
      }

      const response = await httpRequest.request(url, requestOptions)

      const resultStr = response.result as string
      if (!resultStr) {
        return { code: -1, message: '服务器返回空数据', data: null } as ApiResponse<T>
      }

      const apiResponse: ApiResponse<T> = JSON.parse(resultStr)
      return apiResponse
    } catch (err) {
      const error = err as BusinessError
      console.error(`[HttpService] ${method} ${url} 失败:`, error.code, error.message)
      return {
        code: -1,
        message: `网络请求失败: ${error.message || '未知错误'}`,
        data: null
      } as ApiResponse<T>
    } finally {
      httpRequest.destroy()
    }
  }

  /**
   * 从本地存储获取 Token
   */
  private async getToken(): Promise<string> {
    if (!this.appContext) {
      console.warn('[HttpService] 未初始化 context，无法读取 Token')
      return ''
    }
    try {
      const store = await preferences.getPreferences(this.appContext, 'health_family')
      const token = await store.get(TOKEN_KEY, '')
      return token as string
    } catch {
      return ''
    }
  }
}

/** 全局单例 */
export const httpService = new HttpService()
