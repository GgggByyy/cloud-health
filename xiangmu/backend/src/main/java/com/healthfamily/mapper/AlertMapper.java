package com.healthfamily.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.healthfamily.entity.AlertRecord;
import org.apache.ibatis.annotations.Mapper;

@Mapper
public interface AlertMapper extends BaseMapper<AlertRecord> {
}
