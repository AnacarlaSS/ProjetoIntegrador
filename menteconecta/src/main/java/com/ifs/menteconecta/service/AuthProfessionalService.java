package com.ifs.menteconecta.service;

import com.ifs.menteconecta.dto.LoginRequestDTO;
import com.ifs.menteconecta.dto.RegisterProfessionalDTO;
import com.ifs.menteconecta.model.Professional;
import com.ifs.menteconecta.repository.ProfessionalRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

@Service
public class AuthProfessionalService {

    @Autowired
    private ProfessionalRepository professionalRepository;

    public Professional register(RegisterProfessionalDTO request) {
        if (professionalRepository.findByEmail(request.getEmail()).isPresent()) {
            throw new RuntimeException("E-mail já cadastrado");
        }
        Professional newProfessional = new Professional();
        newProfessional.setName(request.getName());
        newProfessional.setEmail(request.getEmail());
        newProfessional.setPassword(request.getPassword()); // Lembre-se de criptografar em produção
        newProfessional.setSpecialization(request.getSpecialization());
        return professionalRepository.save(newProfessional);
    }

    public Professional login(LoginRequestDTO request) {
        Professional professional = professionalRepository.findByEmail(request.getEmail())
                .orElseThrow(() -> new RuntimeException("Profissional não encontrado"));

        if (!professional.getPassword().equals(request.getPassword())) {
            throw new RuntimeException("Senha inválida");
        }
        return professional;
    }
}

