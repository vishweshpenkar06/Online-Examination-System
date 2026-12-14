package com.exam.controller;

import com.exam.service.AuthService;
import com.exam.service.TaxonomyService;
import com.exam.service.ValidationException;
import com.exam.util.SessionKeys;
import com.exam.util.ValidationUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;

@WebServlet("/register")
public class RegisterController extends HttpServlet {

    private final AuthService authService = new AuthService();
    private final TaxonomyService taxonomyService = new TaxonomyService();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (isLoggedIn(request)) {
            redirectToDashboard(request, response);
            return;
        }
        request.setAttribute("grades", taxonomyService.grades());
        request.getRequestDispatcher("/WEB-INF/views/auth/register.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (isLoggedIn(request)) {
            redirectToDashboard(request, response);
            return;
        }

        String name = request.getParameter("name");
        String email = request.getParameter("email");
        String password = request.getParameter("password");
        String confirmPassword = request.getParameter("confirmPassword");
        Integer gradeId = parseNullableInt(request.getParameter("gradeId"));

        try {
            authService.register(name, email, password, confirmPassword, gradeId);
            response.sendRedirect(request.getContextPath() + "/login?status=registered");
        } catch (ValidationException e) {
            request.setAttribute("errors", e.getErrors());
            request.setAttribute("name", ValidationUtil.trim(name));
            request.setAttribute("email", ValidationUtil.trim(email));
            request.setAttribute("gradeId", gradeId);
            request.setAttribute("grades", taxonomyService.grades());
            request.getRequestDispatcher("/WEB-INF/views/auth/register.jsp").forward(request, response);
        }
    }

    private Integer parseNullableInt(String value) {
        if (value == null || value.isBlank()) {
            return null;
        }
        try {
            int parsed = Integer.parseInt(value);
            return parsed > 0 ? parsed : null;
        } catch (NumberFormatException e) {
            return null;
        }
    }

    private boolean isLoggedIn(HttpServletRequest request) {
        HttpSession session = request.getSession(false);
        return session != null && session.getAttribute(SessionKeys.USER_ID) != null;
    }

    private void redirectToDashboard(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        HttpSession session = request.getSession(false);
        String role = session == null ? null : (String) session.getAttribute(SessionKeys.USER_ROLE);
        String target = "ADMIN".equals(role) ? "/admin/dashboard" : "/student/dashboard";
        response.sendRedirect(request.getContextPath() + target);
    }
}
