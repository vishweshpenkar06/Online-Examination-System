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
    }

    private void validate(Question question) {
        Map<String, String> errors = ValidationUtil.validateQuestion(
                question.getQuestionText(),
                question.getOptionA(),
                question.getOptionB(),
                question.getOptionC(),
                question.getOptionD(),
                question.getCorrectOption());
        if (!errors.isEmpty()) {
            throw new ValidationException(errors);
        }
    }
}
