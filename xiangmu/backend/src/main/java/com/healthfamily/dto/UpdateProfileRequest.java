package com.healthfamily.dto;

import lombok.Data;
import lombok.NoArgsConstructor;
import lombok.AllArgsConstructor;

import java.math.BigDecimal;

@Data
@NoArgsConstructor
@AllArgsConstructor
public class UpdateProfileRequest {

    private String nickname;

    private Integer gender;

    private Integer age;

    private BigDecimal height;
}
