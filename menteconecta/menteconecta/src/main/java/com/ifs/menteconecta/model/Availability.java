package com.ifs.menteconecta.model;

import com.fasterxml.jackson.annotation.JsonBackReference; // Import necessário
import jakarta.persistence.*;
import java.time.LocalDateTime;

@Entity
@Table(name = "availabilities")
public class Availability {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    // ANOTAÇÃO ADICIONADA AQUI para quebrar o loop
    @JsonBackReference
    @ManyToOne
    @JoinColumn(name = "professional_id", nullable = false)
    private Professional professional;

    private LocalDateTime slotStart;
    private LocalDateTime slotEnd;
    private boolean isAvailable = true;

    // Getters e Setters
    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    public Professional getProfessional() { return professional; }
    public void setProfessional(Professional professional) { this.professional = professional; }
    public LocalDateTime getSlotStart() { return slotStart; }
    public void setSlotStart(LocalDateTime slotStart) { this.slotStart = slotStart; }
    public LocalDateTime getSlotEnd() { return slotEnd; }
    public void setSlotEnd(LocalDateTime slotEnd) { this.slotEnd = slotEnd; }
    public boolean isAvailable() { return isAvailable; }
    public void setAvailable(boolean available) { isAvailable = available; }
}
