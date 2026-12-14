package com.exam.service;

import com.exam.dao.QuestionDAO;
import com.exam.model.Question;
import com.exam.util.DataAccessException;
import com.exam.util.ValidationUtil;

import java.sql.SQLException;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Optional;

public class QuestionService {

    private final QuestionDAO questionDAO;

    public QuestionService() {
        this(new QuestionDAO());
    }

    public QuestionService(QuestionDAO questionDAO) {
        this.questionDAO = questionDAO;
    }

    public List<Question> findAll() {
        try {
            return questionDAO.findAll();
        } catch (SQLException e) {
            throw new DataAccessException("Could not load questions", e);
        }
    }

    public List<Question> findPublished(Integer gradeId, Integer subjectId) {
        try {
            return questionDAO.findPublished(gradeId, subjectId);
        } catch (SQLException e) {
            throw new DataAccessException("Could not load published questions", e);
        }
    }

    public List<Question> findForExam(int examId) {
        try {
            return questionDAO.findForExam(examId);
        } catch (SQLException e) {
            throw new DataAccessException("Could not load exam questions", e);
        }
    }

    public List<Question> findFilteredPaged(Integer gradeId, Integer subjectId, String status, String query, int page, int size) {
        try {
            return questionDAO.findFilteredPaged(gradeId, subjectId, status, query, Math.max(0, (page - 1) * size), size);
        } catch (SQLException e) {
            throw new DataAccessException("Could not load questions", e);
        }
    }

    public int countFiltered(Integer gradeId, Integer subjectId, String status, String query) {
        try {
            return questionDAO.countFiltered(gradeId, subjectId, status, query);
        } catch (SQLException e) {
            throw new DataAccessException("Could not count questions", e);
        }
    }

    public boolean archive(int id) {
        try {
            return questionDAO.archive(id);
        } catch (SQLException e) {
            throw new DataAccessException("Could not archive question", e);
        }
    }

    public List<Question> findFiltered(Integer gradeId, Integer subjectId, String status, String query) {
        String cleanStatus = ValidationUtil.trim(status).toUpperCase(Locale.ROOT);
        String cleanQuery = ValidationUtil.trim(query).toLowerCase(Locale.ROOT);
        return findAll().stream()
                .filter(q -> gradeId == null || gradeId <= 0 || gradeId.equals(q.getGradeId()))
                .filter(q -> subjectId == null || subjectId <= 0 || subjectId.equals(q.getSubjectId()))
                .filter(q -> cleanStatus.isEmpty() || cleanStatus.equalsIgnoreCase(q.getStatus()))
                .filter(q -> cleanQuery.isEmpty() || q.getQuestionText().toLowerCase(Locale.ROOT).contains(cleanQuery))
                .toList();
    }

    public Optional<Question> findById(int id) {
        try {
            return questionDAO.findById(id);
        } catch (SQLException e) {
            throw new DataAccessException("Could not load question", e);
        }
    }

    public int count() {
        try {
            return questionDAO.count();
        } catch (SQLException e) {
            throw new DataAccessException("Could not count questions", e);
        }
    }

    public int create(Question question) {
        normalize(question);
        validate(question);
        try {
            return questionDAO.insert(question);
        } catch (SQLException e) {
            throw new DataAccessException("Could not create question", e);
        }
    }

    public boolean update(Question question) {
        if (question.getId() <= 0) {
            return false;
        }
        normalize(question);
        validate(question);
        try {
            return questionDAO.update(question);
        } catch (SQLException e) {
            throw new DataAccessException("Could not update question", e);
        }
    }

    public boolean delete(int id) {
        try {
            return questionDAO.delete(id);
        } catch (SQLException e) {
            throw new DataAccessException("Could not delete question", e);
        }
    }

    private void normalize(Question question) {
        question.setQuestionText(ValidationUtil.trim(question.getQuestionText()));
        question.setOptionA(ValidationUtil.trim(question.getOptionA()));
        question.setOptionB(ValidationUtil.trim(question.getOptionB()));
        question.setOptionC(ValidationUtil.trim(question.getOptionC()));
        question.setOptionD(ValidationUtil.trim(question.getOptionD()));
        question.setCorrectOption(ValidationUtil.trim(question.getCorrectOption()).toUpperCase(Locale.ROOT));
        question.setDifficulty(ValidationUtil.trim(question.getDifficulty()).toUpperCase(Locale.ROOT));
        if (question.getDifficulty().isEmpty()) {
            question.setDifficulty("MEDIUM");
        }
        if (question.getMarks() <= 0) {
            question.setMarks(1);
        }
        question.setExplanation(ValidationUtil.trim(question.getExplanation()));
        question.setStatus(ValidationUtil.trim(question.getStatus()).toUpperCase(Locale.ROOT));
        if (question.getStatus().isEmpty()) {
            question.setStatus("PUBLISHED");
        }
        if (question.getGradeId() != null && question.getGradeId() <= 0) {
            question.setGradeId(null);
        }
        if (question.getSubjectId() != null && question.getSubjectId() <= 0) {
            question.setSubjectId(null);
        }
        if (question.getTopicId() != null && question.getTopicId() <= 0) {
            question.setTopicId(null);
        }
    }

    private void validate(Question question) {
        Map<String, String> errors = ValidationUtil.validateQuestion(
                question.getQuestionText(),
                question.getOptionA(),
                question.getOptionB(),
                question.getOptionC(),
                question.getOptionD(),
                question.getCorrectOption(),
                question.getGradeId(),
                question.getSubjectId(),
                question.getTopicId(),
                question.getDifficulty(),
                question.getMarks(),
                question.getExplanation(),
                question.getStatus());
        validateTaxonomy(question, errors);
        if (!errors.isEmpty()) {
            throw new ValidationException(errors);
        }
    }

    private void validateTaxonomy(Question question, Map<String, String> errors) {
        if ("PUBLISHED".equalsIgnoreCase(question.getStatus())) {
            if (question.getGradeId() == null) {
                errors.put("gradeId", "Published questions need a grade.");
            }
            if (question.getSubjectId() == null) {
                errors.put("subjectId", "Published questions need a subject.");
            }
        }
        TaxonomyService taxonomyService = new TaxonomyService();
        if (question.getGradeId() != null && taxonomyService.gradeById(question.getGradeId()).isEmpty()) {
            errors.put("gradeId", "Choose a valid grade.");
        }
        if (question.getSubjectId() != null && question.getSubjectId() > 0
                && taxonomyService.subjects(false).stream().noneMatch(subject -> subject.getId() == question.getSubjectId())) {
            errors.put("subjectId", "Choose a valid subject.");
        }
        if (question.getGradeId() != null && question.getSubjectId() != null
                && !taxonomyService.gradeSubjectExists(question.getGradeId(), question.getSubjectId())) {
            errors.put("subjectId", "This subject is not assigned to the selected grade.");
        }
        if (question.getTopicId() != null && question.getTopicId() > 0) {
            boolean topicMatches = taxonomyService.topics(
                    question.getGradeId() == null ? 0 : question.getGradeId(),
                    question.getSubjectId() == null ? 0 : question.getSubjectId())
                    .stream().anyMatch(topic -> topic.getId() == question.getTopicId());
            if (!topicMatches) {
                errors.put("topicId", "Choose a topic for this grade and subject.");
            }
        }
    }
}
