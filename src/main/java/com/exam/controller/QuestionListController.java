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
        request.setAttribute("questions", questionService.findFiltered(gradeId, subjectId, status, null));
        request.setAttribute("grades", taxonomyService.grades());
        request.setAttribute("subjects", gradeId != null && gradeId > 0
                ? taxonomyService.subjectsForGrade(gradeId) : taxonomyService.subjects(true));
        request.setAttribute("selectedGradeId", gradeId);
        request.setAttribute("selectedSubjectId", subjectId);
        request.setAttribute("selectedStatus", status);
        request.getRequestDispatcher("/WEB-INF/views/admin/questions.jsp").forward(request, response);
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
