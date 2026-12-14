package com.exam.controller;

import com.exam.model.Question;
import com.exam.service.ExamService;
import com.exam.util.SessionKeys;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.util.List;

@WebServlet("/student/exam")
public class ExamController extends HttpServlet {

    private final ExamService examService = new ExamService();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        int studentId = (int) session.getAttribute(SessionKeys.USER_ID);

        if (examService.hasAttempted(studentId)) {
            response.sendRedirect(request.getContextPath() + "/student/result");
            return;
        }

        List<Question> questions = examService.getQuestions();
        if (questions.isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/student/dashboard?status=noQuestions");
            return;
        }

        session.setAttribute(SessionKeys.EXAM_QUESTIONS, questions);
        request.setAttribute("questions", questions);
        request.getRequestDispatcher("/WEB-INF/views/student/exam.jsp").forward(request, response);
    }
}
