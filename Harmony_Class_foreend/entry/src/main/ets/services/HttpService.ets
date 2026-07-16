import { http } from '@kit.NetworkKit'
import { BusinessError } from '@kit.BasicServicesKit'
import { ApiResponse } from '../models/ApiResponse'
import { API_BASE, HTTP_TIMEOUT, TOKEN_KEY, MOCK_MODE } from '../common/Constants'
import { preferences } from '@kit.ArkData'
import { common } from '@kit.AbilityKit'
import { MockService } from './MockService'
import { hilog } from '@kit.PerformanceAnalysisKit'

const DOMAIN = 0x0001
const TAG = 'HttpService'

export class HttpService {
  private baseUrl: string = API_BASE
  private appContext: common.UIAbilityContext | null = null

  init(context: common.UIAbilityContext): void { this.appContext = context }

  async get<T>(path: string, params?: Record<string, string>): Promise<ApiResponse<T>> {
    let url = this.baseUrl + path
    if (params) { const q = this.buildQuery(params); url += '?' + q }
    return this.request<T>(http.RequestMethod.GET, url)
  }

  async post<T>(path: string, body?: object): Promise<ApiResponse<T>> {
    return this.request<T>(http.RequestMethod.POST, this.baseUrl + path, body)
  }

  async put<T>(path: string, body?: object): Promise<ApiResponse<T>> {
    return this.request<T>(http.RequestMethod.PUT, this.baseUrl + path, body)
  }

  async delete<T>(path: string): Promise<ApiResponse<T>> {
    return this.request<T>(http.RequestMethod.DELETE, this.baseUrl + path)
  }

  private buildQuery(params: Record<string, string>): string {
    const parts: string[] = []
    const keys = Object.keys(params)
    for (let i = 0; i < keys.length; i++) {
      const k = keys[i]; const v = params[k]
      parts.push(encodeURIComponent(k) + '=' + encodeURIComponent(v))
    }
    return parts.join('&')
  }

  private async request<T>(method: http.RequestMethod, url: string, body?: object): Promise<ApiResponse<T>> {
    // Mock 模式拦截
    if (MOCK_MODE) {
      const apiPath = url.replace(API_BASE, '')
      const methodStr = this.methodName(method)
      const result = MockService.handle(methodStr, apiPath, body) as ApiResponse<T>
      return result
    }

    const httpRequest = http.createHttp()
    try {
      const token = this.getToken()
      const header: Record<string, string> = { 'Content-Type': 'application/json' }
      if (token) { header['Authorization'] = 'Bearer ' + token }

      const opts: http.HttpRequestOptions = {
        method: method, header: header, connectTimeout: HTTP_TIMEOUT, readTimeout: HTTP_TIMEOUT,
        expectDataType: http.HttpDataType.STRING
      }
      if (body) { opts.extraData = JSON.stringify(body) }

      console.info('[HttpService] Request: ' + url)
      hilog.info(DOMAIN, TAG, 'Request: %{public}s', url)
      const response = await httpRequest.request(url, opts)
      console.info('[HttpService] Response code: ' + response.responseCode)
      hilog.info(DOMAIN, TAG, 'Response code: %{public}d', response.responseCode)
      const resultStr = response.result as string
      if (!resultStr) { return new ApiResponse<T>({ code: -1, message: '空响应', data: null }) }
      return JSON.parse(resultStr) as ApiResponse<T>
    } catch (err) {
      const error = err as BusinessError
      console.error('[HttpService] Network error: code=' + error.code + ' msg=' + (error.message || 'unknown'))
      hilog.error(DOMAIN, TAG, 'Network error: code=%{public}d msg=%{public}s', error.code, error.message || '未知')
      return new ApiResponse<T>({ code: -1, message: '网络错误: ' + (error.message || '未知'), data: null })
    } finally {
      httpRequest.destroy()
    }
  }

  private getToken(): string {
    if (!this.appContext) return ''
    try {
      const store = preferences.getPreferencesSync(this.appContext, { name: 'health_family' })
      return store.getSync(TOKEN_KEY, '') as string
    } catch { return '' }
  }

  private methodName(method: http.RequestMethod): string {
    if (method === http.RequestMethod.GET) return 'GET'
    if (method === http.RequestMethod.POST) return 'POST'
    if (method === http.RequestMethod.PUT) return 'PUT'
    if (method === http.RequestMethod.DELETE) return 'DELETE'
    return 'GET'
  }
}

export const httpService = new HttpService()
