package com.exam.controller;

import com.exam.model.Result;
import com.exam.service.ExamAdminService;
import com.exam.service.ExamService;
import com.exam.service.TaxonomyService;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.util.List;

@WebServlet("/admin/results")
public class AdminResultsController extends HttpServlet {

    private final ExamService examService = new ExamService();
    private final ExamAdminService examAdminService = new ExamAdminService();
    private final TaxonomyService taxonomyService = new TaxonomyService();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        Integer gradeId = parseNullableInt(request.getParameter("gradeId"));
        Integer subjectId = parseNullableInt(request.getParameter("subjectId"));
        Integer examId = parseNullableInt(request.getParameter("examId"));
        List<Result> results = examService.findAllResults(gradeId, subjectId, examId);

        request.setAttribute("pageTitle", "Results");
        request.setAttribute("results", results);
        request.setAttribute("grades", taxonomyService.grades());
        request.setAttribute("subjects", gradeId != null && gradeId > 0
                ? taxonomyService.subjectsForGrade(gradeId) : taxonomyService.subjects(true));
        request.setAttribute("exams", examAdminService.findAll());
        request.setAttribute("selectedGradeId", gradeId);
        request.setAttribute("selectedSubjectId", subjectId);
        request.setAttribute("selectedExamId", examId);
        request.setAttribute("attemptCount", results.size());
        request.setAttribute("averagePercent", results.isEmpty() ? 0
                : Math.round(results.stream().mapToInt(Result::getPercentage).average().orElse(0)));
        request.setAttribute("passCount", results.stream().filter(Result::isPassed).count());
        request.getRequestDispatcher("/WEB-INF/views/admin/results.jsp").forward(request, response);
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
