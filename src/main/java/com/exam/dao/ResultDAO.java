package com.exam.dao;

import com.exam.model.Result;
import com.exam.model.ResultAnswer;
import com.exam.util.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;

public class ResultDAO {

    public boolean existsByStudentId(int studentId) throws SQLException {
        String sql = "SELECT 1 FROM results WHERE student_id = ? LIMIT 1";
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, studentId);
            try (ResultSet resultSet = statement.executeQuery()) {
                return resultSet.next();
            }
        }
    }

    public Optional<Result> findByStudentId(int studentId) throws SQLException {
        String sql = "SELECT id, student_id, score, total, submitted_at FROM results WHERE student_id = ?";
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, studentId);
            try (ResultSet resultSet = statement.executeQuery()) {
                if (resultSet.next()) {
                    Result result = new Result();
                    result.setId(resultSet.getInt("id"));
                    result.setStudentId(resultSet.getInt("student_id"));
                    result.setScore(resultSet.getInt("score"));
                    result.setTotal(resultSet.getInt("total"));
                    result.setSubmittedAt(resultSet.getTimestamp("submitted_at"));
                    return Optional.of(result);
                }
            }
        }
        return Optional.empty();
    }

    public List<ResultAnswer> findAnswers(int resultId) throws SQLException {
        String sql = "SELECT id, result_id, question_no, question_text, option_a, option_b, option_c, "
                + "option_d, correct_option, selected_option FROM result_answers "
                + "WHERE result_id = ? ORDER BY question_no";
        List<ResultAnswer> answers = new ArrayList<>();
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, resultId);
            try (ResultSet resultSet = statement.executeQuery()) {
                while (resultSet.next()) {
                    answers.add(mapAnswer(resultSet));
                }
            }
        }
        return answers;
    }

    public int save(Result result, List<ResultAnswer> answers) throws SQLException {
        String resultSql = "INSERT INTO results (student_id, score, total) VALUES (?, ?, ?)";
        String answerSql = "INSERT INTO result_answers "
                + "(result_id, question_no, question_text, option_a, option_b, option_c, option_d, "
                + "correct_option, selected_option) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)";

        try (Connection connection = DBConnection.getConnection()) {
            try {
                connection.setAutoCommit(false);
                int resultId;
                try (PreparedStatement statement = connection.prepareStatement(resultSql, Statement.RETURN_GENERATED_KEYS)) {
                    statement.setInt(1, result.getStudentId());
                    statement.setInt(2, result.getScore());
                    statement.setInt(3, result.getTotal());
                    statement.executeUpdate();
                    try (ResultSet keys = statement.getGeneratedKeys()) {
                        if (!keys.next()) {
                            throw new SQLException("Result insert did not return an id");
                        }
                        resultId = keys.getInt(1);
                    }
                }

                try (PreparedStatement statement = connection.prepareStatement(answerSql)) {
                    for (ResultAnswer answer : answers) {
                        answer.setResultId(resultId);
                        statement.setInt(1, resultId);
                        statement.setInt(2, answer.getQuestionNo());
                        statement.setString(3, answer.getQuestionText());
                        statement.setString(4, answer.getOptionA());
                        statement.setString(5, answer.getOptionB());
                        statement.setString(6, answer.getOptionC());
                        statement.setString(7, answer.getOptionD());
                        statement.setString(8, answer.getCorrectOption());
                        statement.setString(9, answer.getSelectedOption());
                        statement.addBatch();
                    }
                    statement.executeBatch();
                }

                connection.commit();
                result.setId(resultId);
                return resultId;
            } catch (SQLException e) {
                try {
                    connection.rollback();
                } catch (SQLException rollbackFailure) {
                    e.addSuppressed(rollbackFailure);
                }
                throw e;
            }
        }
    }

    private ResultAnswer mapAnswer(ResultSet resultSet) throws SQLException {
        ResultAnswer answer = new ResultAnswer();
        answer.setId(resultSet.getInt("id"));
        answer.setResultId(resultSet.getInt("result_id"));
        answer.setQuestionNo(resultSet.getInt("question_no"));
        answer.setQuestionText(resultSet.getString("question_text"));
        answer.setOptionA(resultSet.getString("option_a"));
        answer.setOptionB(resultSet.getString("option_b"));
        answer.setOptionC(resultSet.getString("option_c"));
        answer.setOptionD(resultSet.getString("option_d"));
        answer.setCorrectOption(resultSet.getString("correct_option"));
        answer.setSelectedOption(resultSet.getString("selected_option"));
        return answer;
    }
}
