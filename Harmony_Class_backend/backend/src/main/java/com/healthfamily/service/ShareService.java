package com.healthfamily.service;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.healthfamily.dto.ShareRequest;
import com.healthfamily.entity.FamilyMember;
import com.healthfamily.entity.SharePermission;
import com.healthfamily.entity.User;
import com.healthfamily.mapper.MemberMapper;
import com.healthfamily.mapper.ShareMapper;
import com.healthfamily.mapper.UserMapper;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.dao.DuplicateKeyException;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.List;

@Service
public class ShareService {

    @Autowired
    private ShareMapper shareMapper;

    @Autowired
    private UserMapper userMapper;

    @Autowired
    private MemberMapper memberMapper;

    public SharePermission share(Long ownerUserId, ShareRequest request) {
        // Find target user by username
        LambdaQueryWrapper<User> userWrapper = new LambdaQueryWrapper<>();
        userWrapper.eq(User::getUsername, request.getTargetUsername());
        User targetUser = userMapper.selectOne(userWrapper);
        if (targetUser == null) {
            throw new IllegalArgumentException("目标用户不存在");
        }

        // Cannot share to self
        if (targetUser.getUserId().equals(ownerUserId)) {
            throw new IllegalArgumentException("不能共享给自己");
        }

        // Verify the member belongs to the owner
        FamilyMember member = memberMapper.selectById(request.getMemberId());
        if (member == null || !member.getUserId().equals(ownerUserId)) {
            throw new IllegalArgumentException("成员不存在或不属于当前用户");
        }

        SharePermission permission = new SharePermission();
        permission.setOwnerUserId(ownerUserId);
        permission.setTargetUserId(targetUser.getUserId());
        permission.setMemberId(request.getMemberId());
        permission.setPermissionType(request.getPermissionType());
        permission.setCreatedAt(LocalDateTime.now());

        try {
            shareMapper.insert(permission);
        } catch (DuplicateKeyException e) {
            throw new IllegalArgumentException("该成员已共享给该用户，不可重复共享");
        }

        return permission;
    }

    public List<SharePermission> getMyShared(Long ownerUserId) {
        return shareMapper.findMyShared(ownerUserId);
    }

    public List<SharePermission> getSharedToMe(Long targetUserId) {
        return shareMapper.findSharedToMe(targetUserId);
    }

    public void cancel(Long ownerUserId, Long shareId) {
        SharePermission permission = shareMapper.selectById(shareId);
        if (permission == null) {
            throw new IllegalArgumentException("共享记录不存在");
        }
        if (!permission.getOwnerUserId().equals(ownerUserId)) {
            throw new IllegalArgumentException("无权取消该共享");
        }
        shareMapper.deleteById(shareId);
    }

    public java.util.List<Long> getSharedMemberIds(Long targetUserId) {
        LambdaQueryWrapper<SharePermission> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(SharePermission::getTargetUserId, targetUserId)
                .select(SharePermission::getMemberId);
        java.util.List<SharePermission> shares = shareMapper.selectList(wrapper);
        return shares.stream()
                .map(SharePermission::getMemberId)
                .collect(java.util.stream.Collectors.toList());
    }

    public java.util.List<Long> getEditableMemberIds(Long targetUserId) {
        LambdaQueryWrapper<SharePermission> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(SharePermission::getTargetUserId, targetUserId)
                .eq(SharePermission::getPermissionType, "edit")
                .select(SharePermission::getMemberId);
        java.util.List<SharePermission> shares = shareMapper.selectList(wrapper);
        return shares.stream()
                .map(SharePermission::getMemberId)
                .collect(java.util.stream.Collectors.toList());
    }
}
