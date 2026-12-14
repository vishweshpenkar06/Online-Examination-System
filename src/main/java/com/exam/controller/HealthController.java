package com.exam.controller;

import com.exam.util.DBConnection;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.Connection;

@WebServlet("/health")
public class HealthController extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException {
        response.setContentType("text/plain;charset=UTF-8");
        try (Connection connection = DBConnection.getConnection()) {
            if (connection == null || !connection.isValid(2)) {
                throw new IllegalStateException("Database connection invalid");
            }
            response.setStatus(HttpServletResponse.SC_OK);
            response.getWriter().write("ok\n");
        } catch (Exception e) {
            response.setStatus(HttpServletResponse.SC_SERVICE_UNAVAILABLE);
            response.getWriter().write("unavailable\n");
        }
    }
}
