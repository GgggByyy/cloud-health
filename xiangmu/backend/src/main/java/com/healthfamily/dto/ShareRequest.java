package com.healthfamily.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import lombok.Data;
import lombok.NoArgsConstructor;
import lombok.AllArgsConstructor;

@Data
@NoArgsConstructor
@AllArgsConstructor
public class ShareRequest {

    @NotBlank(message = "目标用户名不能为空")
    private String targetUsername;

    @NotNull(message = "成员ID不能为空")
    private Long memberId;

    @NotBlank(message = "权限类型不能为空")
    private String permissionType;
}
