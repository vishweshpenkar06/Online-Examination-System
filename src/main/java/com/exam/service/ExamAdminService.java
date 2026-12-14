package com.exam.service;

import com.exam.dao.ExamDAO;
import com.exam.dao.QuestionDAO;
import com.exam.model.Exam;
import com.exam.model.Question;
import com.exam.util.DataAccessException;
import com.exam.util.ValidationUtil;

import java.sql.SQLException;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Optional;

public class ExamAdminService {

    private final ExamDAO examDAO;
    private final QuestionDAO questionDAO;
    private final TaxonomyService taxonomyService;

    public ExamAdminService() {
        this(new ExamDAO(), new QuestionDAO(), new TaxonomyService());
    }

    public ExamAdminService(ExamDAO examDAO, QuestionDAO questionDAO, TaxonomyService taxonomyService) {
        this.examDAO = examDAO;
        this.questionDAO = questionDAO;
        this.taxonomyService = taxonomyService;
    }

    public List<Exam> findAll() {
        try {
            return examDAO.findAll();
        } catch (SQLException e) {
            throw new DataAccessException("Could not load exams", e);
        }
    }

    public Optional<Exam> findById(int id) {
        try {
            return examDAO.findById(id);
        } catch (SQLException e) {
            throw new DataAccessException("Could not load exam", e);
        }
    }

    public List<Question> questionPool(int gradeId, int subjectId) {
        try {
            return questionDAO.findPublished(gradeId > 0 ? gradeId : null, subjectId > 0 ? subjectId : null);
        } catch (SQLException e) {
            throw new DataAccessException("Could not load question pool", e);
        }
    }

    public List<Integer> questionIds(int examId) {
        try {
            return examDAO.findQuestionIds(examId);
        } catch (SQLException e) {
            throw new DataAccessException("Could not load exam questions", e);
        }
    }

    public int create(Exam exam, List<Integer> questionIds) {
        normalize(exam);
        List<Integer> cleanIds = cleanQuestionIds(questionIds);
        validate(exam, cleanIds);
        try {
            return examDAO.insertWithQuestions(exam, cleanIds);
        } catch (SQLException e) {
            throw new DataAccessException("Could not create exam", e);
        }
    }

    public List<Exam> findAllPaged(int page, int size) {
        try {
            return examDAO.findAllPaged(Math.max(0, (page - 1) * size), size);
        } catch (SQLException e) {
            throw new DataAccessException("Could not load exams", e);
        }
    }

    public int countAll() {
        try {
            return examDAO.countAll();
        } catch (SQLException e) {
            throw new DataAccessException("Could not count exams", e);
        }
    }

    public boolean update(Exam exam, List<Integer> questionIds) {
        if (exam.getId() <= 0) {
            return false;
        }
        normalize(exam);
        List<Integer> cleanIds = cleanQuestionIds(questionIds);
        validate(exam, cleanIds);
        try {
            return examDAO.updateWithQuestions(exam, cleanIds);
        } catch (SQLException e) {
            throw new DataAccessException("Could not update exam", e);
        }
    }

    public boolean delete(int id) {
        return archive(id);
    }

    public boolean archive(int id) {
        try {
            return examDAO.archive(id);
        } catch (SQLException e) {
            throw new DataAccessException("Could not archive exam", e);
        }
    }

    public int count() {
        return findAll().size();
    }

    private void normalize(Exam exam) {
        exam.setTitle(ValidationUtil.trim(exam.getTitle()));
        exam.setInstructions(ValidationUtil.trim(exam.getInstructions()));
        exam.setStatus(ValidationUtil.trim(exam.getStatus()).toUpperCase(Locale.ROOT));
        if (exam.getStatus().isEmpty()) {
            exam.setStatus("DRAFT");
        }
        exam.setResultMode(ValidationUtil.trim(exam.getResultMode()).toUpperCase(Locale.ROOT));
        if (exam.getResultMode().isEmpty()) {
            exam.setResultMode("IMMEDIATE");
        }
        if (exam.getMaxAttempts() <= 0) {
            exam.setMaxAttempts(1);
        }
        if (exam.getDurationMinutes() != null && exam.getDurationMinutes() <= 0) {
            exam.setDurationMinutes(null);
        }
    }

