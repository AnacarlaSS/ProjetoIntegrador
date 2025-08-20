package com.ifs.menteconecta.repository;

import com.ifs.menteconecta.model.Appointment;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import java.util.List;

public interface AppointmentRepository extends JpaRepository<Appointment, Long>{
    List<Appointment> findByUserId(Long userId);
    List<Appointment> findByProfessionalId(Long professionalId);
}
