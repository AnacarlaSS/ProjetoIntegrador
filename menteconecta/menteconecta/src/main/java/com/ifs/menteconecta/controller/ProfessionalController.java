package com.ifs.menteconecta.controller;

import com.ifs.menteconecta.model.Professional;
import com.ifs.menteconecta.repository.ProfessionalRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
@RequestMapping("/api/professionals")
public class ProfessionalController {

    @Autowired
    private ProfessionalRepository professionalRepository;

    @GetMapping
    public List<Professional> getAllProfessionals() {
        return professionalRepository.findAll();
    }
}

