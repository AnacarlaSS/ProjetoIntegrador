package com.ifs.menteconecta.dto;



public class ScheduleRequestDTO {
    private Long userId;
    private Long professionalId;
    private Long availabilityId;
    private String modality;

    // Getters
    public Long getUserId() {
        return userId;
    }

    public Long getProfessionalId() {
        return professionalId;
    }

    public Long getAvailabilityId() {
        return availabilityId;
    }

    public String getModality() {
        return modality;
    }

    // Setters
    public void setUserId(Long userId) {
        this.userId = userId;
    }

    public void setProfessionalId(Long professionalId) {
        this.professionalId = professionalId;
    }

    public void setAvailabilityId(Long availabilityId) {
        this.availabilityId = availabilityId;
    }

    public void setModality(String modality) {
        this.modality = modality;
    }
}
