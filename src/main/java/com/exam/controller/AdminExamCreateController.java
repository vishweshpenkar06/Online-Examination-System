package com.exam.controller;

import com.exam.model.Exam;
import com.exam.service.ExamAdminService;
import com.exam.service.TaxonomyService;
import com.exam.service.ValidationException;
import com.exam.util.SessionKeys;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;
import java.util.Optional;

@WebServlet("/admin/exams/new")
public class AdminExamCreateController extends HttpServlet {

    private final ExamAdminService examAdminService = new ExamAdminService();
    private final TaxonomyService taxonomyService = new TaxonomyService();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        Exam exam = new Exam();
        exam.setGradeId(parseInt(request.getParameter("gradeId")));
        exam.setSubjectId(parseInt(request.getParameter("subjectId")));
        showForm(request, response, exam, List.of());
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        Exam exam = readExam(request, 0);
        Object userId = request.getSession().getAttribute(SessionKeys.USER_ID);
        if (userId instanceof Integer id) {
            exam.setCreatedBy(id);
        }
        List<Integer> questionIds = readQuestionIds(request);
        try {
            examAdminService.create(exam, questionIds);
            response.sendRedirect(request.getContextPath() + "/admin/exams?status=created");
        } catch (ValidationException e) {
            request.setAttribute("errors", e.getErrors());
            showForm(request, response, exam, questionIds);
        }
    }

    private Exam readExam(HttpServletRequest request, int id) {
        Exam exam = new Exam();
        exam.setId(id);
        exam.setTitle(request.getParameter("title"));
        exam.setInstructions(request.getParameter("instructions"));
        exam.setGradeId(parseInt(request.getParameter("gradeId")));
        exam.setSubjectId(parseInt(request.getParameter("subjectId")));
        String duration = request.getParameter("durationMinutes");
        exam.setDurationMinutes(duration == null || duration.isBlank() ? null : parseInt(duration));
        exam.setMaxAttempts(parseInt(request.getParameter("maxAttempts")));
        exam.setPassPercent(parseInt(request.getParameter("passPercent")));
        exam.setNegativeMarking(parseDouble(request.getParameter("negativeMarking")));
        exam.setShuffleQuestions(request.getParameter("shuffleQuestions") != null);
        exam.setShuffleOptions(request.getParameter("shuffleOptions") != null);
        exam.setResultMode(request.getParameter("resultMode"));
        exam.setStatus(request.getParameter("status"));
        exam.setStartsAt(parseTimestamp(request.getParameter("startsAt")));
        exam.setEndsAt(parseTimestamp(request.getParameter("endsAt")));
        return exam;
    }

    private List<Integer> readQuestionIds(HttpServletRequest request) {
        String[] values = request.getParameterValues("questionIds");
        List<Integer> ids = new ArrayList<>();
        if (values != null) {
            Arrays.stream(values).forEach(value -> {
                int id = parseInt(value);
                if (id > 0) {
                    ids.add(id);
                }
            });
        }
        return ids;
    }

    private void showForm(HttpServletRequest request, HttpServletResponse response, Exam exam, List<Integer> selected)
            throws ServletException, IOException {
        request.setAttribute("pageTitle", "Create exam");
        request.setAttribute("exam", exam);
        request.setAttribute("formAction", "/admin/exams/new");
        request.setAttribute("formTitle", "Create exam");
        request.setAttribute("grades", taxonomyService.grades());
        request.setAttribute("subjects", exam.getGradeId() > 0
                ? taxonomyService.subjectsForGrade(exam.getGradeId()) : taxonomyService.subjects(true));
        request.setAttribute("questionPool", examAdminService.questionPool(exam.getGradeId(), exam.getSubjectId()));
        request.setAttribute("selectedQuestionIds", selected);
        request.getRequestDispatcher("/WEB-INF/views/admin/exam-form.jsp").forward(request, response);
    }

    static int parseInt(String value) {
        try {
            return Integer.parseInt(value);
        } catch (NumberFormatException e) {
            return 0;
        }
    }

    static double parseDouble(String value) {
        try {
            return Double.parseDouble(value);
        } catch (NumberFormatException e) {
            return 0;
        }
    }

    static Timestamp parseTimestamp(String value) {
        if (value == null || value.isBlank()) {
            return null;
        }
        try {
            return Timestamp.valueOf(value.replace('T', ' '));
        } catch (IllegalArgumentException e) {
            try {
                return Timestamp.valueOf(value.replace('T', ' ') + ":00");
            } catch (IllegalArgumentException ignored) {
                return null;
            }
        }
    }
}
