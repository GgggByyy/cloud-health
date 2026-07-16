package com.healthfamily.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.healthfamily.entity.FamilyMember;
import org.apache.ibatis.annotations.Mapper;

@Mapper
public interface MemberMapper extends BaseMapper<FamilyMember> {
}
