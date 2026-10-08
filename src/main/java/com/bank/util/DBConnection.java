package com.bank.util;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public final class DBConnection {
	private DBConnection() {}

	public static Connection getConnection() throws SQLException {
		String url = requiredEnv("BANK_DB_URL", "jdbc:mysql://localhost:3306/bank_db?useSSL=false&serverTimezone=UTC");
		String user = requiredEnv("BANK_DB_USER", null);
		String password = requiredEnv("BANK_DB_PASSWORD", null);
		try {
			Class.forName("com.mysql.cj.jdbc.Driver");
			return DriverManager.getConnection(url, user, password);
		} catch (ClassNotFoundException e) {
			throw new SQLException("MySQL JDBC driver is unavailable", e);
		}
	}

	private static String requiredEnv(String name, String fallback) throws SQLException {
		String value = System.getenv(name);
		if (value == null || value.isBlank()) value = fallback;
		if (value == null || value.isBlank()) throw new SQLException("Missing required environment variable: " + name);
		return value;
	}
}
