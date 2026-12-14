package com.exam.controller;

import com.exam.service.ExamSessionService;
import com.exam.util.SessionKeys;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.util.HashMap;
import java.util.LinkedHashSet;
import java.util.Map;
import java.util.Set;

@WebServlet("/student/exam/save")
public class ExamSaveController extends HttpServlet {

    private final ExamSessionService sessionService = new ExamSessionService();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws IOException {
        HttpSession session = request.getSession(false);
        Object sessionIdObj = session == null ? null : session.getAttribute(SessionKeys.EXAM_SESSION_ID);
        int sessionId = sessionIdObj instanceof Integer id ? id : parseInt(request.getParameter("examSessionId"));
        if (sessionId <= 0) {
            response.setStatus(HttpServletResponse.SC_NO_CONTENT);
            return;
        }
        Map<Integer, String> selections = new HashMap<>();
        request.getParameterMap().forEach((name, values) -> {
            if (name.startsWith("q_") && values.length > 0) {
                try {
                    selections.put(Integer.parseInt(name.substring(2)), values[0]);
                } catch (NumberFormatException ignored) {
                    // Ignore malformed answer field.
                }
            }
        });
        Set<Integer> flagged = new LinkedHashSet<>();
        String flaggedParam = request.getParameter("flaggedIds");
        if (flaggedParam != null && !flaggedParam.isBlank()) {
            for (String part : flaggedParam.split(",")) {
                try {
                    flagged.add(Integer.parseInt(part.trim()));
                } catch (NumberFormatException ignored) {
                    // Skip malformed flag.
                }
            }
        }
        try {
            sessionService.saveProgress(sessionId, selections, flagged, parseInt(request.getParameter("currentIndex")));
            response.setStatus(HttpServletResponse.SC_NO_CONTENT);
        } catch (IllegalStateException e) {
            response.setStatus(HttpServletResponse.SC_CONFLICT);
        }
    }

    private int parseInt(String value) {
        try {
            return Integer.parseInt(value);
        } catch (NumberFormatException e) {
            return 0;
        }
    }
}
