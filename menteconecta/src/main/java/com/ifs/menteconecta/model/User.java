package com.ifs.menteconecta.model;

import jakarta.persistence.*;



@Entity
@Table(name = "users")
public class User {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    private String name;
    @Column(unique = true) // E-mail deve ser único
    private String email;
    private String password; // Em um projeto real, isso deve ser criptografado
    private String course;
    private String shift; // Turno
    private String contact;

    // Getters
    public Long getId() { return id; }
    public String getName() { return name; }
    public String getEmail() { return email; }
    public String getPassword() { return password; }
    public String getCourse() { return course; }
    public String getShift() { return shift; }
    public String getContact() { return contact; }

    // Setters
    public void setId(Long id) { this.id = id; }
    public void setName(String name) { this.name = name; }
    public void setEmail(String email) { this.email = email; }
    public void setPassword(String password) { this.password = password; }
    public void setCourse(String course) { this.course = course; }
    public void setShift(String shift) { this.shift = shift; }
    public void setContact(String contact) { this.contact = contact; }
}
