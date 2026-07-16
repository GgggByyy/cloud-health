package com.healthfamily.controller;

import com.healthfamily.dto.ApiResponse;
import com.healthfamily.dto.SharedMemberDTO;
import com.healthfamily.entity.FamilyMember;
import com.healthfamily.service.MemberService;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/v1/member")
public class MemberController {

    @Autowired
    private MemberService memberService;

    @PostMapping
    public ApiResponse<FamilyMember> addMember(HttpServletRequest request,
                                                @RequestBody FamilyMember member) {
        Long userId = (Long) request.getAttribute("userId");
        FamilyMember result = memberService.addMember(userId, member);
        return ApiResponse.success(result);
    }

    @GetMapping("/list")
    public ApiResponse<List<FamilyMember>> getMemberList(HttpServletRequest request) {
        Long userId = (Long) request.getAttribute("userId");
        List<FamilyMember> list = memberService.getMemberList(userId);
        return ApiResponse.success(list);
    }

    @GetMapping("/shared-to-me")
    public ApiResponse<List<SharedMemberDTO>> getSharedToMe(HttpServletRequest request) {
        Long userId = (Long) request.getAttribute("userId");
        List<SharedMemberDTO> list = memberService.getSharedMembers(userId);
        return ApiResponse.success(list);
    }

    @PutMapping("/{id}")
    public ApiResponse<FamilyMember> updateMember(HttpServletRequest request,
                                                    @PathVariable("id") Long memberId,
                                                    @RequestBody FamilyMember member) {
        Long userId = (Long) request.getAttribute("userId");
        FamilyMember result = memberService.updateMember(userId, memberId, member);
        return ApiResponse.success(result);
    }

    @DeleteMapping("/{id}")
    public ApiResponse<Void> deleteMember(HttpServletRequest request,
                                           @PathVariable("id") Long memberId) {
        Long userId = (Long) request.getAttribute("userId");
        memberService.deleteMember(userId, memberId);
        return ApiResponse.success();
    }
}
