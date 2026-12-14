package com.exam.controller;

import com.exam.service.QuestionService;
import com.exam.service.TaxonomyService;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;

@WebServlet("/admin/questions")
public class QuestionListController extends HttpServlet {

    private final QuestionService questionService = new QuestionService();
    private final TaxonomyService taxonomyService = new TaxonomyService();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        Integer gradeId = parseNullableInt(request.getParameter("gradeId"));
        Integer subjectId = parseNullableInt(request.getParameter("subjectId"));
        String status = request.getParameter("status");
        String query = request.getParameter("q");
        int page = Math.max(1, parseInt(request.getParameter("page"), 1));
        int size = 20;
        int total = questionService.countFiltered(gradeId, subjectId, status, query);
        int totalPages = Math.max(1, (int) Math.ceil(total / (double) size));
        page = Math.min(page, totalPages);
        request.setAttribute("questions", questionService.findFilteredPaged(gradeId, subjectId, status, query, page, size));
        request.setAttribute("currentPage", page);
        request.setAttribute("totalPages", totalPages);
        request.setAttribute("totalQuestions", total);
        request.setAttribute("searchQuery", query);
        request.setAttribute("grades", taxonomyService.grades());
        request.setAttribute("subjects", gradeId != null && gradeId > 0
                ? taxonomyService.subjectsForGrade(gradeId) : taxonomyService.subjects(true));
        request.setAttribute("selectedGradeId", gradeId);
        request.setAttribute("selectedSubjectId", subjectId);
        request.setAttribute("selectedStatus", status);
        request.getRequestDispatcher("/WEB-INF/views/admin/questions.jsp").forward(request, response);
    }

    private int parseInt(String value, int fallback) {
        try {
            return Integer.parseInt(value);
        } catch (NumberFormatException e) {
            return fallback;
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
}
