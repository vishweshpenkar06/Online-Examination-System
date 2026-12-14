package com.exam.dao;

import com.exam.model.Question;
import com.exam.util.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;

public class QuestionDAO {

    public List<Question> findAll() throws SQLException {
        String sql = "SELECT id, question_text, option_a, option_b, option_c, option_d, correct_option "
                + "FROM questions ORDER BY id";
        List<Question> questions = new ArrayList<>();
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql);
             ResultSet resultSet = statement.executeQuery()) {
            while (resultSet.next()) {
                questions.add(map(resultSet));
            }
        }
        return questions;
    }

    public Optional<Question> findById(int id) throws SQLException {
        String sql = "SELECT id, question_text, option_a, option_b, option_c, option_d, correct_option "
                + "FROM questions WHERE id = ?";
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, id);
            try (ResultSet resultSet = statement.executeQuery()) {
                if (resultSet.next()) {
                    return Optional.of(map(resultSet));
                }
            }
        }
        return Optional.empty();
    }

    public int insert(Question question) throws SQLException {
        String sql = "INSERT INTO questions "
                + "(question_text, option_a, option_b, option_c, option_d, correct_option) VALUES (?, ?, ?, ?, ?, ?)";
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            bind(statement, question);
            statement.executeUpdate();
            try (ResultSet keys = statement.getGeneratedKeys()) {
                if (keys.next()) {
                    int id = keys.getInt(1);
                    question.setId(id);
                    return id;
                }
            }
        }
        throw new SQLException("Question insert did not return an id");
    }

    public boolean update(Question question) throws SQLException {
        String sql = "UPDATE questions SET question_text = ?, option_a = ?, option_b = ?, "
                + "option_c = ?, option_d = ?, correct_option = ? WHERE id = ?";
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            bind(statement, question);
            statement.setInt(7, question.getId());
            return statement.executeUpdate() == 1;
        }
    }

    public boolean delete(int id) throws SQLException {
        String sql = "DELETE FROM questions WHERE id = ?";
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, id);
            return statement.executeUpdate() == 1;
        }
    }

    public int count() throws SQLException {
        String sql = "SELECT COUNT(*) FROM questions";
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql);
             ResultSet resultSet = statement.executeQuery()) {
            resultSet.next();
            return resultSet.getInt(1);
        }
    }

    private void bind(PreparedStatement statement, Question question) throws SQLException {
        statement.setString(1, question.getQuestionText());
        statement.setString(2, question.getOptionA());
        statement.setString(3, question.getOptionB());
        statement.setString(4, question.getOptionC());
        statement.setString(5, question.getOptionD());
        statement.setString(6, question.getCorrectOption());
    }

    private Question map(ResultSet resultSet) throws SQLException {
        Question question = new Question();
        question.setId(resultSet.getInt("id"));
        question.setQuestionText(resultSet.getString("question_text"));
        question.setOptionA(resultSet.getString("option_a"));
        question.setOptionB(resultSet.getString("option_b"));
        question.setOptionC(resultSet.getString("option_c"));
        question.setOptionD(resultSet.getString("option_d"));
        question.setCorrectOption(resultSet.getString("correct_option"));
        return question;
    }
}
