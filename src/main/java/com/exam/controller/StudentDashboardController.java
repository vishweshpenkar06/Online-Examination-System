package com.exam.controller;

import com.exam.service.ExamService;
import com.exam.util.SessionKeys;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;

@WebServlet("/student/dashboard")
public class StudentDashboardController extends HttpServlet {

    private final ExamService examService = new ExamService();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        int studentId = (int) request.getSession().getAttribute(SessionKeys.USER_ID);

        examService.findResult(studentId).ifPresentOrElse(
                result -> request.setAttribute("result", result),
                () -> request.setAttribute("questionCount", examService.questionCount()));

        request.getRequestDispatcher("/WEB-INF/views/student/dashboard.jsp").forward(request, response);
    }
}
