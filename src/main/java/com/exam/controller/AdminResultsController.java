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
        if ("csv".equals(request.getParameter("export"))) {
            writeCsv(response, examService.findAllResults(gradeId, subjectId, examId));
            return;
        }
        int page = Math.max(1, parseInt(request.getParameter("page"), 1));
        int size = 20;
        int total = examService.countResults(gradeId, subjectId, examId);
        int totalPages = Math.max(1, (int) Math.ceil(total / (double) size));
        page = Math.min(page, totalPages);
        List<Result> results = examService.findResultsPaged(gradeId, subjectId, examId, page, size);

        request.setAttribute("pageTitle", "Results");
        request.setAttribute("results", results);
        request.setAttribute("currentPage", page);
        request.setAttribute("totalPages", totalPages);
        request.setAttribute("grades", taxonomyService.grades());
        request.setAttribute("subjects", gradeId != null && gradeId > 0
                ? taxonomyService.subjectsForGrade(gradeId) : taxonomyService.subjects(true));
        request.setAttribute("exams", examAdminService.findAll());
        request.setAttribute("selectedGradeId", gradeId);
        request.setAttribute("selectedSubjectId", subjectId);
        request.setAttribute("selectedExamId", examId);
        request.setAttribute("attemptCount", total);
        request.setAttribute("averagePercent", examService.averagePercent(gradeId, subjectId, examId));
        request.setAttribute("passCount", examService.countPassedResults(gradeId, subjectId, examId));
        request.getRequestDispatcher("/WEB-INF/views/admin/results.jsp").forward(request, response);
    }

    private void writeCsv(HttpServletResponse response, List<Result> results) throws IOException {
        response.setContentType("text/csv;charset=UTF-8");
        response.setHeader("Content-Disposition", "attachment; filename=\"exam-results.csv\"");
        StringBuilder csv = new StringBuilder();
        csv.append("student,email,grade,subject,exam,attempt,score,max_marks,percent,passed,submitted_at\n");
        for (Result result : results) {
            csv.append(csvField(result.getStudentName())).append(',')
                    .append(csvField(result.getStudentEmail())).append(',')
                    .append(csvField(result.getGradeLabel())).append(',')
                    .append(csvField(result.getSubjectName())).append(',')
                    .append(csvField(result.getExamTitle())).append(',')
                    .append(result.getAttemptNo()).append(',')
                    .append(result.getScore()).append(',')
                    .append(result.getMaxMarks()).append(',')
                    .append(result.getPercentage()).append(',')
                    .append(result.isPassed()).append(',')
                    .append(csvField(String.valueOf(result.getSubmittedAt())))
                    .append('\n');
        }
        response.getWriter().write(csv.toString());
    }

    private String csvField(String value) {
        if (value == null) {
            return "";
        }
        return "\"" + value.replace("\"", "\"\"") + "\"";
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