    private List<Integer> cleanQuestionIds(List<Integer> questionIds) {
        LinkedHashSet<Integer> clean = new LinkedHashSet<>();
        if (questionIds != null) {
            for (Integer id : questionIds) {
                if (id != null && id > 0) {
                    clean.add(id);
                }
            }
        }
        return new ArrayList<>(clean);
    }

    private void validate(Exam exam, List<Integer> questionIds) {
        Map<String, String> errors = new LinkedHashMap<>();
        if (exam.getTitle().isEmpty()) {
            errors.put("title", "Enter an exam title.");
        } else if (exam.getTitle().length() > 180) {
            errors.put("title", "Title must be 180 characters or fewer.");
        }
        if (exam.getGradeId() <= 0 || taxonomyService.gradeById(exam.getGradeId()).isEmpty()) {
            errors.put("gradeId", "Choose a valid grade.");
        }
        if (exam.getSubjectId() <= 0) {
            errors.put("subjectId", "Choose a subject.");
        } else if (exam.getGradeId() > 0 && !taxonomyService.gradeSubjectExists(exam.getGradeId(), exam.getSubjectId())) {
            errors.put("subjectId", "This subject is not assigned to the selected grade.");
        }
        if (exam.getDurationMinutes() != null && (exam.getDurationMinutes() < 1 || exam.getDurationMinutes() > 600)) {
            errors.put("durationMinutes", "Duration must be between 1 and 600 minutes, or blank.");
        }
        if (exam.getMaxAttempts() < 1 || exam.getMaxAttempts() > 20) {
            errors.put("maxAttempts", "Attempts must be between 1 and 20.");
        }
        if (exam.getPassPercent() < 0 || exam.getPassPercent() > 100) {
            errors.put("passPercent", "Pass mark must be between 0 and 100.");
        }
        if (exam.getNegativeMarking() < 0 || exam.getNegativeMarking() > 100) {
            errors.put("negativeMarking", "Negative marking must be 0 or more.");
        }
        if (!exam.getStatus().matches("DRAFT|PUBLISHED|ARCHIVED")) {
            errors.put("status", "Choose a valid status.");
        }
        if (!exam.getResultMode().matches("IMMEDIATE|SCORE_ONLY|HIDDEN")) {
            errors.put("resultMode", "Choose how results are shown.");
        }
        if (exam.getStartsAt() != null && exam.getEndsAt() != null && exam.getEndsAt().before(exam.getStartsAt())) {
            errors.put("endsAt", "End date must be after start date.");
        }
        if ("PUBLISHED".equals(exam.getStatus()) && questionIds.isEmpty()) {
            errors.put("questionIds", "Add at least one question before publishing.");
        }

        if (!questionIds.isEmpty()) {
            try {
                for (Integer questionId : questionIds) {
                    Optional<Question> question = questionDAO.findById(questionId);
                    if (question.isEmpty() || !"PUBLISHED".equals(question.get().getStatus())) {
                        errors.put("questionIds", "Every exam question must be published.");
                        break;
                    }
                    Question q = question.get();
                    if (q.getGradeId() == null || q.getGradeId() != exam.getGradeId()
                            || q.getSubjectId() == null || q.getSubjectId() != exam.getSubjectId()) {
                        errors.put("questionIds", "Exam questions must match the exam grade and subject.");
                        break;
                    }
                }
            } catch (SQLException e) {
                throw new DataAccessException("Could not validate exam questions", e);
            }
        }

        if (!errors.isEmpty()) {
            throw new ValidationException(errors);
        }
    }

    static Timestamp parseTimestamp(String value) {
        String clean = ValidationUtil.trim(value);
        if (clean.isEmpty()) {
            return null;
        }
        try {
            return Timestamp.valueOf(clean.replace('T', ' '));
        } catch (IllegalArgumentException e) {
            return Timestamp.valueOf(clean + ":00");
        }
    }
}
