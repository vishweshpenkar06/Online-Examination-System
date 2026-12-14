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

@WebServlet("/admin/questions/new")
public class QuestionCreateController extends HttpServlet {

    private final QuestionService questionService = new QuestionService();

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
        return question;
    }

    private void showForm(HttpServletRequest request, HttpServletResponse response, Question question)
            throws ServletException, IOException {
        request.setAttribute("question", question);
        request.setAttribute("formAction", "/admin/questions/new");
        request.setAttribute("formTitle", "Add question");
        request.getRequestDispatcher("/WEB-INF/views/admin/question-form.jsp").forward(request, response);
    }
}
