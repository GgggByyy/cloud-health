package com.healthfamily.dto;

import lombok.Data;
import lombok.NoArgsConstructor;
import lombok.AllArgsConstructor;

@Data
@NoArgsConstructor
@AllArgsConstructor
public class SharedMemberDTO {

    private Long memberId;
    private Long userId;
    private String name;
    private Integer gender;
    private Integer age;
    private String relation;
    private String chronicDisease;
    private String permissionType;
    private String ownerUsername;
}
