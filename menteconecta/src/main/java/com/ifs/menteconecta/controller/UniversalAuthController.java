package com.ifs.menteconecta.controller;

import com.ifs.menteconecta.dto.LoginRequestDTO;
import com.ifs.menteconecta.dto.LoginResponseDTO;
import com.ifs.menteconecta.service.UniversalAuthService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/auth")
public class UniversalAuthController {

    @Autowired
    private UniversalAuthService universalAuthService;

    @PostMapping("/universal-login")
    public ResponseEntity<LoginResponseDTO> login(@RequestBody LoginRequestDTO request) {
        try {
            LoginResponseDTO response = universalAuthService.login(request);
            return ResponseEntity.ok(response);
        } catch (RuntimeException e) {
            return ResponseEntity.status(401).build(); // Unauthorized
        }
    }
}

