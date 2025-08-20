package com.ifs.menteconecta.service;

import com.ifs.menteconecta.dto.ScheduleRequestDTO;
import com.ifs.menteconecta.model.*;
import com.ifs.menteconecta.repository.*;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;

@Service
public class AppointmentService {

    @Autowired private AppointmentRepository appointmentRepository;
    @Autowired private AvailabilityRepository availabilityRepository;
    @Autowired private MessageRepository messageRepository;
    @Autowired private UserRepository userRepository;
    @Autowired private ProfessionalRepository professionalRepository;

    @Transactional
    public Appointment scheduleAppointment(ScheduleRequestDTO request) {
        User user = userRepository.findById(request.getUserId())
                .orElseThrow(() -> new RuntimeException("Usuário não encontrado"));
        Professional professional = professionalRepository.findById(request.getProfessionalId())
                .orElseThrow(() -> new RuntimeException("Profissional não encontrado"));
        Availability availability = availabilityRepository.findByIdAndIsAvailableTrue(request.getAvailabilityId())
                .orElseThrow(() -> new RuntimeException("Horário não está mais disponível"));

        availability.setAvailable(false);
        availabilityRepository.save(availability);

        Appointment appointment = new Appointment();
        appointment.setUser(user);
        appointment.setProfessional(professional);
        appointment.setAppointmentDate(availability.getSlotStart());
        appointment.setStatus(AppointmentStatus.CONFIRMED);
        appointment.setModality(request.getModality());

        return appointmentRepository.save(appointment);
    }

    private void performCancel(Appointment appointment, String senderName, User recipientUser, Professional recipientProf, String messageContent) {
        appointment.setStatus(AppointmentStatus.CANCELLED);

        availabilityRepository.findByProfessionalIdAndSlotStart(appointment.getProfessional().getId(), appointment.getAppointmentDate())
                .ifPresent(availability -> {
                    availability.setAvailable(true);
                    availabilityRepository.save(availability);
                });

        appointmentRepository.save(appointment);

        Message notification = new Message();
        notification.setSenderName(senderName);
        notification.setContent(messageContent);
        notification.setRecipientUser(recipientUser);
        notification.setRecipientProfessional(recipientProf);
        notification.setTimestamp(LocalDateTime.now());
        messageRepository.save(notification);
    }

    @Transactional
    public void cancelAppointmentByStudent(Long appointmentId) {
        Appointment appointment = appointmentRepository.findById(appointmentId)
                .orElseThrow(() -> new RuntimeException("Agendamento não encontrado"));

        String message = "O aluno " + appointment.getUser().getName() + " cancelou a consulta do dia " +
                appointment.getAppointmentDate().format(DateTimeFormatter.ofPattern("dd/MM/yyyy 'às' HH:mm")) + ".";

        performCancel(appointment, "Sistema", null, appointment.getProfessional(), message);
    }

    @Transactional
    public void cancelAppointmentByProfessional(Long appointmentId) {
        Appointment appointment = appointmentRepository.findById(appointmentId)
                .orElseThrow(() -> new RuntimeException("Agendamento não encontrado"));

        String message = "O profissional " + appointment.getProfessional().getName() + " cancelou sua consulta do dia " +
                appointment.getAppointmentDate().format(DateTimeFormatter.ofPattern("dd/MM/yyyy 'às' HH:mm")) + ". Por favor, agende um novo horário.";

        performCancel(appointment, "Sistema", appointment.getUser(), null, message);
    }
}

