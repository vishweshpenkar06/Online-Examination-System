package com.exam.controller;

import com.exam.model.Exam;
import com.exam.model.Question;
import com.exam.service.AlreadyAttemptedException;
import com.exam.service.ExamService;
import com.exam.service.ExamSessionService;
import com.exam.util.SessionKeys;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.sql.Timestamp;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;

@WebServlet("/student/exam/submit")
public class ExamSubmitController extends HttpServlet {

    private final ExamService examService = new ExamService();
    private final ExamSessionService sessionService = new ExamSessionService();

    @Override
    @SuppressWarnings("unchecked")
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws IOException {
        HttpSession session = request.getSession();
        int studentId = (int) session.getAttribute(SessionKeys.USER_ID);
        List<Question> questions = (List<Question>) session.getAttribute(SessionKeys.EXAM_QUESTIONS);
        Object examIdObj = session.getAttribute(SessionKeys.EXAM_ID);
        Object startedObj = session.getAttribute(SessionKeys.EXAM_STARTED_AT);
        Object sessionIdObj = session.getAttribute(SessionKeys.EXAM_SESSION_ID);
        if (sessionIdObj instanceof Integer sessionId && examIdObj instanceof Integer examId) {
            var started = sessionService.findInProgress(studentId, examId)
                    .filter(found -> found.session().getId() == sessionId || sessionService.findById(sessionId).isPresent());
            if (started.isPresent()) {
                questions = started.get().questions();
                startedObj = started.get().session().getStartedAt().getTime();
            }
        }

        if (questions == null || questions.isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/student/dashboard?status=chooseExam");
            return;
        }

        Map<Integer, String> selections = new HashMap<>();
        for (Question question : questions) {
            selections.put(question.getId(), request.getParameter("q_" + question.getId()));
        }

        try {
            if (examIdObj instanceof Integer examId) {
                Optional<Exam> exam = examService.findExam(examId);
                if (exam.isEmpty() || !exam.get().isPublished()) {
                    clearExamSession(session);
                    response.sendRedirect(request.getContextPath() + "/student/dashboard?status=noExam");
                    return;
                }
                long startedAtMillis = startedObj instanceof Long value ? value : System.currentTimeMillis();
                Object gradeObj = session.getAttribute(SessionKeys.GRADE_ID);
                int studentGradeId = gradeObj instanceof Integer grade ? grade : 0;
                if (studentGradeId <= 0 || exam.get().getGradeId() != studentGradeId
                        || !examService.startedBeforeWindowEnd(exam.get(), startedAtMillis)) {
                    clearExamSession(session);
                    response.sendRedirect(request.getContextPath() + "/student/dashboard?status=wrongGrade");
                    return;
                }
                if (examService.isExpired(exam.get(), startedAtMillis)) {
                    clearExamSession(session);
                    response.sendRedirect(request.getContextPath() + "/student/dashboard?status=expired");
                    return;
                }
                int usedSeconds = (int) Math.max(0, (System.currentTimeMillis() - startedAtMillis) / 1000);
                if (exam.get().getDurationMinutes() != null) {
                    usedSeconds = Math.min(usedSeconds, exam.get().getDurationMinutes() * 60);
                }
                int resultId = examService.submitExam(
                        studentId, exam.get(), questions, selections,
                        new Timestamp(startedAtMillis), usedSeconds);
                if (sessionIdObj instanceof Integer sessionId) {
                    sessionService.delete(sessionId);
                }
                clearExamSession(session);
                response.sendRedirect(request.getContextPath() + "/student/result?resultId=" + resultId);
                return;
            }

            examService.submit(studentId, questions, selections);
            clearExamSession(session);
            response.sendRedirect(request.getContextPath() + "/student/result");
        } catch (AlreadyAttemptedException e) {
            clearExamSession(session);
            if (examIdObj instanceof Integer examId) {
                response.sendRedirect(request.getContextPath() + "/student/result?examId=" + examId);
            } else {
                response.sendRedirect(request.getContextPath() + "/student/result");
            }
        }
    }

    private void clearExamSession(HttpSession session) {
        session.removeAttribute(SessionKeys.EXAM_QUESTIONS);
        session.removeAttribute(SessionKeys.EXAM_ID);
        session.removeAttribute(SessionKeys.EXAM_STARTED_AT);
        session.removeAttribute(SessionKeys.EXAM_SESSION_ID);
    }
}
