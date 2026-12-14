package com.exam.service;

import com.exam.dao.TaxonomyDAO;
import com.exam.model.Grade;
import com.exam.model.Subject;
import com.exam.model.Topic;
import com.exam.util.DataAccessException;
import com.exam.util.ValidationUtil;

import java.sql.SQLException;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Optional;

public class TaxonomyService {

    private final TaxonomyDAO taxonomyDAO;

    public TaxonomyService() {
        this(new TaxonomyDAO());
    }

    public TaxonomyService(TaxonomyDAO taxonomyDAO) {
        this.taxonomyDAO = taxonomyDAO;
    }

    public List<Grade> grades() {
        try {
            return taxonomyDAO.findGrades();
        } catch (SQLException e) {
            throw new DataAccessException("Could not load grades", e);
        }
    }

    public Optional<Grade> gradeById(int id) {
        try {
            return taxonomyDAO.findGradeById(id);
        } catch (SQLException e) {
            throw new DataAccessException("Could not load grade", e);
        }
    }

    public List<Subject> subjects(boolean activeOnly) {
        try {
            return taxonomyDAO.findSubjects(activeOnly);
        } catch (SQLException e) {
            throw new DataAccessException("Could not load subjects", e);
        }
    }

    public List<Subject> subjectsForGrade(int gradeId) {
        try {
            return taxonomyDAO.findSubjectsByGrade(gradeId);
        } catch (SQLException e) {
            throw new DataAccessException("Could not load grade subjects", e);
        }
    }

    public java.util.Map<Integer, List<Subject>> subjectsByGradeMap() {
        try {
            return taxonomyDAO.findSubjectsByGradeMap();
        } catch (SQLException e) {
            throw new DataAccessException("Could not load grade subjects", e);
        }
    }

    public List<Topic> topics(int gradeId, int subjectId) {
        try {
            return taxonomyDAO.findTopics(gradeId, subjectId);
        } catch (SQLException e) {
            throw new DataAccessException("Could not load topics", e);
        }
    }

    public boolean gradeSubjectExists(int gradeId, int subjectId) {
        try {
            return taxonomyDAO.gradeSubjectExists(gradeId, subjectId);
        } catch (SQLException e) {
            throw new DataAccessException("Could not check grade subject", e);
        }
    }

    public int createSubject(Subject subject) {
        normalizeSubject(subject);
        validateSubject(subject);
        try {
            return taxonomyDAO.insertSubject(subject);
        } catch (SQLException e) {
            throw new DataAccessException("Could not create subject", e);
        }
    }

    public boolean updateSubject(Subject subject) {
        normalizeSubject(subject);
        validateSubject(subject);
        try {
            return taxonomyDAO.updateSubject(subject);
        } catch (SQLException e) {
            throw new DataAccessException("Could not update subject", e);
        }
    }

    public int createTopic(Topic topic) {
        topic.setName(ValidationUtil.trim(topic.getName()));
        Map<String, String> errors = new LinkedHashMap<>();
        if (topic.getGradeId() <= 0) {
            errors.put("gradeId", "Choose a grade.");
        }
        if (topic.getSubjectId() <= 0) {
            errors.put("subjectId", "Choose a subject.");
        }
        if (topic.getName().isEmpty()) {
            errors.put("topicName", "Enter a topic name.");
        } else if (topic.getName().length() > 120) {
            errors.put("topicName", "Topic must be 120 characters or fewer.");
        }
        if (!errors.isEmpty()) {
            throw new ValidationException(errors);
        }
        if (!gradeSubjectExists(topic.getGradeId(), topic.getSubjectId())) {
            errors.put("subjectId", "Assign this subject to the grade first.");
            throw new ValidationException(errors);
        }
        try {
            return taxonomyDAO.insertTopic(topic);
        } catch (SQLException e) {
            throw new DataAccessException("Could not create topic", e);
        }
    }

    public boolean updateTopic(int id, String name) {
        String clean = ValidationUtil.trim(name);
        if (id <= 0 || clean.isEmpty() || clean.length() > 120) {
            throw new ValidationException(Map.of("topicName", "Enter a topic name up to 120 characters."));
        }
        Topic topic = new Topic();
        topic.setId(id);
        topic.setName(clean);
        try {
            return taxonomyDAO.updateTopic(topic);
        } catch (SQLException e) {
            throw new DataAccessException("Could not update topic", e);
        }
    }

    public boolean deleteTopic(int id) {
        try {
            return taxonomyDAO.deleteTopic(id);
        } catch (SQLException e) {
            throw new DataAccessException("Could not delete topic", e);
        }
    }

    public void assignSubject(int gradeId, int subjectId) {
        try {
            taxonomyDAO.assignSubjectToGrade(gradeId, subjectId);
        } catch (SQLException e) {
            throw new DataAccessException("Could not assign subject", e);
        }
    }

    public void removeSubject(int gradeId, int subjectId) {
        try {
            taxonomyDAO.removeSubjectFromGrade(gradeId, subjectId);
        } catch (SQLException e) {
            throw new DataAccessException("Could not remove subject", e);
        }
    }

    public static String slugify(String value) {
        String slug = ValidationUtil.trim(value).toLowerCase(Locale.ROOT)
                .replaceAll("[^a-z0-9]+", "-")
                .replaceAll("(^-|-$)", "");
        return slug.isEmpty() ? "subject" : slug;
    }

    private void normalizeSubject(Subject subject) {
        subject.setName(ValidationUtil.trim(subject.getName()));
        String slug = ValidationUtil.trim(subject.getSlug());
        subject.setSlug(slug.isEmpty() ? slugify(subject.getName()) : slugify(slug));
        subject.setAccentColor(ValidationUtil.trim(subject.getAccentColor()));
        if (!subject.getAccentColor().matches("^#[0-9a-fA-F]{6}$")) {
            subject.setAccentColor("");
        }
    }

    private void validateSubject(Subject subject) {
        Map<String, String> errors = new LinkedHashMap<>();
        if (subject.getName().isEmpty()) {
            errors.put("subjectName", "Enter a subject name.");
        } else if (subject.getName().length() > 80) {
            errors.put("subjectName", "Subject must be 80 characters or fewer.");
        }
        if (!errors.isEmpty()) {
            throw new ValidationException(errors);
        }
    }
}
