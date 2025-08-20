package com.ifs.menteconecta.service;

import com.ifs.menteconecta.dto.LoginRequestDTO;
import com.ifs.menteconecta.dto.RegisterRequestDTO;
import com.ifs.menteconecta.model.User;
import com.ifs.menteconecta.repository.UserRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

@Service
public class AuthService {

    @Autowired
    private UserRepository userRepository;

    public User register(RegisterRequestDTO request) {
        if (userRepository.findByEmail(request.getEmail()).isPresent()) {
            throw new RuntimeException("E-mail já cadastrado");
        }
        User newUser = new User();
        newUser.setName(request.getName());
        newUser.setEmail(request.getEmail());
        // Em um projeto real, a senha DEVE ser criptografada antes de salvar
        newUser.setPassword(request.getPassword());
        newUser.setCourse(request.getCourse());
        newUser.setShift(request.getShift());
        newUser.setContact(request.getContact());
        return userRepository.save(newUser);
    }

    public User login(LoginRequestDTO request) {
        User user = userRepository.findByEmail(request.getEmail())
                .orElseThrow(() -> new RuntimeException("Usuário não encontrado"));

        // Em um projeto real, a senha vinda do request seria criptografada e comparada com a do banco
        if (!user.getPassword().equals(request.getPassword())) {
            throw new RuntimeException("Senha inválida");
        }
        return user;
    }
}