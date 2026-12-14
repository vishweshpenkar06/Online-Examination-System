package com.exam.controller;

import com.exam.model.Exam;
import com.exam.service.ExamAdminService;
import com.exam.service.TaxonomyService;
import com.exam.service.ValidationException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.util.Arrays;
import java.util.List;
import java.util.Optional;

@WebServlet("/admin/exams")
public class AdminExamListController extends HttpServlet {

    private final ExamAdminService examAdminService = new ExamAdminService();
    private final TaxonomyService taxonomyService = new TaxonomyService();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setAttribute("pageTitle", "Exams");
        request.setAttribute("exams", examAdminService.findAll());
        request.setAttribute("grades", taxonomyService.grades());
        request.setAttribute("subjects", taxonomyService.subjects(false));
        request.getRequestDispatcher("/WEB-INF/views/admin/exams.jsp").forward(request, response);
    }
}
