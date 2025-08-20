package com.ifs.menteconecta.controller;

import com.ifs.menteconecta.dto.CreateMessageDTO;
import com.ifs.menteconecta.model.Message;
import com.ifs.menteconecta.service.MessageService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import java.util.List;

@RestController
@RequestMapping("/api/messages")
public class MessageController {

    @Autowired
    private MessageService messageService;

    @PostMapping
    public ResponseEntity<Message> createMessage(@RequestBody CreateMessageDTO dto) {
        return ResponseEntity.ok(messageService.createMessage(dto));
    }

    @GetMapping("/user/{userId}")
    public ResponseEntity<List<Message>> getUserMessages(@PathVariable Long userId) {
        return ResponseEntity.ok(messageService.getMessagesForUser(userId));
    }
}
