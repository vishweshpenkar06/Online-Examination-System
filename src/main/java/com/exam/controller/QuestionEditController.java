package com.exam.controller;

import com.exam.model.Question;
import com.exam.service.QuestionService;
import com.exam.service.ValidationException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.util.Optional;

@WebServlet("/admin/questions/edit")
public class QuestionEditController extends HttpServlet {

    private final QuestionService questionService = new QuestionService();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        int id = parseId(request.getParameter("id"));
        Optional<Question> question = id > 0 ? questionService.findById(id) : Optional.empty();
        if (question.isEmpty()) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }
        showForm(request, response, question.get());
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        int id = parseId(request.getParameter("id"));
        if (id <= 0) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        Question question = readQuestion(request);
        question.setId(id);
        try {
            if (!questionService.update(question)) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND);
                return;
            }
            response.sendRedirect(request.getContextPath() + "/admin/questions?status=updated");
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
        return question;
    }

    private void showForm(HttpServletRequest request, HttpServletResponse response, Question question)
            throws ServletException, IOException {
        request.setAttribute("question", question);
        request.setAttribute("formAction", "/admin/questions/edit");
        request.setAttribute("formTitle", "Edit question");
        request.getRequestDispatcher("/WEB-INF/views/admin/question-form.jsp").forward(request, response);
    }

    private int parseId(String value) {
        try {
            return Integer.parseInt(value);
        } catch (NumberFormatException e) {
            return -1;
        }
    }
}
