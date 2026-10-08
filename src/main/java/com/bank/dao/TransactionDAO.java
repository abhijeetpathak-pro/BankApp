package com.bank.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;

import com.bank.model.Transaction;
import com.bank.util.DBConnection;

public class TransactionDAO {

    public boolean deposit(int userId, double amount) {
        String updateBalanceSQL = "UPDATE users SET balance = balance + ? WHERE id = ?";
        String insertTxnSQL = "INSERT INTO transactions (user_id, type, amount) VALUES (?, 'DEPOSIT', ?)";
        if (!Double.isFinite(amount) || amount <= 0) return false;
        try (Connection con = DBConnection.getConnection()) {
            con.setAutoCommit(false);
            try (PreparedStatement ps1 = con.prepareStatement(updateBalanceSQL);
                 PreparedStatement ps2 = con.prepareStatement(insertTxnSQL)) {
                ps1.setDouble(1, amount);
                ps1.setInt(2, userId);
                if (ps1.executeUpdate() != 1) { con.rollback(); return false; }
                ps2.setInt(1, userId);
                ps2.setBigDecimal(2, BigDecimal.valueOf(amount));
                if (ps2.executeUpdate() != 1) { con.rollback(); return false; }
                con.commit();
                return true;
            }
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }
    
    public boolean withdraw(int userId, double amount) {
        String updateBalanceSQL = "UPDATE users SET balance = balance - ? WHERE id = ? AND balance >= ?";
        String insertTxnSQL = "INSERT INTO transactions (user_id, type, amount) VALUES (?, 'WITHDRAW', ?)";
        if (!Double.isFinite(amount) || amount <= 0) return false;
        try (Connection con = DBConnection.getConnection()) {
            con.setAutoCommit(false);
            try (PreparedStatement ps1 = con.prepareStatement(updateBalanceSQL);
                 PreparedStatement ps2 = con.prepareStatement(insertTxnSQL)) {
                ps1.setDouble(1, amount);
                ps1.setInt(2, userId);
                ps1.setDouble(3, amount);
                if (ps1.executeUpdate() != 1) { con.rollback(); return false; }
                ps2.setInt(1, userId);
                ps2.setBigDecimal(2, BigDecimal.valueOf(amount));
                if (ps2.executeUpdate() != 1) { con.rollback(); return false; }
                con.commit();
                return true;
            }
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }
    
    public double getBalance(int userId) {
        double balance = 0.0;
        String sql = "SELECT balance FROM users WHERE id = ?";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            
            ps.setInt(1, userId);
            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                balance = rs.getDouble("balance");
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return balance;
    }

    public List<Transaction> getTransactionsByUserId(int userId) {
        List<Transaction> list = new ArrayList<>();
        String sql = "SELECT * FROM transactions WHERE user_id = ? ORDER BY timestamp DESC LIMIT 5";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            
            ps.setInt(1, userId);
            ResultSet rs = ps.executeQuery();

            while (rs.next()) {
                list.add(new Transaction(
                    rs.getInt("id"),
                    rs.getInt("user_id"),
                    rs.getString("type"),
                    rs.getDouble("amount"),
                    rs.getTimestamp("timestamp")
                ));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }
}
