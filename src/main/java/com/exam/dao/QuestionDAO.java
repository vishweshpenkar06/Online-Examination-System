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

    private static final String SELECT_COLUMNS =
            "SELECT q.id, q.question_text, q.option_a, q.option_b, q.option_c, q.option_d, q.correct_option, "
            + "q.grade_id, q.subject_id, q.topic_id, q.difficulty, q.marks, q.explanation, q.status, "
            + "g.label AS grade_label, s.name AS subject_name, t.name AS topic_name "
            + "FROM questions q "
            + "LEFT JOIN grades g ON g.id = q.grade_id "
            + "LEFT JOIN subjects s ON s.id = q.subject_id "
            + "LEFT JOIN topics t ON t.id = q.topic_id ";

    public List<Question> findAll() throws SQLException {
        String sql = SELECT_COLUMNS + "ORDER BY q.id";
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

    public List<Question> findPublished(Integer gradeId, Integer subjectId) throws SQLException {
        StringBuilder sql = new StringBuilder(SELECT_COLUMNS)
                .append("WHERE q.status = 'PUBLISHED' ");
        if (gradeId != null && gradeId > 0) {
            sql.append("AND q.grade_id = ? ");
        }
        if (subjectId != null && subjectId > 0) {
            sql.append("AND q.subject_id = ? ");
        }
        sql.append("ORDER BY q.id");
        List<Question> questions = new ArrayList<>();
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql.toString())) {
            int index = 1;
            if (gradeId != null && gradeId > 0) {
                statement.setInt(index++, gradeId);
            }
            if (subjectId != null && subjectId > 0) {
                statement.setInt(index, subjectId);
            }
            try (ResultSet resultSet = statement.executeQuery()) {
                while (resultSet.next()) {
                    questions.add(map(resultSet));
                }
            }
        }
        return questions;
    }

    public List<Question> findForExam(int examId) throws SQLException {
        String sql = SELECT_COLUMNS
                + "JOIN exam_questions eq ON eq.question_id = q.id "
                + "WHERE eq.exam_id = ? AND q.status = 'PUBLISHED' ORDER BY eq.position_no";
        List<Question> questions = new ArrayList<>();
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, examId);
            try (ResultSet resultSet = statement.executeQuery()) {
                while (resultSet.next()) {
                    questions.add(map(resultSet));
                }
            }
        }
        return questions;
    }

    public Optional<Question> findById(int id) throws SQLException {
        String sql = SELECT_COLUMNS + "WHERE q.id = ?";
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
                + "(question_text, option_a, option_b, option_c, option_d, correct_option, grade_id, subject_id, topic_id, difficulty, marks, explanation, status) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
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
                + "option_c = ?, option_d = ?, correct_option = ?, grade_id = ?, subject_id = ?, topic_id = ?, "
                + "difficulty = ?, marks = ?, explanation = ?, status = ? WHERE id = ?";
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            bind(statement, question);
            statement.setInt(14, question.getId());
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

    public boolean archive(int id) throws SQLException {
        String sql = "UPDATE questions SET status = 'ARCHIVED' WHERE id = ?";
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, id);
            return statement.executeUpdate() == 1;
        }
    }

    public List<Question> findFilteredPaged(Integer gradeId, Integer subjectId, String status, String query, int offset, int limit) throws SQLException {
        StringBuilder sql = new StringBuilder(SELECT_COLUMNS).append("WHERE 1 = 1 ");
        appendQuestionFilters(sql, gradeId, subjectId, status, query);
        sql.append("ORDER BY q.id DESC LIMIT ? OFFSET ?");
        List<Question> questions = new ArrayList<>();
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql.toString())) {
            int index = bindQuestionFilters(statement, gradeId, subjectId, status, query);
            statement.setInt(index++, limit);
            statement.setInt(index, offset);
            try (ResultSet resultSet = statement.executeQuery()) {
                while (resultSet.next()) {
                    questions.add(map(resultSet));
                }
            }
        }
        return questions;
    }

    public int countFiltered(Integer gradeId, Integer subjectId, String status, String query) throws SQLException {
        StringBuilder sql = new StringBuilder("SELECT COUNT(*) FROM questions q WHERE 1 = 1 ");
        appendQuestionFilters(sql, gradeId, subjectId, status, query);
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql.toString())) {
            bindQuestionFilters(statement, gradeId, subjectId, status, query);
            try (ResultSet resultSet = statement.executeQuery()) {
                resultSet.next();
                return resultSet.getInt(1);
            }
        }
    }

    private void appendQuestionFilters(StringBuilder sql, Integer gradeId, Integer subjectId, String status, String query) {
        if (gradeId != null && gradeId > 0) {
            sql.append("AND q.grade_id = ? ");
        }
        if (subjectId != null && subjectId > 0) {
            sql.append("AND q.subject_id = ? ");
        }
        if (status != null && !status.isBlank()) {
            sql.append("AND q.status = ? ");
        }
        if (query != null && !query.isBlank()) {
            sql.append("AND q.question_text LIKE ? ");
        }
    }

    private int bindQuestionFilters(PreparedStatement statement, Integer gradeId, Integer subjectId, String status, String query) throws SQLException {
        int index = 1;
        if (gradeId != null && gradeId > 0) {
            statement.setInt(index++, gradeId);
        }
        if (subjectId != null && subjectId > 0) {
            statement.setInt(index++, subjectId);
        }
        if (status != null && !status.isBlank()) {
            statement.setString(index++, status.trim().toUpperCase());
        }
        if (query != null && !query.isBlank()) {
            statement.setString(index++, "%" + query.trim() + "%");
        }
        return index;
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

    public int countPublished(Integer gradeId, Integer subjectId) throws SQLException {
        StringBuilder sql = new StringBuilder("SELECT COUNT(*) FROM questions WHERE status = 'PUBLISHED' ");
        if (gradeId != null && gradeId > 0) {
            sql.append("AND grade_id = ? ");
        }
        if (subjectId != null && subjectId > 0) {
            sql.append("AND subject_id = ? ");
        }
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql.toString())) {
            int index = 1;
            if (gradeId != null && gradeId > 0) {
                statement.setInt(index++, gradeId);
            }
            if (subjectId != null && subjectId > 0) {
                statement.setInt(index, subjectId);
            }
            try (ResultSet resultSet = statement.executeQuery()) {
                resultSet.next();
                return resultSet.getInt(1);
            }
        }
    }

    private void bind(PreparedStatement statement, Question question) throws SQLException {
        statement.setString(1, question.getQuestionText());
        statement.setString(2, question.getOptionA());
        statement.setString(3, question.getOptionB());
        statement.setString(4, question.getOptionC());
        statement.setString(5, question.getOptionD());
        statement.setString(6, question.getCorrectOption());
        setNullableInt(statement, 7, question.getGradeId());
        setNullableInt(statement, 8, question.getSubjectId());
        setNullableInt(statement, 9, question.getTopicId());
        statement.setString(10, question.getDifficulty() == null || question.getDifficulty().isBlank() ? "MEDIUM" : question.getDifficulty());
        statement.setInt(11, question.getMarks() <= 0 ? 1 : question.getMarks());
        statement.setString(12, question.getExplanation());
        statement.setString(13, question.getStatus() == null || question.getStatus().isBlank() ? "PUBLISHED" : question.getStatus());
    }

    private void setNullableInt(PreparedStatement statement, int index, Integer value) throws SQLException {
        if (value == null || value <= 0) {
            statement.setObject(index, null);
        } else {
            statement.setInt(index, value);
        }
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
        int gradeId = resultSet.getInt("grade_id");
        question.setGradeId(resultSet.wasNull() ? null : gradeId);
        int subjectId = resultSet.getInt("subject_id");
        question.setSubjectId(resultSet.wasNull() ? null : subjectId);
        int topicId = resultSet.getInt("topic_id");
        question.setTopicId(resultSet.wasNull() ? null : topicId);
        question.setDifficulty(resultSet.getString("difficulty"));
        question.setMarks(resultSet.getInt("marks"));
        question.setExplanation(resultSet.getString("explanation"));
        question.setStatus(resultSet.getString("status"));
        question.setGradeLabel(resultSet.getString("grade_label"));
        question.setSubjectName(resultSet.getString("subject_name"));
        question.setTopicName(resultSet.getString("topic_name"));
        return question;
    }
}
