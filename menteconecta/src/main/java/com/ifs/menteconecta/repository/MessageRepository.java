package com.ifs.menteconecta.repository;

import com.ifs.menteconecta.model.Message;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import java.util.List;

@Repository
public interface MessageRepository extends JpaRepository<Message, Long> {
    List<Message> findByRecipientUser_IdOrderByTimestampDesc(Long userId);
    List<Message> findByRecipientProfessional_IdOrderByTimestampDesc(Long professionalId);
}