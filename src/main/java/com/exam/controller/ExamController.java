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
        String examId = request.getParameter("examId");
        if (examId != null && !examId.isBlank()) {
            response.sendRedirect(request.getContextPath() + "/student/exam/start?examId=" + examId);
            return;
        }

        Object questionsObj = session.getAttribute(SessionKeys.EXAM_QUESTIONS);
        Object examIdObj = session.getAttribute(SessionKeys.EXAM_ID);
        if (questionsObj instanceof List<?> list && !list.isEmpty() && examIdObj instanceof Integer id) {
            if (examService.findExam(id).isPresent()) {
                request.setAttribute("exam", examService.findExam(id).orElseThrow());
                request.setAttribute("questions", list);
                request.setAttribute("startedAtMillis", session.getAttribute(SessionKeys.EXAM_STARTED_AT));
                request.getRequestDispatcher("/WEB-INF/views/student/exam.jsp").forward(request, response);
                return;
            }
        }

        response.sendRedirect(request.getContextPath() + "/student/dashboard?status=chooseExam");
    }
}
