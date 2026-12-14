package com.exam.controller;

import com.exam.dao.UserDAO;
import com.exam.model.User;
import com.exam.service.TaxonomyService;
import com.exam.util.DataAccessException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.SQLException;
import java.util.List;

@WebServlet("/admin/users")
public class AdminUsersController extends HttpServlet {

    private final UserDAO userDAO = new UserDAO();
    private final TaxonomyService taxonomyService = new TaxonomyService();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setAttribute("pageTitle", "Users");
        request.setAttribute("users", findUsers());
        request.setAttribute("grades", taxonomyService.grades());
        request.getRequestDispatcher("/WEB-INF/views/admin/users.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws IOException {
        int userId = parseInt(request.getParameter("id"));
        Integer gradeId = parseNullableInt(request.getParameter("gradeId"));
        if (userId > 0) {
            try {
                userDAO.updateGrade(userId, gradeId);
            } catch (SQLException e) {
                throw new DataAccessException("Could not update user grade", e);
            }
        }
        response.sendRedirect(request.getContextPath() + "/admin/users?status=updated");
    }

    private List<User> findUsers() {
        try {
            return userDAO.findAll();
        } catch (SQLException e) {
            throw new DataAccessException("Could not load users", e);
        }
    }

    private int parseInt(String value) {
        try {
            return Integer.parseInt(value);
        } catch (NumberFormatException e) {
            return 0;
        }
    }

    private Integer parseNullableInt(String value) {
        if (value == null || value.isBlank()) {
            return null;
        }
        int parsed = parseInt(value);
        return parsed > 0 ? parsed : null;
    }
}
