package com.exam.controller;

import com.exam.service.AuthService;
import com.exam.service.ValidationException;
import com.exam.util.SessionKeys;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;

@WebServlet("/account/password")
public class PasswordChangeController extends HttpServlet {

    private final AuthService authService = new AuthService();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setAttribute("pageTitle", "Change password");
        request.getRequestDispatcher("/WEB-INF/views/account/password.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        int userId = (int) request.getSession().getAttribute(SessionKeys.USER_ID);
        String role = (String) request.getSession().getAttribute(SessionKeys.USER_ROLE);
        try {
            authService.changePassword(
                    userId,
                    request.getParameter("currentPassword"),
                    request.getParameter("newPassword"),
                    request.getParameter("confirmPassword"));
            String target = "ADMIN".equals(role) ? "/admin/dashboard" : "/student/dashboard";
            response.sendRedirect(request.getContextPath() + target + "?status=passwordChanged");
        } catch (ValidationException e) {
            request.setAttribute("errors", e.getErrors());
            request.setAttribute("pageTitle", "Change password");
            request.getRequestDispatcher("/WEB-INF/views/account/password.jsp").forward(request, response);
        }
    }
}
