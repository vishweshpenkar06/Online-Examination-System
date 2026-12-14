package com.exam.controller;

import com.exam.model.Exam;
import com.exam.service.ExamService;
import com.exam.service.ExamSessionService;
import com.exam.util.SessionKeys;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.util.Optional;

@WebServlet("/student/exam/start")
public class ExamStartController extends HttpServlet {

    private final ExamService examService = new ExamService();
    private final ExamSessionService sessionService = new ExamSessionService();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        int studentId = (int) session.getAttribute(SessionKeys.USER_ID);
        int studentGradeId = gradeId(session);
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
        Optional<ExamSessionService.StartedExam> inProgress = sessionService.findInProgress(studentId, exam.get().getId());
        if (inProgress.isEmpty() && examService.attemptsUsed(studentId, exam.get().getId()) >= exam.get().getMaxAttempts()) {
            response.sendRedirect(request.getContextPath() + "/student/result?examId=" + exam.get().getId());
            return;
        }
        request.setAttribute("exam", exam.get());
        request.setAttribute("inProgress", inProgress.orElse(null));
        request.setAttribute("answeredCount", inProgress.map(started -> started.selections().size()).orElse(0));
        request.setAttribute("remainingSeconds", remainingSeconds(inProgress.orElse(null), exam.get()));
        request.getRequestDispatcher("/WEB-INF/views/student/exam-start.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        int studentId = (int) session.getAttribute(SessionKeys.USER_ID);
        int studentGradeId = gradeId(session);
        int examId = parseInt(request.getParameter("examId"));
        Optional<Exam> exam = examId > 0 ? examService.findExam(examId) : Optional.empty();
        if (exam.isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/student/dashboard?status=noExam");
            return;
        }
        ExamSessionService.StartedExam started;
        try {
            started = sessionService.startOrResume(studentId, studentGradeId, exam.get());
        } catch (IllegalStateException e) {
            response.sendRedirect(request.getContextPath() + "/student/dashboard?status=noExam");
            return;
        }
        session.setAttribute(SessionKeys.EXAM_QUESTIONS, started.questions());
        session.setAttribute(SessionKeys.EXAM_ID, exam.get().getId());
        session.setAttribute(SessionKeys.EXAM_STARTED_AT, started.session().getStartedAt().getTime());
        session.setAttribute(SessionKeys.EXAM_SESSION_ID, started.session().getId());
        request.setAttribute("exam", exam.get());
        request.setAttribute("questions", started.questions());
        request.setAttribute("selections", started.selections());
        request.setAttribute("flagged", started.flagged());
        request.setAttribute("currentIndex", started.currentIndex());
        request.setAttribute("examSessionId", started.session().getId());
        request.setAttribute("remainingSeconds", remainingSeconds(started, exam.get()));
        request.getRequestDispatcher("/WEB-INF/views/student/exam.jsp").forward(request, response);
    }

    private int remainingSeconds(ExamSessionService.StartedExam started, Exam exam) {
        if (started != null && started.session().getDeadlineAt() != null) {
            return (int) Math.max(0, (started.session().getDeadlineAt().getTime() - System.currentTimeMillis()) / 1000);
        }
        return exam.getDurationMinutes() == null ? 0 : exam.getDurationMinutes() * 60;
    }

    private int gradeId(HttpSession session) {
        Object gradeObj = session.getAttribute(SessionKeys.GRADE_ID);
        return gradeObj instanceof Integer grade ? grade : 0;
    }

    private int parseInt(String value) {
        try {
            return Integer.parseInt(value);
        } catch (NumberFormatException e) {
            return 0;
        }
    }
}
