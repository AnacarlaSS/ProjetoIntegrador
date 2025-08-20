package com.ifs.menteconecta.controller;

import com.ifs.menteconecta.dto.LoginRequestDTO;
import com.ifs.menteconecta.dto.RegisterProfessionalDTO;
import com.ifs.menteconecta.model.Professional;
import com.ifs.menteconecta.service.AuthProfessionalService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/auth/professional")
public class ProfessionalAuthController {

    @Autowired
    private AuthProfessionalService authProfessionalService;

    @PostMapping("/register")
    public ResponseEntity<Professional> register(@RequestBody RegisterProfessionalDTO request) {
        try {
            return ResponseEntity.ok(authProfessionalService.register(request));
        } catch (RuntimeException e) {
            return ResponseEntity.badRequest().build();
        }
    }

    @PostMapping("/login")
    public ResponseEntity<Professional> login(@RequestBody LoginRequestDTO request) {
        try {
            return ResponseEntity.ok(authProfessionalService.login(request));
        } catch (RuntimeException e) {
            return ResponseEntity.status(401).build();
        }
    }
}