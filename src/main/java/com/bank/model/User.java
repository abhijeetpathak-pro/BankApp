package com.bank.model;

public class User {
    private int id;
    private String username;
    private String fullName;
    private double balance;

    public User() {}

    public User(int id, String username, String fullName, double balance) {
        this.id = id;
        this.username = username;
        this.fullName = fullName;
        this.balance = balance;
    }

    // Getters and Setters
    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public String getUsername() { return username; }
    public void setUsername(String username) { this.username = username; }

    public String getFullName() { return fullName; }
    public void setFullName(String fullName) { this.fullName = fullName; }

    public double getBalance() { return balance; }
    public void setBalance(double balance) { this.balance = balance; }
}
