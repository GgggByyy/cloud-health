import { BloodPressureConfig, BloodSugarConfig, BodyFatConfig } from './Constants'

/**
 * 数据校验工具类
 * 对血压、血糖、体脂录入数据做前端校验
 */

/** 校验结果 */
export class ValidationResult {
  isValid: boolean = true
  message: string = ''

  constructor(isValid: boolean, message: string = '') {
    this.isValid = isValid
    this.message = message
  }

  static success(): ValidationResult {
    return new ValidationResult(true, '')
  }

  static fail(msg: string): ValidationResult {
    return new ValidationResult(false, msg)
  }
}

/**
 * 校验血压数据
 * @param systolic  收缩压（高压）
 * @param diastolic 舒张压（低压）
 */
export function validateBloodPressure(systolic: number, diastolic: number): ValidationResult {
  if (isNaN(systolic) || isNaN(diastolic)) {
    return ValidationResult.fail('请输入有效的数值')
  }
  const minSys = BloodPressureConfig.SYSTOLIC_MIN
  const maxSys = BloodPressureConfig.SYSTOLIC_MAX
  if (systolic < minSys || systolic > maxSys) {
    return ValidationResult.fail('收缩压应在 ' + minSys + '~' + maxSys + ' mmHg 之间')
  }
  const minDia = BloodPressureConfig.DIASTOLIC_MIN
  const maxDia = BloodPressureConfig.DIASTOLIC_MAX
  if (diastolic < minDia || diastolic > maxDia) {
    return ValidationResult.fail('舒张压应在 ' + minDia + '~' + maxDia + ' mmHg 之间')
  }
  if (systolic <= diastolic) {
    return ValidationResult.fail('收缩压必须大于舒张压')
  }
  return ValidationResult.success()
}

/**
 * 校验血糖数据
 */
export function validateBloodSugar(value: number, isFasting: boolean): ValidationResult {
  if (isNaN(value)) {
    return ValidationResult.fail('请输入有效的数值')
  }
  const max = isFasting ? BloodSugarConfig.MAX : BloodSugarConfig.POSTPRANDIAL_MAX
  const min = BloodSugarConfig.MIN
  if (value < min || value > max) {
    return ValidationResult.fail('血糖值应在 ' + min + '~' + max + ' mmol/L 之间')
  }
  return ValidationResult.success()
}

/**
 * 校验体脂数据
 */
export function validateBodyFat(weight: number, fatRate: number): ValidationResult {
  if (isNaN(weight) || isNaN(fatRate)) {
    return ValidationResult.fail('请输入有效的数值')
  }
  const wMin = BodyFatConfig.WEIGHT_MIN
  const wMax = BodyFatConfig.WEIGHT_MAX
  if (weight < wMin || weight > wMax) {
    return ValidationResult.fail('体重应在 ' + wMin + '~' + wMax + ' kg 之间')
  }
  const fMin = BodyFatConfig.FAT_RATE_MIN
  const fMax = BodyFatConfig.FAT_RATE_MAX
  if (fatRate < fMin || fatRate > fMax) {
    return ValidationResult.fail('体脂率应在 ' + fMin + '%~' + fMax + '% 之间')
  }
  return ValidationResult.success()
}

/**
 * 校验非空字符串
 */
export function validateNotEmpty(value: string, fieldName: string): ValidationResult {
  if (!value || value.trim().length === 0) {
    return ValidationResult.fail(fieldName + '不能为空')
  }
  return ValidationResult.success()
}

/**
 * 校验密码长度
 */
export function validatePassword(password: string): ValidationResult {
  if (!password || password.length < 6) {
    return ValidationResult.fail('密码长度不能少于6位')
  }
  return ValidationResult.success()
}
