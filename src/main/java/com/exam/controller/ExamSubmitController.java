package com.exam.controller;

import com.exam.model.Question;
import com.exam.service.AlreadyAttemptedException;
import com.exam.service.ExamService;
import com.exam.util.SessionKeys;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@WebServlet("/student/exam/submit")
public class ExamSubmitController extends HttpServlet {

    private final ExamService examService = new ExamService();

    @Override
    @SuppressWarnings("unchecked")
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws IOException {
        HttpSession session = request.getSession();
        int studentId = (int) session.getAttribute(SessionKeys.USER_ID);
        List<Question> questions = (List<Question>) session.getAttribute(SessionKeys.EXAM_QUESTIONS);

        if (questions == null || questions.isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/student/exam");
            return;
        }

        Map<Integer, String> selections = new HashMap<>();
        for (Question question : questions) {
            selections.put(question.getId(), request.getParameter("q_" + question.getId()));
        }

        try {
            examService.submit(studentId, questions, selections);
        } catch (AlreadyAttemptedException e) {
            session.removeAttribute(SessionKeys.EXAM_QUESTIONS);
            response.sendRedirect(request.getContextPath() + "/student/result");
            return;
        }

        session.removeAttribute(SessionKeys.EXAM_QUESTIONS);
        response.sendRedirect(request.getContextPath() + "/student/result");
    }
}
