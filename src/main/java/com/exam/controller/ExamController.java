package com.exam.controller;

import com.exam.model.Question;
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

@WebServlet("/student/exam")
public class ExamController extends HttpServlet {

    private final ExamService examService = new ExamService();
    private final ExamSessionService sessionService = new ExamSessionService();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        String examId = request.getParameter("examId");
        if (examId != null && !examId.isBlank()) {
            response.sendRedirect(request.getContextPath() + "/student/exam/start?examId=" + examId);
            return;
        }

        Object examIdObj = session.getAttribute(SessionKeys.EXAM_ID);
        Object sessionIdObj = session.getAttribute(SessionKeys.EXAM_SESSION_ID);
        if (examIdObj instanceof Integer id) {
            int studentId = (int) session.getAttribute(SessionKeys.USER_ID);
            var started = sessionIdObj instanceof Integer sessionId
                    ? sessionService.findById(sessionId).flatMap(found -> sessionService.findInProgress(studentId, id))
                    : sessionService.findInProgress(studentId, id);
            if (started.isPresent() && examService.findExam(id).isPresent()) {
                request.setAttribute("exam", examService.findExam(id).orElseThrow());
                request.setAttribute("questions", started.get().questions());
                request.setAttribute("selections", started.get().selections());
                request.setAttribute("flagged", started.get().flagged());
                request.setAttribute("currentIndex", started.get().currentIndex());
                request.setAttribute("examSessionId", started.get().session().getId());
                request.setAttribute("remainingSeconds", remainingSeconds(started.get()));
                request.getRequestDispatcher("/WEB-INF/views/student/exam.jsp").forward(request, response);
                return;
            }
        }

        response.sendRedirect(request.getContextPath() + "/student/dashboard?status=chooseExam");
    }

    private int remainingSeconds(ExamSessionService.StartedExam started) {
        if (started.session().getDeadlineAt() == null) {
            return 0;
        }
        return (int) Math.max(0, (started.session().getDeadlineAt().getTime() - System.currentTimeMillis()) / 1000);
    }
}
