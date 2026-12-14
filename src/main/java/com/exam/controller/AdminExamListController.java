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
        int page = Math.max(1, parseInt(request.getParameter("page"), 1));
        int size = 20;
        int total = examAdminService.countAll();
        int totalPages = Math.max(1, (int) Math.ceil(total / (double) size));
        page = Math.min(page, totalPages);
        request.setAttribute("pageTitle", "Exams");
        request.setAttribute("exams", examAdminService.findAllPaged(page, size));
        request.setAttribute("currentPage", page);
        request.setAttribute("totalPages", totalPages);
        request.setAttribute("grades", taxonomyService.grades());
        request.setAttribute("subjects", taxonomyService.subjects(false));
        request.getRequestDispatcher("/WEB-INF/views/admin/exams.jsp").forward(request, response);
    }

    private int parseInt(String value, int fallback) {
        try {
            return Integer.parseInt(value);
        } catch (NumberFormatException e) {
            return fallback;
        }
    }
}
