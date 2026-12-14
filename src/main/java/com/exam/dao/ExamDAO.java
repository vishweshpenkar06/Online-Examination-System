package com.exam.dao;

import com.exam.model.Exam;
import com.exam.util.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;

public class ExamDAO {

    private static final String SELECT_COLUMNS =
            "SELECT e.id, e.title, e.instructions, e.grade_id, e.subject_id, e.duration_minutes, "
            + "e.max_attempts, e.pass_percent, e.negative_marking, e.shuffle_questions, e.shuffle_options, "
            + "e.result_mode, e.status, e.starts_at, e.ends_at, e.created_by, g.label AS grade_label, s.name AS subject_name, s.slug AS subject_slug, "
            + "COALESCE(eq.question_count, 0) AS question_count, COALESCE(eq.max_marks, 0) AS max_marks FROM exams e "
            + "JOIN grades g ON g.id = e.grade_id JOIN subjects s ON s.id = e.subject_id "
            + "LEFT JOIN (SELECT exam_id, COUNT(*) AS question_count, SUM(marks) AS max_marks FROM exam_questions GROUP BY exam_id) eq ON eq.exam_id = e.id ";

    public List<Exam> findAll() throws SQLException {
        return findAllPaged(0, Integer.MAX_VALUE);
    }

    public List<Exam> findAllPaged(int offset, int limit) throws SQLException {
        String sql = SELECT_COLUMNS + "ORDER BY e.id DESC LIMIT ? OFFSET ?";
        List<Exam> exams = new ArrayList<>();
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, limit);
            statement.setInt(2, offset);
            try (ResultSet resultSet = statement.executeQuery()) {
                while (resultSet.next()) {
                    exams.add(map(resultSet));
                }
            }
        }
        return exams;
    }

    public int countAll() throws SQLException {
        String sql = "SELECT COUNT(*) FROM exams";
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql);
             ResultSet resultSet = statement.executeQuery()) {
            resultSet.next();
            return resultSet.getInt(1);
        }
    }

    public List<Exam> findPublishedByGrade(int gradeId) throws SQLException {
        String sql = SELECT_COLUMNS
                + "WHERE e.status = 'PUBLISHED' AND e.grade_id = ? "
                + "AND (e.starts_at IS NULL OR e.starts_at <= NOW()) "
                + "AND (e.ends_at IS NULL OR e.ends_at >= NOW()) "
                + "ORDER BY s.sort_order, e.title";
        List<Exam> exams = new ArrayList<>();
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, gradeId);
            try (ResultSet resultSet = statement.executeQuery()) {
                while (resultSet.next()) {
                    exams.add(map(resultSet));
                }
            }
        }
        return exams;
    }

    public Optional<Exam> findById(int id) throws SQLException {
        String sql = SELECT_COLUMNS + "WHERE e.id = ?";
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

    public int insert(Exam exam) throws SQLException {
        String sql = "INSERT INTO exams (title, instructions, grade_id, subject_id, duration_minutes, max_attempts, "
                + "pass_percent, negative_marking, shuffle_questions, shuffle_options, result_mode, status, starts_at, ends_at, created_by) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            bind(statement, exam);
            statement.executeUpdate();
            try (ResultSet keys = statement.getGeneratedKeys()) {
                if (keys.next()) {
                    int id = keys.getInt(1);
                    exam.setId(id);
                    return id;
                }
            }
        }
        throw new SQLException("Exam insert did not return an id");
    }

    public boolean update(Exam exam) throws SQLException {
        String sql = "UPDATE exams SET title = ?, instructions = ?, grade_id = ?, subject_id = ?, duration_minutes = ?, "
                + "max_attempts = ?, pass_percent = ?, negative_marking = ?, shuffle_questions = ?, shuffle_options = ?, "
                + "result_mode = ?, status = ?, starts_at = ?, ends_at = ? WHERE id = ?";
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            bind(statement, exam);
            statement.setInt(15, exam.getId());
            return statement.executeUpdate() == 1;
        }
    }

    public boolean delete(int id) throws SQLException {
        String sql = "DELETE FROM exams WHERE id = ?";
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, id);
            return statement.executeUpdate() == 1;
        }
    }

    public boolean archive(int id) throws SQLException {
        String sql = "UPDATE exams SET status = 'ARCHIVED' WHERE id = ?";
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, id);
            return statement.executeUpdate() == 1;
        }
    }

    public int insertWithQuestions(Exam exam, List<Integer> questionIds) throws SQLException {
        try (Connection connection = DBConnection.getConnection()) {
            try {
                connection.setAutoCommit(false);
                int id;
                String sql = "INSERT INTO exams (title, instructions, grade_id, subject_id, duration_minutes, max_attempts, "
                        + "pass_percent, negative_marking, shuffle_questions, shuffle_options, result_mode, status, starts_at, ends_at, created_by) "
                        + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
                try (PreparedStatement statement = connection.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
                    bind(statement, exam);
                    statement.executeUpdate();
                    try (ResultSet keys = statement.getGeneratedKeys()) {
                        if (!keys.next()) {
                            throw new SQLException("Exam insert did not return an id");
                        }
                        id = keys.getInt(1);
                    }
                }
                exam.setId(id);
                replaceQuestions(connection, id, questionIds);
                connection.commit();
                return id;
            } catch (SQLException e) {
                rollback(connection, e);
                throw e;
            }
        }
    }

    public boolean updateWithQuestions(Exam exam, List<Integer> questionIds) throws SQLException {
        try (Connection connection = DBConnection.getConnection()) {
            try {
                connection.setAutoCommit(false);
                String sql = "UPDATE exams SET title = ?, instructions = ?, grade_id = ?, subject_id = ?, duration_minutes = ?, "
                        + "max_attempts = ?, pass_percent = ?, negative_marking = ?, shuffle_questions = ?, shuffle_options = ?, "
                        + "result_mode = ?, status = ?, starts_at = ?, ends_at = ? WHERE id = ?";
                boolean updated;
                try (PreparedStatement statement = connection.prepareStatement(sql)) {
                    bind(statement, exam);
                    statement.setInt(15, exam.getId());
                    updated = statement.executeUpdate() == 1;
                }
                if (updated) {
                    replaceQuestions(connection, exam.getId(), questionIds);
                }
                connection.commit();
                return updated;
            } catch (SQLException e) {
                rollback(connection, e);
                throw e;
            }
        }
    }

    private void rollback(Connection connection, SQLException failure) throws SQLException {
        try {
            connection.rollback();
        } catch (SQLException rollbackFailure) {
            failure.addSuppressed(rollbackFailure);
        }
    }

    public void replaceQuestions(int examId, List<Integer> questionIds) throws SQLException {
        try (Connection connection = DBConnection.getConnection()) {
            try {
                connection.setAutoCommit(false);
                replaceQuestions(connection, examId, questionIds);
                connection.commit();
            } catch (SQLException e) {
                rollback(connection, e);
                throw e;
            }
        }
    }

    private void replaceQuestions(Connection connection, int examId, List<Integer> questionIds) throws SQLException {
        try (PreparedStatement delete = connection.prepareStatement("DELETE FROM exam_questions WHERE exam_id = ?")) {
            delete.setInt(1, examId);
            delete.executeUpdate();
        }
        if (questionIds == null || questionIds.isEmpty()) {
            return;
        }
        int inserted = 0;
        try (PreparedStatement insert = connection.prepareStatement(
                "INSERT INTO exam_questions (exam_id, question_id, position_no, marks) "
                        + "SELECT ?, id, ?, marks FROM questions WHERE id = ?")) {
            for (int index = 0; index < questionIds.size(); index++) {
                insert.setInt(1, examId);
                insert.setInt(2, index + 1);
                insert.setInt(3, questionIds.get(index));
                insert.addBatch();
            }
            for (int count : insert.executeBatch()) {
                inserted += Math.max(0, count);
            }
        }
        if (inserted != questionIds.size()) {
            throw new SQLException("Some exam questions could not be added", "23000", 1452);
        }
    }

    public List<Integer> findQuestionIds(int examId) throws SQLException {
        String sql = "SELECT question_id FROM exam_questions WHERE exam_id = ? ORDER BY position_no";
        List<Integer> ids = new ArrayList<>();
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, examId);
            try (ResultSet resultSet = statement.executeQuery()) {
                while (resultSet.next()) {
                    ids.add(resultSet.getInt(1));
                }
            }
        }
        return ids;
    }

    public int countAttempts(int examId, int studentId) throws SQLException {
        String sql = "SELECT COUNT(*) FROM results WHERE exam_id = ? AND student_id = ?";
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, examId);
            statement.setInt(2, studentId);
            try (ResultSet resultSet = statement.executeQuery()) {
                resultSet.next();
                return resultSet.getInt(1);
            }
        }
    }

    private void bind(PreparedStatement statement, Exam exam) throws SQLException {
        statement.setString(1, exam.getTitle());
        statement.setString(2, exam.getInstructions());
        statement.setInt(3, exam.getGradeId());
        statement.setInt(4, exam.getSubjectId());
        if (exam.getDurationMinutes() == null) {
            statement.setObject(5, null);
        } else {
            statement.setInt(5, exam.getDurationMinutes());
        }
        statement.setInt(6, exam.getMaxAttempts());
        statement.setInt(7, exam.getPassPercent());
        statement.setDouble(8, exam.getNegativeMarking());
        statement.setBoolean(9, exam.isShuffleQuestions());
        statement.setBoolean(10, exam.isShuffleOptions());
        statement.setString(11, exam.getResultMode());
        statement.setString(12, exam.getStatus());
        setTimestamp(statement, 13, exam.getStartsAt());
        setTimestamp(statement, 14, exam.getEndsAt());
        if (exam.getId() == 0) {
            statement.setObject(15, exam.getCreatedBy());
        }
    }

    private void setTimestamp(PreparedStatement statement, int index, Timestamp value) throws SQLException {
        if (value == null) {
            statement.setObject(index, null);
        } else {
            statement.setTimestamp(index, value);
        }
    }

    private Exam map(ResultSet resultSet) throws SQLException {
        Exam exam = new Exam();
        exam.setId(resultSet.getInt("id"));
        exam.setTitle(resultSet.getString("title"));
        exam.setInstructions(resultSet.getString("instructions"));
        exam.setGradeId(resultSet.getInt("grade_id"));
        exam.setSubjectId(resultSet.getInt("subject_id"));
        int duration = resultSet.getInt("duration_minutes");
        exam.setDurationMinutes(resultSet.wasNull() ? null : duration);
        exam.setMaxAttempts(resultSet.getInt("max_attempts"));
        exam.setPassPercent(resultSet.getInt("pass_percent"));
        exam.setNegativeMarking(resultSet.getDouble("negative_marking"));
        exam.setShuffleQuestions(resultSet.getBoolean("shuffle_questions"));
        exam.setShuffleOptions(resultSet.getBoolean("shuffle_options"));
        exam.setResultMode(resultSet.getString("result_mode"));
        exam.setStatus(resultSet.getString("status"));
        exam.setStartsAt(resultSet.getTimestamp("starts_at"));
        exam.setEndsAt(resultSet.getTimestamp("ends_at"));
        int createdBy = resultSet.getInt("created_by");
        exam.setCreatedBy(resultSet.wasNull() ? null : createdBy);
        exam.setGradeLabel(resultSet.getString("grade_label"));
        exam.setSubjectName(resultSet.getString("subject_name"));
        exam.setSubjectSlug(resultSet.getString("subject_slug"));
        exam.setQuestionCount(resultSet.getInt("question_count"));
        exam.setMaxMarks(resultSet.getDouble("max_marks"));
        return exam;
    }
}
