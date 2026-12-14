package com.exam.service;

import com.exam.dao.QuestionDAO;
import com.exam.dao.ResultDAO;
import com.exam.model.Question;
import com.exam.model.Result;
import com.exam.model.ResultAnswer;
import com.exam.util.DataAccessException;

import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Optional;

public class ExamService {

    private final QuestionDAO questionDAO;
    private final ResultDAO resultDAO;

    public ExamService() {
        this(new QuestionDAO(), new ResultDAO());
    }

    public ExamService(QuestionDAO questionDAO, ResultDAO resultDAO) {
        this.questionDAO = questionDAO;
        this.resultDAO = resultDAO;
    }

    public List<Question> getQuestions() {
        try {
            return questionDAO.findAll();
        } catch (SQLException e) {
            throw new DataAccessException("Could not load exam questions", e);
        }
    }

    public int questionCount() {
        try {
            return questionDAO.count();
        } catch (SQLException e) {
            throw new DataAccessException("Could not count questions", e);
        }
    }

    public boolean hasAttempted(int studentId) {
        try {
            return resultDAO.existsByStudentId(studentId);
        } catch (SQLException e) {
            throw new DataAccessException("Could not check exam attempt", e);
        }
    }

    public Optional<Result> findResult(int studentId) {
        try {
            return resultDAO.findByStudentId(studentId);
        } catch (SQLException e) {
            throw new DataAccessException("Could not load result", e);
        }
    }

    public List<ResultAnswer> findAnswers(int resultId) {
        try {
            return resultDAO.findAnswers(resultId);
        } catch (SQLException e) {
            throw new DataAccessException("Could not load result answers", e);
        }
    }

    public int submit(int studentId, List<Question> questions, Map<Integer, String> selections) {
        Result result = new Result();
        result.setStudentId(studentId);
        result.setScore(score(questions, selections));
        result.setTotal(questions.size());

        try {
            return resultDAO.save(result, buildAnswers(questions, selections));
        } catch (SQLException e) {
            if (e.getErrorCode() == 1062 || "23000".equals(e.getSQLState())) {
                throw new AlreadyAttemptedException();
            }
            throw new DataAccessException("Could not save result", e);
        }
    }

    public static int score(List<Question> questions, Map<Integer, String> selections) {
        int score = 0;
        for (Question question : questions) {
            String selected = normalizeOption(selections == null ? null : selections.get(question.getId()));
            if (selected != null && selected.equals(question.getCorrectOption())) {
                score++;
            }
        }
        return score;
    }

    static List<ResultAnswer> buildAnswers(List<Question> questions, Map<Integer, String> selections) {
        List<ResultAnswer> answers = new ArrayList<>();
        for (int i = 0; i < questions.size(); i++) {
            Question question = questions.get(i);
            ResultAnswer answer = new ResultAnswer();
            answer.setQuestionNo(i + 1);
            answer.setQuestionText(question.getQuestionText());
            answer.setOptionA(question.getOptionA());
            answer.setOptionB(question.getOptionB());
            answer.setOptionC(question.getOptionC());
            answer.setOptionD(question.getOptionD());
            answer.setCorrectOption(question.getCorrectOption());
            answer.setSelectedOption(normalizeOption(selections == null ? null : selections.get(question.getId())));
            answers.add(answer);
        }
        return answers;
    }

    public static String normalizeOption(String value) {
        if (value == null) {
            return null;
        }
        String option = value.trim().toUpperCase(Locale.ROOT);
        return option.matches("[ABCD]") ? option : null;
    }
}
