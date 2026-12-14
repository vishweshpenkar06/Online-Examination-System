package com.exam.controller;

import com.exam.service.ExamAdminService;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;

@WebServlet("/admin/exams/delete")
public class AdminExamDeleteController extends HttpServlet {

    private final ExamAdminService examAdminService = new ExamAdminService();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws IOException {
        int id = AdminExamCreateController.parseInt(request.getParameter("id"));
        if (id > 0) {
            examAdminService.delete(id);
        }
        response.sendRedirect(request.getContextPath() + "/admin/exams?status=deleted");
    }
}
