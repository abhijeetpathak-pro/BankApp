package com.bank.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

import com.bank.model.User;
import com.bank.util.DBConnection;
import com.bank.util.PasswordUtil;

public class UserDAO {

    public User loginUser(String username, String password) {
        if (username == null || username.isBlank() || password == null || password.isBlank()) return null;
        String sql = "SELECT id, username, password, full_name, balance FROM users WHERE username = ?";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, username);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next() && PasswordUtil.verify(password, rs.getString("password"))) {
                    return new User(rs.getInt("id"), rs.getString("username"),
                            rs.getString("full_name"), rs.getDouble("balance"));
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }
}
