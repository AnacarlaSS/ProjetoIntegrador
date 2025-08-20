package com.ifs.menteconecta.dto;

public class LoginResponseDTO {
    private String userType;
    private Object user; // Pode ser um User ou um Professional

    public LoginResponseDTO(String userType, Object user) {
        this.userType = userType;
        this.user = user;
    }

    // Getters e Setters
    public String getUserType() { return userType; }
    public void setUserType(String userType) { this.userType = userType; }
    public Object getUser() { return user; }
    public void setUser(Object user) { this.user = user; }
}

