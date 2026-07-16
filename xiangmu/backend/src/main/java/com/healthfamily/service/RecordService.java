package com.healthfamily.service;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.healthfamily.entity.AlertRecord;
import com.healthfamily.entity.FamilyMember;
import com.healthfamily.entity.HealthRecord;
import com.healthfamily.common.AlertRuleEngine;
import com.healthfamily.mapper.AlertMapper;
import com.healthfamily.mapper.RecordMapper;
import com.healthfamily.service.MemberService;
import com.healthfamily.service.ShareService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.Map;

@Service
public class RecordService {

    @Autowired
    private RecordMapper recordMapper;

    @Autowired
    private AlertMapper alertMapper;

    @Autowired
    private MemberService memberService;

    @Autowired
    private ShareService shareService;

    public HealthRecord add(Long userId, HealthRecord record) {
        FamilyMember member = memberService.getMemberById(record.getMemberId());
        if (member == null) {
            throw new IllegalArgumentException("成员不存在");
        }
        // Allow if own member or shared with edit permission
        if (!member.getUserId().equals(userId)) {
            java.util.List<Long> editableIds = shareService.getEditableMemberIds(userId);
            if (!editableIds.contains(record.getMemberId())) {
                throw new IllegalArgumentException("无权操作该成员");
            }
        }

        recordMapper.insert(record);

        AlertRecord alert = AlertRuleEngine.evaluate(record, member);
        if (alert != null) {
            alertMapper.insert(alert);
        }

        return record;
    }

    public Page<HealthRecord> getList(Long userId, Long memberId, String recordType,
                                       LocalDateTime startDate, LocalDateTime endDate,
                                       int page, int size) {
        if (memberId != null) {
            // Allow if own member or shared to me
            FamilyMember member = memberService.getMemberById(memberId);
            if (member == null) {
                throw new IllegalArgumentException("无权查看该成员数据");
            }
            if (!member.getUserId().equals(userId)) {
                java.util.List<Long> sharedIds = shareService.getSharedMemberIds(userId);
                if (!sharedIds.contains(memberId)) {
                    throw new IllegalArgumentException("无权查看该成员数据");
                }
            }
        }

        LambdaQueryWrapper<HealthRecord> wrapper = new LambdaQueryWrapper<>();
        if (memberId != null) {
            wrapper.eq(HealthRecord::getMemberId, memberId);
        } else {
            // Get own + shared member IDs
            java.util.List<Long> ownIds = memberService.getOwnMemberIds(userId);
            java.util.List<Long> sharedIds = shareService.getSharedMemberIds(userId);
            java.util.List<Long> allIds = new ArrayList<>(ownIds);
            allIds.addAll(sharedIds);
            if (allIds.isEmpty()) {
                return new Page<>(page, size);
            }
            wrapper.in(HealthRecord::getMemberId, allIds);
        }
        if (recordType != null && !recordType.isEmpty()) {
            wrapper.eq(HealthRecord::getRecordType, recordType);
        }
        if (startDate != null) {
            wrapper.ge(HealthRecord::getRecordTime, startDate);
        }
        if (endDate != null) {
            wrapper.le(HealthRecord::getRecordTime, endDate);
        }
        wrapper.orderByDesc(HealthRecord::getRecordTime);

        return recordMapper.selectPage(new Page<>(page, size), wrapper);
    }

    public HealthRecord update(Long userId, Long recordId, HealthRecord updateData) {
        HealthRecord existing = recordMapper.selectById(recordId);
        if (existing == null) {
            throw new IllegalArgumentException("记录不存在");
        }

        FamilyMember member = memberService.getMemberById(existing.getMemberId());
        if (member == null) {
            throw new IllegalArgumentException("无权操作该记录");
        }
        // Allow if own member or shared with edit permission
        if (!member.getUserId().equals(userId)) {
            java.util.List<Long> editableIds = shareService.getEditableMemberIds(userId);
            if (!editableIds.contains(existing.getMemberId())) {
                throw new IllegalArgumentException("无权操作该记录");
            }
        }

        if (updateData.getRecordType() != null) {
            existing.setRecordType(updateData.getRecordType());
        }
        if (updateData.getValue1() != null) {
            existing.setValue1(updateData.getValue1());
        }
        if (updateData.getValue2() != null) {
            existing.setValue2(updateData.getValue2());
        }
        if (updateData.getRecordTime() != null) {
            existing.setRecordTime(updateData.getRecordTime());
        }
        if (updateData.getNote() != null) {
            existing.setNote(updateData.getNote());
        }

        recordMapper.updateById(existing);
        return existing;
    }

    public void delete(Long userId, Long recordId) {
        HealthRecord existing = recordMapper.selectById(recordId);
        if (existing == null) {
            throw new IllegalArgumentException("记录不存在");
        }

        FamilyMember member = memberService.getMemberById(existing.getMemberId());
        if (member == null) {
            throw new IllegalArgumentException("无权操作该记录");
        }
        if (!member.getUserId().equals(userId)) {
            java.util.List<Long> editableIds = shareService.getEditableMemberIds(userId);
            if (!editableIds.contains(existing.getMemberId())) {
                throw new IllegalArgumentException("无权操作该记录");
            }
        }

        recordMapper.deleteById(recordId);
    }

    public Map<String, Object> getStats(Long userId, Long memberId, String recordType, String period) {
        if (memberId == null) {
            throw new IllegalArgumentException("必须指定成员ID");
        }
        FamilyMember member = memberService.getMemberById(memberId);
        if (member == null) {
            throw new IllegalArgumentException("无权查看该成员数据");
        }
        // Allow if own member or shared to me
        if (!member.getUserId().equals(userId)) {
            java.util.List<Long> sharedIds = shareService.getSharedMemberIds(userId);
            if (!sharedIds.contains(memberId)) {
                throw new IllegalArgumentException("无权查看该成员数据");
            }
        }

        if (recordType == null || recordType.isEmpty()) {
            throw new IllegalArgumentException("必须指定记录类型");
        }

        LocalDateTime endDate = LocalDateTime.now();
        LocalDateTime startDate;
        int days;
        switch (period != null ? period : "week") {
            case "month":
                days = 30;
                break;
            case "year":
                days = 365;
                break;
            default:
                days = 7;
                break;
        }
        startDate = endDate.minusDays(days);

        return recordMapper.getStats(memberId, recordType, startDate, endDate);
    }
}
