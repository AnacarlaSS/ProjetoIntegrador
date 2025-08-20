package com.ifs.menteconecta.repository;

import com.ifs.menteconecta.model.User;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.Optional;

@Repository
public interface UserRepository extends JpaRepository<User, Long> {
    // Novo método para buscar usuário por e-mail
    Optional<User> findByEmail(String email);
}
