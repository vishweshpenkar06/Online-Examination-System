package com.exam.dao;

import com.exam.model.ExamSession;
import com.exam.util.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.Optional;

public class ExamSessionDAO {

    private static final String COLUMNS =
            "SELECT id, student_id, exam_id, status, started_at, deadline_at, current_index, snapshot_text, answers_text, flagged_text FROM exam_sessions ";

    public Optional<ExamSession> findInProgress(int studentId, int examId) throws SQLException {
        String sql = COLUMNS + "WHERE student_id = ? AND exam_id = ? AND status = 'IN_PROGRESS' ORDER BY id DESC LIMIT 1";
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, studentId);
            statement.setInt(2, examId);
            try (ResultSet resultSet = statement.executeQuery()) {
                if (resultSet.next()) {
                    return Optional.of(map(resultSet));
                }
            }
        }
        return Optional.empty();
    }

    public Optional<ExamSession> findById(int id) throws SQLException {
        String sql = COLUMNS + "WHERE id = ?";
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

    public int insert(ExamSession session) throws SQLException {
        String sql = "INSERT INTO exam_sessions (student_id, exam_id, status, started_at, deadline_at, current_index, snapshot_text, answers_text, flagged_text) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)";
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            bind(statement, session);
            statement.executeUpdate();
            try (ResultSet keys = statement.getGeneratedKeys()) {
                if (keys.next()) {
                    int id = keys.getInt(1);
                    session.setId(id);
                    return id;
                }
            }
        }
        throw new SQLException("Exam session insert did not return an id");
    }

    public boolean updateProgress(ExamSession session) throws SQLException {
        String sql = "UPDATE exam_sessions SET current_index = ?, answers_text = ?, flagged_text = ? WHERE id = ?";
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, session.getCurrentIndex());
            statement.setString(2, session.getAnswersText());
            statement.setString(3, session.getFlaggedText());
            statement.setInt(4, session.getId());
            return statement.executeUpdate() == 1;
        }
    }

    public boolean delete(int id) throws SQLException {
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement("DELETE FROM exam_sessions WHERE id = ?")) {
            statement.setInt(1, id);
            return statement.executeUpdate() == 1;
        }
    }

    private void bind(PreparedStatement statement, ExamSession session) throws SQLException {
        statement.setInt(1, session.getStudentId());
        statement.setInt(2, session.getExamId());
        statement.setString(3, session.getStatus());
        statement.setTimestamp(4, session.getStartedAt());
        if (session.getDeadlineAt() == null) {
            statement.setObject(5, null);
        } else {
            statement.setTimestamp(5, session.getDeadlineAt());
        }
        statement.setInt(6, session.getCurrentIndex());
        statement.setString(7, session.getSnapshotText());
        statement.setString(8, session.getAnswersText());
        statement.setString(9, session.getFlaggedText());
    }

    private ExamSession map(ResultSet resultSet) throws SQLException {
        ExamSession session = new ExamSession();
        session.setId(resultSet.getInt("id"));
        session.setStudentId(resultSet.getInt("student_id"));
        session.setExamId(resultSet.getInt("exam_id"));
        session.setStatus(resultSet.getString("status"));
        session.setStartedAt(resultSet.getTimestamp("started_at"));
        session.setDeadlineAt(resultSet.getTimestamp("deadline_at"));
        session.setCurrentIndex(resultSet.getInt("current_index"));
        session.setSnapshotText(resultSet.getString("snapshot_text"));
        session.setAnswersText(resultSet.getString("answers_text"));
        session.setFlaggedText(resultSet.getString("flagged_text"));
        return session;
    }
}
