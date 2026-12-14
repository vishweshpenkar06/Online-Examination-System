package com.exam.controller;

import com.exam.model.Question;
import com.exam.service.QuestionService;
import com.exam.service.TaxonomyService;
import com.exam.service.ValidationException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.util.List;

@WebServlet("/admin/questions/new")
public class QuestionCreateController extends HttpServlet {

    private final QuestionService questionService = new QuestionService();
    private final TaxonomyService taxonomyService = new TaxonomyService();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        showForm(request, response, new Question());
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        Question question = readQuestion(request);
        try {
            questionService.create(question);
            response.sendRedirect(request.getContextPath() + "/admin/questions?status=created");
        } catch (ValidationException e) {
            request.setAttribute("errors", e.getErrors());
            showForm(request, response, question);
        }
    }

    private Question readQuestion(HttpServletRequest request) {
        Question question = new Question();
        question.setQuestionText(request.getParameter("questionText"));
        question.setOptionA(request.getParameter("optionA"));
        question.setOptionB(request.getParameter("optionB"));
        question.setOptionC(request.getParameter("optionC"));
        question.setOptionD(request.getParameter("optionD"));
        question.setCorrectOption(request.getParameter("correctOption"));
        question.setGradeId(parseNullableInt(request.getParameter("gradeId")));
        question.setSubjectId(parseNullableInt(request.getParameter("subjectId")));
        question.setTopicId(parseNullableInt(request.getParameter("topicId")));
        question.setDifficulty(request.getParameter("difficulty"));
        question.setMarks(parseInt(request.getParameter("marks"), 1));
        question.setExplanation(request.getParameter("explanation"));
        question.setStatus(request.getParameter("status"));
        return question;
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

    private int parseInt(String value, int fallback) {
        try {
            return Integer.parseInt(value);
        } catch (NumberFormatException e) {
            return fallback;
        }
    }

    private void showForm(HttpServletRequest request, HttpServletResponse response, Question question)
            throws ServletException, IOException {
        request.setAttribute("question", question);
        request.setAttribute("grades", taxonomyService.grades());
        request.setAttribute("subjects", taxonomyService.subjects(false));
        int gradeId = question.getGradeId() == null ? 0 : question.getGradeId();
        int subjectId = question.getSubjectId() == null ? 0 : question.getSubjectId();
        request.setAttribute("subjectsForGrade", gradeId > 0 ? taxonomyService.subjectsForGrade(gradeId) : taxonomyService.subjects(true));
        request.setAttribute("topics", gradeId > 0 && subjectId > 0 ? taxonomyService.topics(gradeId, subjectId) : List.of());
        request.setAttribute("formAction", "/admin/questions/new");
        request.setAttribute("formTitle", "Add question");
        request.getRequestDispatcher("/WEB-INF/views/admin/question-form.jsp").forward(request, response);
    }
}
