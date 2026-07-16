/**
 * 家庭成员实体
 */
export class FamilyMember {
  memberId: number = 0
  userId: number = 0
  name: string = ''
  gender: number = 0
  age: number | null = null
  relation: string = ''
  chronicDisease: string = ''

  constructor(memberId?: number, userId?: number, name?: string, gender?: number,
    age?: number | null, relation?: string, chronicDisease?: string) {
    if (memberId !== undefined) this.memberId = memberId
    if (userId !== undefined) this.userId = userId
    if (name !== undefined) this.name = name
    if (gender !== undefined) this.gender = gender
    if (age !== undefined) this.age = age
    if (relation !== undefined) this.relation = relation
    if (chronicDisease !== undefined) this.chronicDisease = chronicDisease
  }
}
