package com.exam.controller;

import com.exam.model.Exam;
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
import java.sql.Timestamp;
import java.util.List;
import java.util.Optional;

@WebServlet("/student/exam/start")
public class ExamStartController extends HttpServlet {

    private final ExamService examService = new ExamService();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        int studentId = (int) session.getAttribute(SessionKeys.USER_ID);
        Object gradeObj = session.getAttribute(SessionKeys.GRADE_ID);
        int studentGradeId = gradeObj instanceof Integer grade ? grade : 0;
        int examId = parseInt(request.getParameter("examId"));

        Optional<Exam> exam = examId > 0 ? examService.findExam(examId) : Optional.empty();
        if (exam.isEmpty() || !exam.get().isPublished() || !examService.isWithinWindow(exam.get())) {
            response.sendRedirect(request.getContextPath() + "/student/dashboard?status=noExam");
            return;
        }
        if (studentGradeId <= 0 || exam.get().getGradeId() != studentGradeId) {
            response.sendRedirect(request.getContextPath() + "/student/dashboard?status=wrongGrade");
            return;
        }
        int used = examService.attemptsUsed(studentId, exam.get().getId());
        if (used >= exam.get().getMaxAttempts()) {
            response.sendRedirect(request.getContextPath() + "/student/result?examId=" + exam.get().getId());
            return;
        }
        if (!examService.canStartExam(studentGradeId, exam.get(), used)) {
            response.sendRedirect(request.getContextPath() + "/student/dashboard?status=noExam");
            return;
        }

        List<Question> questions = examService.questionsForExam(exam.get());
        if (questions.isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/student/dashboard?status=noQuestions");
            return;
        }

        long startedAtMillis = System.currentTimeMillis();
        session.setAttribute(SessionKeys.EXAM_QUESTIONS, questions);
        session.setAttribute(SessionKeys.EXAM_ID, exam.get().getId());
        session.setAttribute(SessionKeys.EXAM_STARTED_AT, startedAtMillis);
        request.setAttribute("exam", exam.get());
        request.setAttribute("questions", questions);
        request.setAttribute("startedAtMillis", startedAtMillis);
        request.getRequestDispatcher("/WEB-INF/views/student/exam.jsp").forward(request, response);
    }

    private int parseInt(String value) {
        try {
            return Integer.parseInt(value);
        } catch (NumberFormatException e) {
            return 0;
        }
    }
}
