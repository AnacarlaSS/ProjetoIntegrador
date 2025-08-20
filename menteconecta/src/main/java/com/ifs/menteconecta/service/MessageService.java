package com.ifs.menteconecta.service;

import com.ifs.menteconecta.dto.CreateMessageDTO;
import com.ifs.menteconecta.model.Message;
import com.ifs.menteconecta.model.User;
import com.ifs.menteconecta.repository.MessageRepository;
import com.ifs.menteconecta.repository.UserRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import java.time.LocalDateTime;
import java.util.List;

@Service
public class MessageService {

    @Autowired
    private MessageRepository messageRepository;
    @Autowired
    private UserRepository userRepository;

    public Message createMessage(CreateMessageDTO dto) {
        User recipient = userRepository.findById(dto.getRecipientId())
                .orElseThrow(() -> new RuntimeException("Usuário destinatário não encontrado"));

        Message message = new Message();
        // CORREÇÃO APLICADA AQUI
        message.setRecipientUser(recipient);
        message.setContent(dto.getContent());
        message.setSenderName(dto.getSenderName());
        message.setTimestamp(LocalDateTime.now());

        return messageRepository.save(message);
    }

    public List<Message> getMessagesForUser(Long userId) {
        return messageRepository.findByRecipientUser_IdOrderByTimestampDesc(userId);
    }

    public List<Message> getMessagesForProfessional(Long professionalId) {
        return messageRepository.findByRecipientProfessional_IdOrderByTimestampDesc(professionalId);
    }
}


