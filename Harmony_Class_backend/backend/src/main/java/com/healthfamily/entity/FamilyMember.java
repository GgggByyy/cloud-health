package com.healthfamily.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import lombok.NoArgsConstructor;
import lombok.AllArgsConstructor;

@Data
@NoArgsConstructor
@AllArgsConstructor
@TableName("family_member")
public class FamilyMember {

    @TableId(value = "member_id", type = IdType.AUTO)
    private Long memberId;

    @TableField("user_id")
    private Long userId;

    @TableField("name")
    private String name;

    @TableField("gender")
    private Integer gender;

    @TableField("age")
    private Integer age;

    @TableField("relation")
    private String relation;

    @TableField("chronic_disease")
    private String chronicDisease;
}
