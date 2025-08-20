package com.ifs.menteconecta.dto;

public class RegisterRequestDTO {
    private String name;
    private String email;
    private String password;
    private String course;
    private String shift;
    private String contact;
    // Getters e Setters
    public String getName() { return name; }
    public void setName(String name) { this.name = name; }
    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }
    public String getPassword() { return password; }
    public void setPassword(String password) { this.password = password; }
    public String getCourse() { return course; }
    public void setCourse(String course) { this.course = course; }
    public String getShift() { return shift; }
    public void setShift(String shift) { this.shift = shift; }
    public String getContact() { return contact; }
    public void setContact(String contact) { this.contact = contact; }
}
