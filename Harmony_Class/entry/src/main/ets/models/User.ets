/**
 * 用户实体
 */
export class User {
  userId: number = 0
  username: string = ''
  phone: string = ''
  nickname: string = ''
  gender: number = 0
  age: number | null = null
  height: number | null = null
  createdAt: string = ''

  constructor(userId?: number, username?: string, phone?: string, nickname?: string,
    gender?: number, age?: number | null, height?: number | null, createdAt?: string) {
    if (userId !== undefined) this.userId = userId
    if (username !== undefined) this.username = username
    if (phone !== undefined) this.phone = phone
    if (nickname !== undefined) this.nickname = nickname
    if (gender !== undefined) this.gender = gender
    if (age !== undefined) this.age = age
    if (height !== undefined) this.height = height
    if (createdAt !== undefined) this.createdAt = createdAt
  }
}
