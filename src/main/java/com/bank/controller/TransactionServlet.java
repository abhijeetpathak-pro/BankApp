package com.bank.controller;

import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import com.bank.dao.TransactionDAO;
import com.bank.model.User;

@WebServlet("/transactionServlet")
public class TransactionServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        response.sendRedirect("dashboard.jsp");
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {

        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("currentUser");

        if (user == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        String type = request.getParameter("type");
        String amountStr = request.getParameter("amount");
        double amount = 0;

        try {
            amount = Double.parseDouble(amountStr);
            if (amount <= 0) {
                request.setAttribute("error", "Amount must be greater than zero!");
                request.getRequestDispatcher("dashboard.jsp").forward(request, response);
                return;
            }
        } catch (Exception e) {
            request.setAttribute("error", "Invalid amount entered!");
            request.getRequestDispatcher("dashboard.jsp").forward(request, response);
            return;
        }

        TransactionDAO dao = new TransactionDAO();

        if ("WITHDRAW".equalsIgnoreCase(type)) {
            // Live balance check directly from DB
            double currentDbBalance = dao.getBalance(user.getId());
            
            if (amount > currentDbBalance) {
                request.setAttribute("error", "Insufficient balance!");
                request.getRequestDispatcher("dashboard.jsp").forward(request, response);
                return;
            }
            
            boolean success = dao.withdraw(user.getId(), amount);
            if (success) {
                request.setAttribute("message", "₹" + amount + " successfully withdrawn!");
            } else {
                request.setAttribute("error", "Withdrawal failed! Try again.");
            }
        } else if ("DEPOSIT".equalsIgnoreCase(type)) {
            boolean success = dao.deposit(user.getId(), amount);
            if (success) {
                request.setAttribute("message", "₹" + amount + " successfully deposited!");
            } else {
                request.setAttribute("error", "Deposit failed! Try again.");
            }
        }

        // Live balance update in session object
        double newBal = dao.getBalance(user.getId());
        user.setBalance(newBal);
        session.setAttribute("currentUser", user);

        request.getRequestDispatcher("dashboard.jsp").forward(request, response);
    }
}