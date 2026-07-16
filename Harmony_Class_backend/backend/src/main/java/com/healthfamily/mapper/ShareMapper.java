package com.healthfamily.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.healthfamily.entity.SharePermission;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;

import java.util.List;

@Mapper
public interface ShareMapper extends BaseMapper<SharePermission> {

    @Select("SELECT sp.*, fm.name as member_name, u.username as target_username " +
            "FROM share_permission sp " +
            "LEFT JOIN family_member fm ON sp.member_id = fm.member_id " +
            "LEFT JOIN user u ON sp.target_user_id = u.user_id " +
            "WHERE sp.owner_user_id = #{ownerUserId}")
    List<SharePermission> findMyShared(@Param("ownerUserId") Long ownerUserId);

    @Select("SELECT sp.*, fm.name as member_name, u.username as owner_username " +
            "FROM share_permission sp " +
            "LEFT JOIN family_member fm ON sp.member_id = fm.member_id " +
            "LEFT JOIN user u ON sp.owner_user_id = u.user_id " +
            "WHERE sp.target_user_id = #{targetUserId}")
    List<SharePermission> findSharedToMe(@Param("targetUserId") Long targetUserId);
}
