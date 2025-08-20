package com.ifs.menteconecta.controller;

import com.ifs.menteconecta.dto.ScheduleRequestDTO;
import com.ifs.menteconecta.model.Appointment;
import com.ifs.menteconecta.repository.AppointmentRepository;
import com.ifs.menteconecta.service.AppointmentService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/appointments")
public class AppointmentController {

    @Autowired private AppointmentService appointmentService;
    @Autowired private AppointmentRepository appointmentRepository;

    @PostMapping("/schedule")
    public ResponseEntity<Appointment> schedule(@RequestBody ScheduleRequestDTO request) {
        try {
            Appointment newAppointment = appointmentService.scheduleAppointment(request);
            return ResponseEntity.ok(newAppointment);
        } catch (RuntimeException e) {
            return ResponseEntity.badRequest().body(null);
        }
    }

    @GetMapping("/user/{userId}")
    public ResponseEntity<List<Appointment>> getUserAppointments(@PathVariable Long userId) {
        List<Appointment> appointments = appointmentRepository.findByUserId(userId);
        return ResponseEntity.ok(appointments);
    }

    @GetMapping("/professional/{professionalId}")
    public ResponseEntity<List<Appointment>> getProfessionalAppointments(@PathVariable Long professionalId) {
        List<Appointment> appointments = appointmentRepository.findByProfessionalId(professionalId);
        return ResponseEntity.ok(appointments);
    }

    @DeleteMapping("/by-student/{appointmentId}")
    public ResponseEntity<Void> cancelByStudent(@PathVariable Long appointmentId) {
        try {
            appointmentService.cancelAppointmentByStudent(appointmentId);
            return ResponseEntity.ok().build();
        } catch (RuntimeException e) {
            return ResponseEntity.notFound().build();
        }
    }

    @DeleteMapping("/by-professional/{appointmentId}")
    public ResponseEntity<Void> cancelByProfessional(@PathVariable Long appointmentId) {
        try {
            appointmentService.cancelAppointmentByProfessional(appointmentId);
            return ResponseEntity.ok().build();
        } catch (RuntimeException e) {
            return ResponseEntity.notFound().build();
        }
    }
}
