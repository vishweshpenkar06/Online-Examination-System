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
import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;
import java.util.Optional;

@WebServlet("/admin/exams/edit")
public class AdminExamEditController extends HttpServlet {

    private final ExamAdminService examAdminService = new ExamAdminService();
    private final TaxonomyService taxonomyService = new TaxonomyService();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        int id = parseInt(request.getParameter("id"));
        Optional<Exam> exam = id > 0 ? examAdminService.findById(id) : Optional.empty();
        if (exam.isEmpty()) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }
        showForm(request, response, exam.get(), examAdminService.questionIds(id));
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        int id = parseInt(request.getParameter("id"));
        if (id <= 0 || examAdminService.findById(id).isEmpty()) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }
        Exam exam = readExam(request, id);
        List<Integer> questionIds = readQuestionIds(request);
        try {
            if (!examAdminService.update(exam, questionIds)) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND);
                return;
            }
            response.sendRedirect(request.getContextPath() + "/admin/exams?status=updated");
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
        exam.setGradeId(AdminExamCreateController.parseInt(request.getParameter("gradeId")));
        exam.setSubjectId(AdminExamCreateController.parseInt(request.getParameter("subjectId")));
        String duration = request.getParameter("durationMinutes");
        exam.setDurationMinutes(duration == null || duration.isBlank() ? null : AdminExamCreateController.parseInt(duration));
        exam.setMaxAttempts(AdminExamCreateController.parseInt(request.getParameter("maxAttempts")));
        exam.setPassPercent(AdminExamCreateController.parseInt(request.getParameter("passPercent")));
        exam.setNegativeMarking(AdminExamCreateController.parseDouble(request.getParameter("negativeMarking")));
        exam.setShuffleQuestions(request.getParameter("shuffleQuestions") != null);
        exam.setShuffleOptions(request.getParameter("shuffleOptions") != null);
        exam.setResultMode(request.getParameter("resultMode"));
        exam.setStatus(request.getParameter("status"));
        exam.setStartsAt(AdminExamCreateController.parseTimestamp(request.getParameter("startsAt")));
        exam.setEndsAt(AdminExamCreateController.parseTimestamp(request.getParameter("endsAt")));
        return exam;
    }

    private List<Integer> readQuestionIds(HttpServletRequest request) {
        String[] values = request.getParameterValues("questionIds");
        List<Integer> ids = new ArrayList<>();
        if (values != null) {
            Arrays.stream(values).forEach(value -> {
                int id = AdminExamCreateController.parseInt(value);
                if (id > 0) {
                    ids.add(id);
                }
            });
        }
        return ids;
    }

    private void showForm(HttpServletRequest request, HttpServletResponse response, Exam exam, List<Integer> selected)
            throws ServletException, IOException {
        request.setAttribute("pageTitle", "Edit exam");
        request.setAttribute("exam", exam);
        request.setAttribute("formAction", "/admin/exams/edit");
        request.setAttribute("formTitle", "Edit exam");
        request.setAttribute("grades", taxonomyService.grades());
        request.setAttribute("subjects", exam.getGradeId() > 0
                ? taxonomyService.subjectsForGrade(exam.getGradeId()) : taxonomyService.subjects(true));
        request.setAttribute("questionPool", examAdminService.questionPool(exam.getGradeId(), exam.getSubjectId()));
        request.setAttribute("selectedQuestionIds", selected);
        request.getRequestDispatcher("/WEB-INF/views/admin/exam-form.jsp").forward(request, response);
    }

    private int parseInt(String value) {
        return AdminExamCreateController.parseInt(value);
    }
}
