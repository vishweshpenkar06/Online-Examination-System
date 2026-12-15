package com.exam.dao;

import com.exam.model.Result;
import com.exam.model.ResultAnswer;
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

public class ResultDAO {

    private static final String RESULT_COLUMNS =
            "SELECT r.id, r.student_id, r.exam_id, r.attempt_no, r.score, r.total, r.max_marks, "
            + "r.started_at, r.submitted_at, r.time_used_seconds, r.passed, e.title AS exam_title, "
            + "s.name AS subject_name, g.label AS grade_label, u.name AS student_name, u.email AS student_email "
            + "FROM results r "
            + "LEFT JOIN users u ON u.id = r.student_id "
            + "LEFT JOIN exams e ON e.id = r.exam_id "
            + "LEFT JOIN subjects s ON s.id = e.subject_id "
            + "LEFT JOIN grades g ON g.id = e.grade_id ";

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

    public boolean existsByStudentAndExam(int studentId, int examId) throws SQLException {
        String sql = "SELECT 1 FROM results WHERE student_id = ? AND exam_id = ? LIMIT 1";
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, studentId);
            statement.setInt(2, examId);
            try (ResultSet resultSet = statement.executeQuery()) {
                return resultSet.next();
            }
        }
    }

    public int countAttempts(int studentId, int examId) throws SQLException {
        String sql = "SELECT COUNT(*) FROM results WHERE student_id = ? AND exam_id = ?";
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, studentId);
            statement.setInt(2, examId);
            try (ResultSet resultSet = statement.executeQuery()) {
                resultSet.next();
                return resultSet.getInt(1);
            }
        }
    }

    public Optional<Result> findByStudentId(int studentId) throws SQLException {
        String sql = RESULT_COLUMNS + "WHERE r.student_id = ? ORDER BY r.submitted_at DESC, r.id DESC LIMIT 1";
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, studentId);
            try (ResultSet resultSet = statement.executeQuery()) {
                if (resultSet.next()) {
                    return Optional.of(mapResult(resultSet));
                }
            }
        }
        return Optional.empty();
    }

    public Optional<Result> findLatestByStudentAndExam(int studentId, int examId) throws SQLException {
        String sql = RESULT_COLUMNS + "WHERE r.student_id = ? AND r.exam_id = ? ORDER BY r.attempt_no DESC, r.id DESC LIMIT 1";
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, studentId);
            statement.setInt(2, examId);
            try (ResultSet resultSet = statement.executeQuery()) {
                if (resultSet.next()) {
                    return Optional.of(mapResult(resultSet));
                }
            }
        }
        return Optional.empty();
    }

    public Optional<Result> findById(int id) throws SQLException {
        String sql = RESULT_COLUMNS + "WHERE r.id = ?";
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, id);
            try (ResultSet resultSet = statement.executeQuery()) {
                if (resultSet.next()) {
                    return Optional.of(mapResult(resultSet));
                }
            }
        }
        return Optional.empty();
    }

    public List<Result> findByStudentIdList(int studentId) throws SQLException {
        String sql = RESULT_COLUMNS + "WHERE r.student_id = ? ORDER BY r.submitted_at DESC, r.id DESC";
        List<Result> results = new ArrayList<>();
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, studentId);
            try (ResultSet resultSet = statement.executeQuery()) {
                while (resultSet.next()) {
                    results.add(mapResult(resultSet));
                }
            }
        }
        return results;
    }

    public List<Result> findAll(Integer gradeId, Integer subjectId, Integer examId) throws SQLException {
        StringBuilder sql = new StringBuilder(RESULT_COLUMNS).append("WHERE 1 = 1 ");
        if (gradeId != null && gradeId > 0) {
            sql.append("AND e.grade_id = ? ");
        }
        if (subjectId != null && subjectId > 0) {
            sql.append("AND e.subject_id = ? ");
        }
        if (examId != null && examId > 0) {
            sql.append("AND r.exam_id = ? ");
        }
        sql.append("ORDER BY r.submitted_at DESC, r.id DESC");
        List<Result> results = new ArrayList<>();
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql.toString())) {
            int index = 1;
            if (gradeId != null && gradeId > 0) {
                statement.setInt(index++, gradeId);
            }
            if (subjectId != null && subjectId > 0) {
                statement.setInt(index++, subjectId);
            }
            if (examId != null && examId > 0) {
                statement.setInt(index, examId);
            }
            try (ResultSet resultSet = statement.executeQuery()) {
                while (resultSet.next()) {
                    results.add(mapResult(resultSet));
                }
            }
        }
        return results;
    }

    public List<Result> findRecent(int limit) throws SQLException {
        String sql = RESULT_COLUMNS + "ORDER BY r.submitted_at DESC, r.id DESC LIMIT ?";
        List<Result> results = new ArrayList<>();
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, limit);
            try (ResultSet resultSet = statement.executeQuery()) {
                while (resultSet.next()) {
                    results.add(mapResult(resultSet));
                }
            }
        }
        return results;
    }

    public List<Result> findLeaderboardByGrade(int gradeId, int limit) throws SQLException {
        String sql = RESULT_COLUMNS
                + "WHERE e.grade_id = ? AND r.max_marks > 0 "
                + "ORDER BY (r.score / r.max_marks) DESC, r.submitted_at DESC LIMIT ?";
        List<Result> results = new ArrayList<>();
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, gradeId);
            statement.setInt(2, limit);
            try (ResultSet resultSet = statement.executeQuery()) {
                while (resultSet.next()) {
                    results.add(mapResult(resultSet));
                }
            }
        }
        return results;
    }

    public List<ResultAnswer> findAnswers(int resultId) throws SQLException {
        String sql = "SELECT id, result_id, question_id, question_no, question_text, option_a, option_b, option_c, "
                + "option_d, correct_option, selected_option, subject_name, topic_name, explanation, question_marks, marks_awarded "
                + "FROM result_answers WHERE result_id = ? ORDER BY question_no";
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
        String resultSql = "INSERT INTO results (student_id, exam_id, attempt_no, score, total, max_marks, started_at, time_used_seconds, passed) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)";
        String answerSql = "INSERT INTO result_answers "
                + "(result_id, question_id, question_no, question_text, option_a, option_b, option_c, option_d, "
                + "correct_option, selected_option, subject_name, topic_name, explanation, question_marks, marks_awarded) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";

        try (Connection connection = DBConnection.getConnection()) {
            try {
                connection.setAutoCommit(false);
                if (result.getExamId() == null && existsByStudentId(connection, result.getStudentId())) {
                    throw new SQLException("Student already has a legacy result", "23000", 1062);
                }
                if (result.getExamId() != null) {
                    int attemptNo = allocateAttemptNo(connection, result);
                    result.setAttemptNo(attemptNo);
                }
                int resultId;
                try (PreparedStatement statement = connection.prepareStatement(resultSql, Statement.RETURN_GENERATED_KEYS)) {
                    statement.setInt(1, result.getStudentId());
                    if (result.getExamId() == null) {
                        statement.setObject(2, null);
                    } else {
                        statement.setInt(2, result.getExamId());
                    }
                    statement.setInt(3, result.getAttemptNo() <= 0 ? 1 : result.getAttemptNo());
                    statement.setDouble(4, result.getScore());
                    statement.setInt(5, result.getTotal());
                    statement.setDouble(6, result.getMaxMarks());
                    setTimestamp(statement, 7, result.getStartedAt());
                    statement.setInt(8, result.getTimeUsedSeconds());
                    if (result.getPassed() == null) {
                        statement.setObject(9, null);
                    } else {
                        statement.setBoolean(9, result.getPassed());
                    }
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
                        if (answer.getQuestionId() == null) {
                            statement.setObject(2, null);
                        } else {
                            statement.setInt(2, answer.getQuestionId());
                        }
                        statement.setInt(3, answer.getQuestionNo());
                        statement.setString(4, answer.getQuestionText());
                        statement.setString(5, answer.getOptionA());
                        statement.setString(6, answer.getOptionB());
                        statement.setString(7, answer.getOptionC());
                        statement.setString(8, answer.getOptionD());
                        statement.setString(9, answer.getCorrectOption());
                        statement.setString(10, answer.getSelectedOption());
                        statement.setString(11, answer.getSubjectName());
                        statement.setString(12, answer.getTopicName());
                        statement.setString(13, answer.getExplanation());
                        statement.setDouble(14, answer.getQuestionMarks());
                        statement.setDouble(15, answer.getMarksAwarded());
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

    private int allocateAttemptNo(Connection connection, Result result) throws SQLException {
        int maxAttempts;
        try (PreparedStatement statement = connection.prepareStatement(
                "SELECT max_attempts FROM exams WHERE id = ? FOR UPDATE")) {
            statement.setInt(1, result.getExamId());
            try (ResultSet resultSet = statement.executeQuery()) {
                if (!resultSet.next()) {
                    throw new SQLException("Exam not found", "23000", 1452);
                }
                maxAttempts = resultSet.getInt(1);
            }
        }
        int used;
        try (PreparedStatement statement = connection.prepareStatement(
                "SELECT COUNT(*) FROM results WHERE exam_id = ? AND student_id = ?")) {
            statement.setInt(1, result.getExamId());
            statement.setInt(2, result.getStudentId());
            try (ResultSet resultSet = statement.executeQuery()) {
                resultSet.next();
                used = resultSet.getInt(1);
            }
        }
        if (used >= maxAttempts) {
            throw new SQLException("Student has used all attempts for this exam", "23000", 1062);
        }
        return used + 1;
    }

    public List<Result> findAllPaged(Integer gradeId, Integer subjectId, Integer examId, int offset, int limit) throws SQLException {
        StringBuilder sql = new StringBuilder(RESULT_COLUMNS).append("WHERE 1 = 1 ");
        appendResultFilters(sql, gradeId, subjectId, examId);
        sql.append("ORDER BY r.submitted_at DESC, r.id DESC LIMIT ? OFFSET ?");
        List<Result> results = new ArrayList<>();
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql.toString())) {
            int index = bindResultFilters(statement, gradeId, subjectId, examId);
            statement.setInt(index++, limit);
            statement.setInt(index, offset);
            try (ResultSet resultSet = statement.executeQuery()) {
                while (resultSet.next()) {
                    results.add(mapResult(resultSet));
                }
            }
        }
        return results;
    }

    public int countAll(Integer gradeId, Integer subjectId, Integer examId) throws SQLException {
        StringBuilder sql = new StringBuilder(
                "SELECT COUNT(*) FROM results r LEFT JOIN exams e ON e.id = r.exam_id WHERE 1 = 1 ");
        appendResultFilters(sql, gradeId, subjectId, examId);
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql.toString())) {
            bindResultFilters(statement, gradeId, subjectId, examId);
            try (ResultSet resultSet = statement.executeQuery()) {
                resultSet.next();
                return resultSet.getInt(1);
            }
        }
    }

    public double averagePercent(Integer gradeId, Integer subjectId, Integer examId) throws SQLException {
        StringBuilder sql = new StringBuilder(
                "SELECT AVG(CASE WHEN r.max_marks > 0 THEN r.score * 100 / r.max_marks WHEN r.total > 0 THEN r.score * 100 / r.total ELSE 0 END) "
                        + "FROM results r LEFT JOIN exams e ON e.id = r.exam_id WHERE 1 = 1 ");
        appendResultFilters(sql, gradeId, subjectId, examId);
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql.toString())) {
            bindResultFilters(statement, gradeId, subjectId, examId);
            try (ResultSet resultSet = statement.executeQuery()) {
                if (!resultSet.next()) {
                    return 0;
                }
                double value = resultSet.getDouble(1);
                return resultSet.wasNull() ? 0 : value;
            }
        }
    }

    public int countPassed(Integer gradeId, Integer subjectId, Integer examId) throws SQLException {
        StringBuilder sql = new StringBuilder(
                "SELECT COUNT(*) FROM results r LEFT JOIN exams e ON e.id = r.exam_id WHERE r.passed = 1 ");
        appendResultFilters(sql, gradeId, subjectId, examId);
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql.toString())) {
            bindResultFilters(statement, gradeId, subjectId, examId);
            try (ResultSet resultSet = statement.executeQuery()) {
                resultSet.next();
                return resultSet.getInt(1);
            }
        }
    }

    private void appendResultFilters(StringBuilder sql, Integer gradeId, Integer subjectId, Integer examId) {
        if (gradeId != null && gradeId > 0) {
            sql.append("AND e.grade_id = ? ");
        }
        if (subjectId != null && subjectId > 0) {
            sql.append("AND e.subject_id = ? ");
        }
        if (examId != null && examId > 0) {
            sql.append("AND r.exam_id = ? ");
        }
    }

    private int bindResultFilters(PreparedStatement statement, Integer gradeId, Integer subjectId, Integer examId) throws SQLException {
        int index = 1;
        if (gradeId != null && gradeId > 0) {
            statement.setInt(index++, gradeId);
        }
        if (subjectId != null && subjectId > 0) {
            statement.setInt(index++, subjectId);
        }
        if (examId != null && examId > 0) {
            statement.setInt(index++, examId);
        }
        return index;
    }

    private boolean existsByStudentId(Connection connection, int studentId) throws SQLException {
        String sql = "SELECT 1 FROM results WHERE student_id = ? LIMIT 1";
        try (PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, studentId);
            try (ResultSet resultSet = statement.executeQuery()) {
                return resultSet.next();
            }
        }
    }

    private void setTimestamp(PreparedStatement statement, int index, Timestamp value) throws SQLException {
        if (value == null) {
            statement.setObject(index, null);
        } else {
            statement.setTimestamp(index, value);
        }
    }

    private Result mapResult(ResultSet resultSet) throws SQLException {
        Result result = new Result();
        result.setId(resultSet.getInt("id"));
        result.setStudentId(resultSet.getInt("student_id"));
        int examId = resultSet.getInt("exam_id");
        result.setExamId(resultSet.wasNull() ? null : examId);
        result.setAttemptNo(resultSet.getInt("attempt_no"));
        result.setScore(resultSet.getDouble("score"));
        result.setTotal(resultSet.getInt("total"));
        result.setMaxMarks(resultSet.getDouble("max_marks"));
        result.setStartedAt(resultSet.getTimestamp("started_at"));
        result.setSubmittedAt(resultSet.getTimestamp("submitted_at"));
        result.setTimeUsedSeconds(resultSet.getInt("time_used_seconds"));
        boolean passed = resultSet.getBoolean("passed");
        result.setPassed(resultSet.wasNull() ? null : passed);
        result.setExamTitle(resultSet.getString("exam_title"));
        result.setSubjectName(resultSet.getString("subject_name"));
        result.setGradeLabel(resultSet.getString("grade_label"));
        result.setStudentName(resultSet.getString("student_name"));
        result.setStudentEmail(resultSet.getString("student_email"));
        return result;
    }

    private ResultAnswer mapAnswer(ResultSet resultSet) throws SQLException {
        ResultAnswer answer = new ResultAnswer();
        answer.setId(resultSet.getInt("id"));
        answer.setResultId(resultSet.getInt("result_id"));
        int questionId = resultSet.getInt("question_id");
        answer.setQuestionId(resultSet.wasNull() ? null : questionId);
        answer.setQuestionNo(resultSet.getInt("question_no"));
        answer.setQuestionText(resultSet.getString("question_text"));
        answer.setOptionA(resultSet.getString("option_a"));
        answer.setOptionB(resultSet.getString("option_b"));
        answer.setOptionC(resultSet.getString("option_c"));
        answer.setOptionD(resultSet.getString("option_d"));
        answer.setCorrectOption(resultSet.getString("correct_option"));
        answer.setSelectedOption(resultSet.getString("selected_option"));
        answer.setSubjectName(resultSet.getString("subject_name"));
        answer.setTopicName(resultSet.getString("topic_name"));
        answer.setExplanation(resultSet.getString("explanation"));
        answer.setQuestionMarks(resultSet.getDouble("question_marks"));
        answer.setMarksAwarded(resultSet.getDouble("marks_awarded"));
        return answer;
    }
}
