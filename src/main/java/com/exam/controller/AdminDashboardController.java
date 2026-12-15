package com.exam.controller;

import com.exam.service.AuthService;
import com.exam.service.ExamAdminService;
import com.exam.service.ExamService;
import com.exam.service.QuestionService;
import com.exam.service.TaxonomyService;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;

@WebServlet("/admin/dashboard")
public class AdminDashboardController extends HttpServlet {

    private final AuthService authService = new AuthService();
    private final QuestionService questionService = new QuestionService();
    private final ExamAdminService examAdminService = new ExamAdminService();
    private final ExamService examService = new ExamService();
    private final TaxonomyService taxonomyService = new TaxonomyService();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setAttribute("studentCount", authService.countStudents());
        request.setAttribute("questionCount", questionService.count());
        request.setAttribute("examCount", examAdminService.count());
        request.setAttribute("subjectCount", taxonomyService.subjects(false).size());
        request.setAttribute("questions", questionService.findAll());
        request.setAttribute("recentResults", examService.findRecentResults(8));
        request.getRequestDispatcher("/WEB-INF/views/admin/dashboard.jsp").forward(request, response);
    }
}
