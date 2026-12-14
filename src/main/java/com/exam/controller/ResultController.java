package com.exam.controller;

import com.exam.model.Result;
import com.exam.model.ResultAnswer;
import com.exam.service.ExamService;
import com.exam.util.SessionKeys;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;

@WebServlet("/student/result")
public class ResultController extends HttpServlet {

    private final ExamService examService = new ExamService();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        int studentId = (int) session.getAttribute(SessionKeys.USER_ID);
        int resultId = parseInt(request.getParameter("resultId"));
        int examId = parseInt(request.getParameter("examId"));

        Optional<Result> result;
        if (resultId > 0) {
            result = examService.findResultById(resultId)
                    .filter(r -> r.getStudentId() == studentId);
        } else if (examId > 0) {
            result = examService.findLatestResult(studentId, examId);
        } else {
            result = examService.findResult(studentId);
        }

        if (result.isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/student/dashboard?status=noResult");
            return;
        }

        if (result.get().getExamId() != null) {
            examService.findExam(result.get().getExamId()).ifPresent(exam -> request.setAttribute("exam", exam));
        }
        Object examObj = request.getAttribute("exam");
        String resultMode = examObj instanceof com.exam.model.Exam exam ? exam.getResultMode() : "IMMEDIATE";
        boolean showReview = resultMode == null || "IMMEDIATE".equals(resultMode);
        List<ResultAnswer> answers = showReview ? examService.findAnswers(result.get().getId()) : List.of();
        request.setAttribute("result", result.get());
        request.setAttribute("answers", answers);
        request.setAttribute("correctCount", answers.stream().filter(ResultAnswer::isCorrect).count());
        request.setAttribute("incorrectCount", answers.stream().filter(answer -> !answer.isCorrect()).count());
        request.setAttribute("topicStats", showReview ? buildTopicStats(answers) : List.of());
        request.getRequestDispatcher("/WEB-INF/views/student/result.jsp").forward(request, response);
    }

    private List<Map<String, Object>> buildTopicStats(List<ResultAnswer> answers) {
        Map<String, Map<String, Object>> byTopic = new LinkedHashMap<>();
        for (ResultAnswer answer : answers) {
            String key = (answer.getSubjectName() == null ? "General" : answer.getSubjectName())
                    + " · " + (answer.getTopicName() == null || answer.getTopicName().isBlank() ? "General" : answer.getTopicName());
            Map<String, Object> stat = byTopic.computeIfAbsent(key, ignored -> {
                Map<String, Object> value = new LinkedHashMap<>();
                value.put("name", key);
                value.put("total", 0);
                value.put("correct", 0);
                return value;
            });
            stat.put("total", ((Integer) stat.get("total")) + 1);
            if (answer.isCorrect()) {
                stat.put("correct", ((Integer) stat.get("correct")) + 1);
            }
        }
        List<Map<String, Object>> stats = new ArrayList<>();
        for (Map<String, Object> stat : byTopic.values()) {
            int total = (Integer) stat.get("total");
            int correct = (Integer) stat.get("correct");
            stat.put("percent", total == 0 ? 0 : Math.round(correct * 100f / total));
            stats.add(stat);
        }
        return stats;
    }

    private int parseInt(String value) {
        try {
            return Integer.parseInt(value);
        } catch (NumberFormatException e) {
            return 0;
        }
    }
}
