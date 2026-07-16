package com.healthfamily.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import com.fasterxml.jackson.annotation.JsonFormat;
import lombok.Data;
import lombok.NoArgsConstructor;
import lombok.AllArgsConstructor;

import java.time.LocalDateTime;

@Data
@NoArgsConstructor
@AllArgsConstructor
@TableName("share_permission")
public class SharePermission {

    @TableId(value = "share_id", type = IdType.AUTO)
    private Long shareId;

    @TableField("owner_user_id")
    private Long ownerUserId;

    @TableField("target_user_id")
    private Long targetUserId;

    @TableField("member_id")
    private Long memberId;

    @TableField("permission_type")
    private String permissionType;

    @TableField("created_at")
    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    private LocalDateTime createdAt;

    @TableField(exist = false)
    private String memberName;

    @TableField(exist = false)
    private String targetUsername;

    @TableField(exist = false)
    private String ownerUsername;
}
