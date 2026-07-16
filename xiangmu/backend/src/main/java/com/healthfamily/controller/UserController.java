package com.healthfamily.controller;

import com.healthfamily.dto.ApiResponse;
import com.healthfamily.dto.ChangePasswordRequest;
import com.healthfamily.dto.LoginRequest;
import com.healthfamily.dto.RegisterRequest;
import com.healthfamily.dto.UpdateProfileRequest;
import com.healthfamily.entity.User;
import com.healthfamily.service.UserService;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

@RestController
@RequestMapping("/api/v1/user")
public class UserController {

    @Autowired
    private UserService userService;

    @PostMapping("/register")
    public ApiResponse<User> register(@Valid @RequestBody RegisterRequest request) {
        User user = userService.register(request);
        return ApiResponse.success(user);
    }

    @PostMapping("/login")
    public ApiResponse<Map<String, Object>> login(@Valid @RequestBody LoginRequest request) {
        Map<String, Object> result = userService.login(request);
        return ApiResponse.success(result);
    }
    @GetMapping("/info")
    public ApiResponse<User> getInfo(HttpServletRequest request) {
        Long userId = (Long) request.getAttribute("userId");
        User user = userService.getInfo(userId);
        return ApiResponse.success(user);
    }

    @PutMapping("/profile")
    public ApiResponse<User> updateProfile(HttpServletRequest request,
                                            @RequestBody UpdateProfileRequest req) {
        Long userId = (Long) request.getAttribute("userId");
        User user = userService.updateProfile(userId, req.getNickname(), req.getGender(), req.getAge(), req.getHeight());
        return ApiResponse.success(user);
    }

    @PutMapping("/password")
    public ApiResponse<Void> changePassword(HttpServletRequest request,
                                             @Valid @RequestBody ChangePasswordRequest changePasswordRequest) {
        Long userId = (Long) request.getAttribute("userId");
        userService.changePassword(userId, changePasswordRequest);
        return ApiResponse.success();
    }
}
