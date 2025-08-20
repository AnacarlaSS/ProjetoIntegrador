package com.ifs.menteconecta.service;

import com.ifs.menteconecta.dto.LoginRequestDTO;
import com.ifs.menteconecta.dto.LoginResponseDTO;
import com.ifs.menteconecta.model.Professional;
import com.ifs.menteconecta.model.User;
import com.ifs.menteconecta.repository.ProfessionalRepository;
import com.ifs.menteconecta.repository.UserRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.Optional;

@Service
public class UniversalAuthService {

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private ProfessionalRepository professionalRepository;

    public LoginResponseDTO login(LoginRequestDTO request) {
        // Tenta encontrar como Aluno (User)
        Optional<User> userOpt = userRepository.findByEmail(request.getEmail());
        if (userOpt.isPresent()) {
            User user = userOpt.get();
            if (user.getPassword().equals(request.getPassword())) {
                return new LoginResponseDTO("aluno", user);
            }
        }

        // Se não for aluno, tenta encontrar como Profissional
        Optional<Professional> profOpt = professionalRepository.findByEmail(request.getEmail());
        if (profOpt.isPresent()) {
            Professional prof = profOpt.get();
            if (prof.getPassword().equals(request.getPassword())) {
                return new LoginResponseDTO("profissional", prof);
            }
        }

        // Se não encontrou em nenhuma das tabelas ou a senha está errada
        throw new RuntimeException("Credenciais inválidas");
    }
}
