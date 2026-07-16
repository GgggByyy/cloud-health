package com.healthfamily.service;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.healthfamily.dto.SharedMemberDTO;
import com.healthfamily.entity.FamilyMember;
import com.healthfamily.entity.SharePermission;
import com.healthfamily.entity.User;
import com.healthfamily.mapper.MemberMapper;
import com.healthfamily.mapper.ShareMapper;
import com.healthfamily.mapper.UserMapper;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.ArrayList;
import java.util.List;

@Service
public class MemberService {

    @Autowired
    private MemberMapper memberMapper;

    @Autowired
    private ShareMapper shareMapper;

    @Autowired
    private UserMapper userMapper;

    public FamilyMember addMember(Long userId, FamilyMember member) {
        member.setUserId(userId);
        memberMapper.insert(member);
        return member;
    }

    public List<FamilyMember> getMemberList(Long userId) {
        LambdaQueryWrapper<FamilyMember> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(FamilyMember::getUserId, userId)
                .orderByDesc(FamilyMember::getMemberId);
        return memberMapper.selectList(wrapper);
    }

    public FamilyMember updateMember(Long userId, Long memberId, FamilyMember updateData) {
        FamilyMember existing = memberMapper.selectById(memberId);
        if (existing == null) {
            throw new IllegalArgumentException("成员不存在");
        }
        if (!existing.getUserId().equals(userId)) {
            throw new IllegalArgumentException("无权操作该成员");
        }

        if (updateData.getName() != null) {
            existing.setName(updateData.getName());
        }
        if (updateData.getGender() != null) {
            existing.setGender(updateData.getGender());
        }
        if (updateData.getAge() != null) {
            existing.setAge(updateData.getAge());
        }
        if (updateData.getRelation() != null) {
            existing.setRelation(updateData.getRelation());
        }
        if (updateData.getChronicDisease() != null) {
            existing.setChronicDisease(updateData.getChronicDisease());
        }

        memberMapper.updateById(existing);
        return existing;
    }

    public void deleteMember(Long userId, Long memberId) {
        FamilyMember existing = memberMapper.selectById(memberId);
        if (existing == null) {
            throw new IllegalArgumentException("成员不存在");
        }
        if (!existing.getUserId().equals(userId)) {
            throw new IllegalArgumentException("无权操作该成员");
        }
        memberMapper.deleteById(memberId);
    }

    public FamilyMember getMemberById(Long memberId) {
        return memberMapper.selectById(memberId);
    }

    public List<SharedMemberDTO> getSharedMembers(Long targetUserId) {
        LambdaQueryWrapper<SharePermission> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(SharePermission::getTargetUserId, targetUserId);
        List<SharePermission> shares = shareMapper.selectList(wrapper);

        List<SharedMemberDTO> result = new ArrayList<>();
        for (SharePermission share : shares) {
            FamilyMember member = memberMapper.selectById(share.getMemberId());
            if (member == null) continue;

            User owner = userMapper.selectById(share.getOwnerUserId());

            SharedMemberDTO dto = new SharedMemberDTO();
            dto.setMemberId(member.getMemberId());
            dto.setUserId(member.getUserId());
            dto.setName(member.getName());
            dto.setGender(member.getGender());
            dto.setAge(member.getAge());
            dto.setRelation(member.getRelation());
            dto.setChronicDisease(member.getChronicDisease());
            dto.setPermissionType(share.getPermissionType());
            dto.setOwnerUsername(owner != null ? owner.getUsername() : "");
            result.add(dto);
        }
        return result;
    }

    public List<Long> getOwnMemberIds(Long userId) {
        LambdaQueryWrapper<FamilyMember> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(FamilyMember::getUserId, userId)
                .select(FamilyMember::getMemberId);
        List<FamilyMember> members = memberMapper.selectList(wrapper);
        List<Long> ids = new ArrayList<>();
        for (FamilyMember m : members) {
            ids.add(m.getMemberId());
        }
        return ids;
    }
}
