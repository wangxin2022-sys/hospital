package org.example.hospital.service.impl;

import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import org.example.hospital.entity.MedicalRecord;
import org.example.hospital.mapper.MedicalRecordMapper;
import org.example.hospital.service.IMedicalRecordService;
import org.springframework.stereotype.Service;

@Service
public class MedicalRecordServiceImpl extends ServiceImpl<MedicalRecordMapper, MedicalRecord> implements IMedicalRecordService {
}
