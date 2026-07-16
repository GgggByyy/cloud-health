package com.healthfamily.service;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.conditions.update.LambdaUpdateWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.healthfamily.entity.AlertRecord;
import com.healthfamily.mapper.AlertMapper;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.ArrayList;
import java.util.List;

@Service
public class AlertService {

    @Autowired
    private AlertMapper alertMapper;

    @Autowired
    private MemberService memberService;

    @Autowired
    private ShareService shareService;

    private List<Long> getVisibleMemberIds(Long userId) {
        List<Long> ownIds = memberService.getOwnMemberIds(userId);
        List<Long> sharedIds = shareService.getSharedMemberIds(userId);
        List<Long> allIds = new ArrayList<>(ownIds);
        allIds.addAll(sharedIds);
        return allIds;
    }

    public Page<AlertRecord> getList(Long userId, Long memberId, Integer isRead, int page, int size) {
        LambdaQueryWrapper<AlertRecord> wrapper = new LambdaQueryWrapper<>();

        if (memberId != null) {
            // Allow if own member or shared to me
            com.healthfamily.entity.FamilyMember member = memberService.getMemberById(memberId);
            if (member == null) {
                throw new IllegalArgumentException("无权查看该成员预警");
            }
            if (!member.getUserId().equals(userId)) {
                List<Long> sharedIds = shareService.getSharedMemberIds(userId);
                if (!sharedIds.contains(memberId)) {
                    throw new IllegalArgumentException("无权查看该成员预警");
                }
            }
            wrapper.eq(AlertRecord::getMemberId, memberId);
        } else {
            List<Long> allIds = getVisibleMemberIds(userId);
            if (allIds.isEmpty()) {
                return new Page<>(page, size);
            }
            wrapper.in(AlertRecord::getMemberId, allIds);
        }

        if (isRead != null) {
            wrapper.eq(AlertRecord::getIsRead, isRead);
        }

        wrapper.orderByDesc(AlertRecord::getCreatedAt);

        return alertMapper.selectPage(new Page<>(page, size), wrapper);
    }

    public void markRead(Long userId, Long alertId) {
        AlertRecord alert = alertMapper.selectById(alertId);
        if (alert == null) {
            throw new IllegalArgumentException("预警记录不存在");
        }

        com.healthfamily.entity.FamilyMember member = memberService.getMemberById(alert.getMemberId());
        if (member == null) {
            throw new IllegalArgumentException("无权操作该预警");
        }
        // Allow if own member or shared to me
        if (!member.getUserId().equals(userId)) {
            List<Long> sharedIds = shareService.getSharedMemberIds(userId);
            if (!sharedIds.contains(alert.getMemberId())) {
                throw new IllegalArgumentException("无权操作该预警");
            }
        }

        LambdaUpdateWrapper<AlertRecord> updateWrapper = new LambdaUpdateWrapper<>();
        updateWrapper.eq(AlertRecord::getAlertId, alertId)
                .set(AlertRecord::getIsRead, 1);
        alertMapper.update(null, updateWrapper);
    }

    public long getUnreadCount(Long userId, Long memberId) {
        LambdaQueryWrapper<AlertRecord> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(AlertRecord::getIsRead, 0);

        if (memberId != null) {
            com.healthfamily.entity.FamilyMember member = memberService.getMemberById(memberId);
            if (member == null) {
                throw new IllegalArgumentException("无权查看该成员预警");
            }
            if (!member.getUserId().equals(userId)) {
                List<Long> sharedIds = shareService.getSharedMemberIds(userId);
                if (!sharedIds.contains(memberId)) {
                    throw new IllegalArgumentException("无权查看该成员预警");
                }
            }
            wrapper.eq(AlertRecord::getMemberId, memberId);
        } else {
            List<Long> allIds = getVisibleMemberIds(userId);
            if (allIds.isEmpty()) {
                return 0;
            }
            wrapper.in(AlertRecord::getMemberId, allIds);
        }

        return alertMapper.selectCount(wrapper);
    }
}
