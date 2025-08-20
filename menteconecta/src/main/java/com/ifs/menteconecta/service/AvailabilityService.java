package com.ifs.menteconecta.service;

import com.ifs.menteconecta.dto.AvailabilityRequestDTO;
import com.ifs.menteconecta.model.Availability;
import com.ifs.menteconecta.model.Professional;
import com.ifs.menteconecta.repository.AvailabilityRepository;
import com.ifs.menteconecta.repository.ProfessionalRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

@Service
public class AvailabilityService {

    @Autowired
    private AvailabilityRepository availabilityRepository;

    @Autowired
    private ProfessionalRepository professionalRepository;

    public List<Availability> createAvailabilitiesInBatch(AvailabilityRequestDTO request) {
        Professional professional = professionalRepository.findById(request.getProfessionalId())
                .orElseThrow(() -> new RuntimeException("Profissional não encontrado"));

        List<Availability> newSlots = new ArrayList<>();
        LocalDateTime currentSlotStart = LocalDateTime.of(request.getDate(), request.getStartTime());
        LocalDateTime endDateTime = LocalDateTime.of(request.getDate(), request.getEndTime());

        while (currentSlotStart.isBefore(endDateTime)) {
            LocalDateTime currentSlotEnd = currentSlotStart.plusMinutes(request.getSlotDurationMinutes());
            if (currentSlotEnd.isAfter(endDateTime)) {
                break;
            }

            Availability newAvailability = new Availability();
            newAvailability.setProfessional(professional);
            newAvailability.setSlotStart(currentSlotStart);
            newAvailability.setSlotEnd(currentSlotEnd);
            newAvailability.setAvailable(true);
            newSlots.add(newAvailability);

            currentSlotStart = currentSlotEnd;
        }

        return availabilityRepository.saveAll(newSlots);
    }

    public void deleteAvailability(Long availabilityId) {
        Availability availability = availabilityRepository.findById(availabilityId)
                .orElseThrow(() -> new RuntimeException("Horário não encontrado"));

        if (!availability.isAvailable()) {
            throw new RuntimeException("Não é possível excluir um horário que já foi agendado.");
        }

        availabilityRepository.delete(availability);
    }
}


