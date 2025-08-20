package com.ifs.menteconecta.controller;

import com.ifs.menteconecta.dto.AvailabilityRequestDTO;
import com.ifs.menteconecta.model.Availability;
import com.ifs.menteconecta.repository.AvailabilityRepository;
import com.ifs.menteconecta.service.AvailabilityService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDateTime;
import java.util.List;

@RestController
@RequestMapping("/api/availabilities")
public class AvailabilityController {

    @Autowired private AvailabilityRepository availabilityRepository;
    @Autowired private AvailabilityService availabilityService;

    @GetMapping("/professional/{professionalId}")
    public ResponseEntity<List<Availability>> getAvailabilities(@PathVariable Long professionalId) {
        List<Availability> availabilities = availabilityRepository.findByProfessionalIdAndIsAvailableTrueAndSlotStartAfter(professionalId, LocalDateTime.now());
        return ResponseEntity.ok(availabilities);
    }

    @GetMapping("/manage/professional/{professionalId}")
    public ResponseEntity<List<Availability>> getManageAvailabilities(@PathVariable Long professionalId) {
        List<Availability> availabilities = availabilityRepository.findAllByProfessionalIdAndSlotStartAfter(professionalId, LocalDateTime.now());
        return ResponseEntity.ok(availabilities);
    }

    @PostMapping("/create-batch")
    public ResponseEntity<List<Availability>> createBatch(@RequestBody AvailabilityRequestDTO request) {
        try {
            List<Availability> createdSlots = availabilityService.createAvailabilitiesInBatch(request);
            return ResponseEntity.ok(createdSlots);
        } catch (RuntimeException e) {
            return ResponseEntity.badRequest().build();
        }
    }

    @DeleteMapping("/{availabilityId}")
    public ResponseEntity<Void> deleteAvailability(@PathVariable Long availabilityId) {
        try {
            availabilityService.deleteAvailability(availabilityId);
            return ResponseEntity.ok().build();
        } catch (RuntimeException e) {
            return ResponseEntity.badRequest().build();
        }
    }
}
