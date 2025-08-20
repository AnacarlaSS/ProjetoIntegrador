package com.ifs.menteconecta.dto;

public class CreateMessageDTO {
    private Long recipientId;
    private String content;
    private String senderName;
    // Getters e Setters
    public Long getRecipientId() { return recipientId; }
    public void setRecipientId(Long recipientId) { this.recipientId = recipientId; }
    public String getContent() { return content; }
    public void setContent(String content) { this.content = content; }
    public String getSenderName() { return senderName; }
    public void setSenderName(String senderName) { this.senderName = senderName; }
}
