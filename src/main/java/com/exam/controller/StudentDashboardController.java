package com.exam.controller;

import com.exam.dao.UserDAO;
import com.exam.model.Exam;
import com.exam.model.Grade;
import com.exam.model.Result;
import com.exam.model.User;
import com.exam.service.ExamService;
import com.exam.service.ExamSessionService;
import com.exam.service.TaxonomyService;
import com.exam.util.SessionKeys;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.util.List;
import java.util.Optional;

@WebServlet("/student/dashboard")
public class StudentDashboardController extends HttpServlet {

    private final ExamService examService = new ExamService();
    private final TaxonomyService taxonomyService = new TaxonomyService();
    private final ExamSessionService sessionService = new ExamSessionService();
    private final UserDAO userDAO = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        int studentId = (int) session.getAttribute(SessionKeys.USER_ID);
        Integer gradeId = session.getAttribute(SessionKeys.GRADE_ID) instanceof Integer id ? id : null;

        if (gradeId == null) {
            try {
                Optional<User> user = userDAO.findById(studentId);
                if (user.isPresent() && user.get().getGradeId() != null) {
                    gradeId = user.get().getGradeId();
                    session.setAttribute(SessionKeys.GRADE_ID, gradeId);
                    request.setAttribute("studentGradeLabel", user.get().getGradeLabel());
                }
            } catch (Exception ignored) {
                // Dashboard can still render catalogue prompts without a grade.
            }
        }

        List<Result> results = examService.findStudentResults(studentId);
        Grade grade = gradeId == null ? null : taxonomyService.gradeById(gradeId).orElse(null);
        request.setAttribute("studentGrade", grade);
        if (grade != null) {
            request.setAttribute("studentGradeLabel", grade.getLabel());
            List<Exam> exams = examService.publishedExamsForGrade(grade.getId());
            for (Exam exam : exams) {
                List<Result> examResults = results.stream()
                        .filter(result -> Integer.valueOf(exam.getId()).equals(result.getExamId()))
                        .toList();
                exam.setAttemptsUsed(examResults.size());
                if (!examResults.isEmpty()) {
                    Result latest = examResults.get(0);
                    exam.setLatestResultId(latest.getId());
                    exam.setLatestPercent(latest.getPercentage());
                }
            }
            java.util.Map<Integer, Boolean> inProgressByExam = new java.util.HashMap<>();
            for (Exam exam : exams) {
                inProgressByExam.put(exam.getId(), sessionService.hasInProgress(studentId, exam.getId()));
            }
            request.setAttribute("inProgressByExam", inProgressByExam);
            request.setAttribute("exams", exams);
            request.setAttribute("subjects", taxonomyService.subjectsForGrade(grade.getId()));
            request.setAttribute("leaderboard", examService.findGradeLeaderboard(grade.getId(), 5));
        }

        request.setAttribute("results", results);
        request.setAttribute("latestResult", results.isEmpty() ? null : results.get(0));
        request.setAttribute("result", results.isEmpty() ? null : results.get(0));
        request.setAttribute("questionCount", examService.questionCount());

        request.getRequestDispatcher("/WEB-INF/views/student/dashboard.jsp").forward(request, response);
    }
}
