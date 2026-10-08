# BankApp

A beginner-friendly Java web banking application built with **Jakarta Servlets, JSP, JDBC, MySQL and Apache Tomcat 10.1**.

## Features

- User login/logout with HTTP session handling
- PBKDF2-HMAC-SHA256 password verification
- Balance display
- Deposit and withdrawal flow
- Recent transaction history
- JSP dashboard UI
- DAO-based database access

## Local setup

1. Install Java 21, MySQL and Apache Tomcat 10.1.
2. Create the database by running:

   ```bash
   mysql -u root -p < src/main/webapp/WEB-INF/bankdb.sql
   ```

3. Configure the database connection through environment variables. Do not commit credentials:

   ```bash
   export BANK_DB_URL='jdbc:mysql://localhost:3306/bank_db?useSSL=false&serverTimezone=UTC'
   export BANK_DB_USER='your_mysql_user'
   export BANK_DB_PASSWORD='your_mysql_password'
   ```

4. Import the project into Eclipse as a Dynamic Web Project, select Tomcat 10.1, and run it on the server.

## Demo accounts

The SQL file contains local-development demo accounts with hashed passwords. Change or remove them before any non-local deployment. The original demo passwords were `123` and `admin123`; do not reuse them anywhere else.

## Security note

This is an educational project, not a production banking system. For production use, add CSRF protection, HTTPS, rate limiting, account lockout, stronger authorization, audit logging, secrets management, and a proper money type such as `BigDecimal` end-to-end.
