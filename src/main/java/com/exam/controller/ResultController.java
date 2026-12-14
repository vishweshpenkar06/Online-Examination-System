package com.exam.controller;

import com.exam.model.Result;
import com.exam.service.ExamService;
import com.exam.util.SessionKeys;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.util.Optional;

@WebServlet("/student/result")
public class ResultController extends HttpServlet {

    private final ExamService examService = new ExamService();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        int studentId = (int) request.getSession().getAttribute(SessionKeys.USER_ID);

        Optional<Result> result = examService.findResult(studentId);
        if (result.isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/student/dashboard?status=noResult");
            return;
        }

        request.setAttribute("result", result.get());
        request.setAttribute("answers", examService.findAnswers(result.get().getId()));
        request.getRequestDispatcher("/WEB-INF/views/student/result.jsp").forward(request, response);
    }
}
