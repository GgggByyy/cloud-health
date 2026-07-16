package com.healthfamily.common;

import com.healthfamily.entity.AlertRecord;
import com.healthfamily.entity.FamilyMember;
import com.healthfamily.entity.HealthRecord;

import java.math.BigDecimal;
import java.time.LocalDateTime;

/**
 * 预警规则引擎 - 根据健康数据评估是否需要生成预警
 *
 * 血压阈值:
 *   高级: 收缩压 ≥180 或 舒张压 ≥110
 *   中级: 收缩压 ≥140 或 舒张压 ≥90
 *   低级: 收缩压 ≥130 或 舒张压 ≥85
 *
 * 血糖阈值:
 *   高级: 空腹血糖 ≥11.1
 *   中级: 空腹血糖 ≥7.0
 *   低级: 空腹血糖 ≥6.1
 *
 * 体脂率阈值:
 *   中级: 男性体脂率 >25% 或 女性体脂率 >33%
 */
public class AlertRuleEngine {

    public static AlertRecord evaluate(HealthRecord record, FamilyMember member) {
        String recordType = record.getRecordType();

        switch (recordType) {
            case "blood_pressure":
                return evaluateBloodPressure(record, member);
            case "blood_sugar":
                return evaluateBloodSugar(record, member);
            case "body_fat":
                return evaluateBodyFat(record, member);
            default:
                return null;
        }
    }

    private static AlertRecord evaluateBloodPressure(HealthRecord record, FamilyMember member) {
        BigDecimal systolic = record.getValue1();   // 收缩压
        BigDecimal diastolic = record.getValue2();   // 舒张压

        String alertLevel = null;
        String alertMessage = null;

        // Check high level first (highest priority)
        if (systolic.compareTo(new BigDecimal("180")) >= 0 ||
                (diastolic != null && diastolic.compareTo(new BigDecimal("110")) >= 0)) {
            alertLevel = "high";
            alertMessage = member.getName() + "血压偏高（高危）：收缩压" + systolic +
                    "mmHg，舒张压" + (diastolic != null ? diastolic : "未记录") + "mmHg";
        }
        // Check medium level
        else if (systolic.compareTo(new BigDecimal("140")) >= 0 ||
                (diastolic != null && diastolic.compareTo(new BigDecimal("90")) >= 0)) {
            alertLevel = "medium";
            alertMessage = member.getName() + "血压偏高（中危）：收缩压" + systolic +
                    "mmHg，舒张压" + (diastolic != null ? diastolic : "未记录") + "mmHg";
        }
        // Check low level
        else if (systolic.compareTo(new BigDecimal("130")) >= 0 ||
                (diastolic != null && diastolic.compareTo(new BigDecimal("85")) >= 0)) {
            alertLevel = "low";
            alertMessage = member.getName() + "血压偏高（低危）：收缩压" + systolic +
                    "mmHg，舒张压" + (diastolic != null ? diastolic : "未记录") + "mmHg";
        }

        if (alertLevel == null) {
            return null;
        }

        return createAlertRecord(record, member, "high", alertLevel, alertMessage);
    }

    private static AlertRecord evaluateBloodSugar(HealthRecord record, FamilyMember member) {
        BigDecimal bloodSugar = record.getValue1(); // 空腹血糖值

        String alertLevel = null;
        String alertMessage = null;

        // Check high level
        if (bloodSugar.compareTo(new BigDecimal("11.1")) >= 0) {
            alertLevel = "high";
            alertMessage = member.getName() + "血糖偏高（高危）：空腹血糖" + bloodSugar + "mmol/L";
        }
        // Check medium level
        else if (bloodSugar.compareTo(new BigDecimal("7.0")) >= 0) {
            alertLevel = "medium";
            alertMessage = member.getName() + "血糖偏高（中危）：空腹血糖" + bloodSugar + "mmol/L";
        }
        // Check low level
        else if (bloodSugar.compareTo(new BigDecimal("6.1")) >= 0) {
            alertLevel = "low";
            alertMessage = member.getName() + "血糖偏高（低危）：空腹血糖" + bloodSugar + "mmol/L";
        }

        if (alertLevel == null) {
            return null;
        }

        return createAlertRecord(record, member, "high", alertLevel, alertMessage);
    }

    private static AlertRecord evaluateBodyFat(HealthRecord record, FamilyMember member) {
        BigDecimal bodyFatRate = record.getValue2(); // 体脂率

        if (bodyFatRate == null) {
            return null;
        }

        // Gender: 1=male, 2=female
        Integer gender = member.getGender();
        boolean isAlert = false;
        String thresholdDesc = "";

        if (gender != null && gender == 1) {
            // Male: body fat >25%
            if (bodyFatRate.compareTo(new BigDecimal("25")) > 0) {
                isAlert = true;
                thresholdDesc = "男性标准25%";
            }
        } else if (gender != null && gender == 2) {
            // Female: body fat >33%
            if (bodyFatRate.compareTo(new BigDecimal("33")) > 0) {
                isAlert = true;
                thresholdDesc = "女性标准33%";
            }
        } else {
            // Unknown gender, check both thresholds with male as default
            if (bodyFatRate.compareTo(new BigDecimal("25")) > 0) {
                isAlert = true;
                thresholdDesc = "标准25%";
            }
        }

        if (!isAlert) {
            return null;
        }

        String alertMessage = member.getName() + "体脂率偏高（中危）：体脂率" + bodyFatRate + "%，" + thresholdDesc;
        return createAlertRecord(record, member, "high", "medium", alertMessage);
    }

    private static AlertRecord createAlertRecord(HealthRecord record, FamilyMember member,
                                                  String alertType, String alertLevel, String alertMessage) {
        AlertRecord alert = new AlertRecord();
        alert.setMemberId(record.getMemberId());
        alert.setRecordId(record.getRecordId());
        alert.setAlertType(alertType);
        alert.setAlertLevel(alertLevel);
        alert.setAlertMessage(alertMessage);
        alert.setIsRead(0);
        alert.setCreatedAt(LocalDateTime.now());
        return alert;
    }
}
