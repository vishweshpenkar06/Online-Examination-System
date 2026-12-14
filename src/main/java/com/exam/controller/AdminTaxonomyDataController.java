package com.exam.controller;

import com.exam.model.Subject;
import com.exam.model.Topic;
import com.exam.service.TaxonomyService;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.util.List;

@WebServlet("/admin/taxonomy-data")
public class AdminTaxonomyDataController extends HttpServlet {

    private final TaxonomyService taxonomyService = new TaxonomyService();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException {
        int gradeId = parseInt(request.getParameter("gradeId"));
        int subjectId = parseInt(request.getParameter("subjectId"));
        List<Subject> subjects = gradeId > 0 ? taxonomyService.subjectsForGrade(gradeId) : taxonomyService.subjects(true);
        List<Topic> topics = gradeId > 0 && subjectId > 0 ? taxonomyService.topics(gradeId, subjectId) : List.of();

        response.setContentType("application/json;charset=UTF-8");
        response.setHeader("Cache-Control", "no-store");
        StringBuilder json = new StringBuilder();
        json.append("{\"subjects\":[");
        for (int i = 0; i < subjects.size(); i++) {
            if (i > 0) json.append(',');
            Subject s = subjects.get(i);
            json.append("{\"id\":").append(s.getId())
                    .append(",\"name\":\"").append(escapeJson(s.getName())).append("\"}");
        }
        json.append("],\"topics\":[");
        for (int i = 0; i < topics.size(); i++) {
            if (i > 0) json.append(',');
            Topic t = topics.get(i);
            json.append("{\"id\":").append(t.getId())
                    .append(",\"name\":\"").append(escapeJson(t.getName())).append("\"}");
        }
        json.append("]}");
        response.getWriter().write(json.toString());
    }

    private String escapeJson(String value) {
        if (value == null) {
            return "";
        }
        return value.replace("\\", "\\\\").replace("\"", "\\\"")
                .replace("\n", "\\n").replace("\r", "\\r").replace("\t", "\\t");
    }

    private int parseInt(String value) {
        try {
            return Integer.parseInt(value);
        } catch (NumberFormatException e) {
            return 0;
        }
    }
}
