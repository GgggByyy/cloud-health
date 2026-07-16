package com.healthfamily.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.healthfamily.entity.HealthRecord;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.Map;

@Mapper
public interface RecordMapper extends BaseMapper<HealthRecord> {

    @Select("SELECT " +
            "COALESCE(AVG(value1), 0) as avg, " +
            "COALESCE(MAX(value1), 0) as max, " +
            "COALESCE(MIN(value1), 0) as min, " +
            "COUNT(*) as count " +
            "FROM health_record " +
            "WHERE member_id = #{memberId} AND record_type = #{recordType} " +
            "AND record_time BETWEEN #{startDate} AND #{endDate}")
    Map<String, Object> getStats(@Param("memberId") Long memberId,
                                  @Param("recordType") String recordType,
                                  @Param("startDate") LocalDateTime startDate,
                                  @Param("endDate") LocalDateTime endDate);
}
