package com.exam.controller;

import com.exam.model.Grade;
import com.exam.model.Subject;
import com.exam.model.Topic;
import com.exam.service.TaxonomyService;
import com.exam.service.ValidationException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.util.HashMap;
import java.util.Map;

@WebServlet("/admin/taxonomy")
public class AdminTaxonomyController extends HttpServlet {

    private final TaxonomyService taxonomyService = new TaxonomyService();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        showPage(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = value(request.getParameter("action"));
        try {
            switch (action) {
                case "subjectCreate" -> {
                    Subject subject = readSubject(request, 0);
                    taxonomyService.createSubject(subject);
                }
                case "subjectUpdate" -> {
                    int id = parseInt(request.getParameter("id"));
                    Subject subject = readSubject(request, id);
                    subject.setId(id);
                    taxonomyService.updateSubject(subject);
                }
                case "subjectToggle" -> {
                    int id = parseInt(request.getParameter("id"));
                    taxonomyService.subjects(false).stream()
                            .filter(s -> s.getId() == id)
                            .findFirst()
                            .ifPresent(subject -> {
                                subject.setActive(!subject.isActive());
                                taxonomyService.updateSubject(subject);
                            });
                }
                case "topicCreate" -> {
                    Topic topic = new Topic();
                    topic.setGradeId(parseInt(request.getParameter("gradeId")));
                    topic.setSubjectId(parseInt(request.getParameter("subjectId")));
                    topic.setName(value(request.getParameter("topicName")));
                    taxonomyService.createTopic(topic);
                }
                case "topicUpdate" -> taxonomyService.updateTopic(
                        parseInt(request.getParameter("id")), value(request.getParameter("topicName")));
                case "topicDelete" -> taxonomyService.deleteTopic(parseInt(request.getParameter("id")));
                case "assignSubject" -> taxonomyService.assignSubject(
                        parseInt(request.getParameter("gradeId")), parseInt(request.getParameter("subjectId")));
                case "removeSubject" -> taxonomyService.removeSubject(
                        parseInt(request.getParameter("gradeId")), parseInt(request.getParameter("subjectId")));
                default -> throw new ValidationException(Map.of("action", "Choose a valid action."));
            }
            response.sendRedirect(request.getContextPath() + "/admin/taxonomy?status=saved");
        } catch (ValidationException e) {
            request.setAttribute("errors", e.getErrors());
            showPage(request, response);
        }
    }

    private Subject readSubject(HttpServletRequest request, int id) {
        Subject subject = new Subject();
        subject.setId(id);
        subject.setName(value(request.getParameter("subjectName")));
        subject.setSlug(TaxonomyService.slugify(value(request.getParameter("slug"))));
        subject.setAccentColor(value(request.getParameter("accentColor")));
        subject.setSortOrder(parseInt(request.getParameter("sortOrder")));
        subject.setActive(request.getParameter("active") != null);
        return subject;
    }

    private void showPage(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setAttribute("pageTitle", "Grades and subjects");
        request.setAttribute("grades", taxonomyService.grades());
        request.setAttribute("subjects", taxonomyService.subjects(false));
        request.setAttribute("subjectsByGrade", taxonomyService.subjectsByGradeMap());
        int gradeId = parseInt(request.getParameter("gradeId"));
        int subjectId = parseInt(request.getParameter("subjectId"));
        request.setAttribute("topics", gradeId > 0 && subjectId > 0 ? taxonomyService.topics(gradeId, subjectId) : java.util.List.of());
        request.setAttribute("selectedGradeId", gradeId);
        request.setAttribute("selectedSubjectId", subjectId);
        request.getRequestDispatcher("/WEB-INF/views/admin/taxonomy.jsp").forward(request, response);
    }

    private String value(String value) {
        return value == null ? "" : value.trim();
    }

    private int parseInt(String value) {
        try {
            return Integer.parseInt(value);
        } catch (NumberFormatException e) {
            return 0;
        }
    }
}
