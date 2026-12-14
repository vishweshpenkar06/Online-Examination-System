package com.exam.dao;

import com.exam.model.Grade;
import com.exam.model.Subject;
import com.exam.model.Topic;
import com.exam.util.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;

public class TaxonomyDAO {

    public List<Grade> findGrades() throws SQLException {
        String sql = "SELECT id, class_no, label, stage, sort_order FROM grades ORDER BY sort_order, class_no";
        List<Grade> grades = new ArrayList<>();
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql);
             ResultSet resultSet = statement.executeQuery()) {
            while (resultSet.next()) {
                grades.add(mapGrade(resultSet));
            }
        }
        return grades;
    }

    public Optional<Grade> findGradeById(int id) throws SQLException {
        String sql = "SELECT id, class_no, label, stage, sort_order FROM grades WHERE id = ?";
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, id);
            try (ResultSet resultSet = statement.executeQuery()) {
                if (resultSet.next()) {
                    return Optional.of(mapGrade(resultSet));
                }
            }
        }
        return Optional.empty();
    }

    public List<Subject> findSubjects(boolean activeOnly) throws SQLException {
        String sql = "SELECT id, name, slug, accent_color, sort_order, active FROM subjects "
                + (activeOnly ? "WHERE active = 1 " : "")
                + "ORDER BY sort_order, name";
        List<Subject> subjects = new ArrayList<>();
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql);
             ResultSet resultSet = statement.executeQuery()) {
            while (resultSet.next()) {
                subjects.add(mapSubject(resultSet));
            }
        }
        return subjects;
    }

    public Optional<Subject> findSubjectById(int id) throws SQLException {
        String sql = "SELECT id, name, slug, accent_color, sort_order, active FROM subjects WHERE id = ?";
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, id);
            try (ResultSet resultSet = statement.executeQuery()) {
                if (resultSet.next()) {
                    return Optional.of(mapSubject(resultSet));
                }
            }
        }
        return Optional.empty();
    }

    public List<Subject> findSubjectsByGrade(int gradeId) throws SQLException {
        String sql = "SELECT s.id, s.name, s.slug, s.accent_color, s.sort_order, s.active "
                + "FROM subjects s JOIN grade_subjects gs ON gs.subject_id = s.id "
                + "WHERE gs.grade_id = ? AND s.active = 1 ORDER BY s.sort_order, s.name";
        List<Subject> subjects = new ArrayList<>();
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, gradeId);
            try (ResultSet resultSet = statement.executeQuery()) {
                while (resultSet.next()) {
                    subjects.add(mapSubject(resultSet));
                }
            }
        }
        return subjects;
    }

    public java.util.Map<Integer, List<Subject>> findSubjectsByGradeMap() throws SQLException {
        String sql = "SELECT gs.grade_id, s.id, s.name, s.slug, s.accent_color, s.sort_order, s.active "
                + "FROM grade_subjects gs JOIN subjects s ON s.id = gs.subject_id "
                + "WHERE s.active = 1 ORDER BY gs.grade_id, s.sort_order, s.name";
        java.util.Map<Integer, List<Subject>> map = new java.util.LinkedHashMap<>();
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql);
             ResultSet resultSet = statement.executeQuery()) {
            while (resultSet.next()) {
                int gradeId = resultSet.getInt("grade_id");
                map.computeIfAbsent(gradeId, ignored -> new ArrayList<>()).add(mapSubject(resultSet));
            }
        }
        return map;
    }

    public boolean gradeSubjectExists(int gradeId, int subjectId) throws SQLException {
        String sql = "SELECT 1 FROM grade_subjects WHERE grade_id = ? AND subject_id = ?";
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, gradeId);
            statement.setInt(2, subjectId);
            try (ResultSet resultSet = statement.executeQuery()) {
                return resultSet.next();
            }
        }
    }

    public List<Topic> findTopics(int gradeId, int subjectId) throws SQLException {
        String sql = "SELECT id, grade_id, subject_id, name FROM topics WHERE grade_id = ? AND subject_id = ? ORDER BY name";
        List<Topic> topics = new ArrayList<>();
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, gradeId);
            statement.setInt(2, subjectId);
            try (ResultSet resultSet = statement.executeQuery()) {
                while (resultSet.next()) {
                    Topic topic = new Topic();
                    topic.setId(resultSet.getInt("id"));
                    topic.setGradeId(resultSet.getInt("grade_id"));
                    topic.setSubjectId(resultSet.getInt("subject_id"));
                    topic.setName(resultSet.getString("name"));
                    topics.add(topic);
                }
            }
        }
        return topics;
    }

    public Optional<Topic> findTopicById(int id) throws SQLException {
        String sql = "SELECT id, grade_id, subject_id, name FROM topics WHERE id = ?";
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, id);
            try (ResultSet resultSet = statement.executeQuery()) {
                if (resultSet.next()) {
                    Topic topic = new Topic();
                    topic.setId(resultSet.getInt("id"));
                    topic.setGradeId(resultSet.getInt("grade_id"));
                    topic.setSubjectId(resultSet.getInt("subject_id"));
                    topic.setName(resultSet.getString("name"));
                    return Optional.of(topic);
                }
            }
        }
        return Optional.empty();
    }

    public int insertSubject(Subject subject) throws SQLException {
        String sql = "INSERT INTO subjects (name, slug, accent_color, sort_order, active) VALUES (?, ?, ?, ?, ?)";
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            statement.setString(1, subject.getName());
            statement.setString(2, subject.getSlug());
            statement.setString(3, subject.getAccentColor());
            statement.setInt(4, subject.getSortOrder());
            statement.setBoolean(5, subject.isActive());
            statement.executeUpdate();
            try (ResultSet keys = statement.getGeneratedKeys()) {
                if (keys.next()) {
                    int id = keys.getInt(1);
                    subject.setId(id);
                    return id;
                }
            }
        }
        throw new SQLException("Subject insert did not return an id");
    }

    public boolean updateSubject(Subject subject) throws SQLException {
        String sql = "UPDATE subjects SET name = ?, slug = ?, accent_color = ?, sort_order = ?, active = ? WHERE id = ?";
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setString(1, subject.getName());
            statement.setString(2, subject.getSlug());
            statement.setString(3, subject.getAccentColor());
            statement.setInt(4, subject.getSortOrder());
            statement.setBoolean(5, subject.isActive());
            statement.setInt(6, subject.getId());
            return statement.executeUpdate() == 1;
        }
    }

    public int insertTopic(Topic topic) throws SQLException {
        String sql = "INSERT INTO topics (grade_id, subject_id, name) VALUES (?, ?, ?)";
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            statement.setInt(1, topic.getGradeId());
            statement.setInt(2, topic.getSubjectId());
            statement.setString(3, topic.getName());
            statement.executeUpdate();
            try (ResultSet keys = statement.getGeneratedKeys()) {
                if (keys.next()) {
                    int id = keys.getInt(1);
                    topic.setId(id);
                    return id;
                }
            }
        }
        throw new SQLException("Topic insert did not return an id");
    }

    public boolean updateTopic(Topic topic) throws SQLException {
        String sql = "UPDATE topics SET name = ? WHERE id = ?";
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setString(1, topic.getName());
            statement.setInt(2, topic.getId());
            return statement.executeUpdate() == 1;
        }
    }

    public boolean deleteTopic(int id) throws SQLException {
        String sql = "DELETE FROM topics WHERE id = ?";
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, id);
            return statement.executeUpdate() == 1;
        }
    }

    public void assignSubjectToGrade(int gradeId, int subjectId) throws SQLException {
        String sql = "INSERT IGNORE INTO grade_subjects (grade_id, subject_id) VALUES (?, ?)";
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, gradeId);
            statement.setInt(2, subjectId);
            statement.executeUpdate();
        }
    }

    public void removeSubjectFromGrade(int gradeId, int subjectId) throws SQLException {
        String sql = "DELETE FROM grade_subjects WHERE grade_id = ? AND subject_id = ?";
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, gradeId);
            statement.setInt(2, subjectId);
            statement.executeUpdate();
        }
    }

    private Grade mapGrade(ResultSet resultSet) throws SQLException {
        Grade grade = new Grade();
        grade.setId(resultSet.getInt("id"));
        grade.setClassNo(resultSet.getInt("class_no"));
        grade.setLabel(resultSet.getString("label"));
        grade.setStage(resultSet.getString("stage"));
        grade.setSortOrder(resultSet.getInt("sort_order"));
        return grade;
    }

    private Subject mapSubject(ResultSet resultSet) throws SQLException {
        Subject subject = new Subject();
        subject.setId(resultSet.getInt("id"));
        subject.setName(resultSet.getString("name"));
        subject.setSlug(resultSet.getString("slug"));
        subject.setAccentColor(resultSet.getString("accent_color"));
        subject.setSortOrder(resultSet.getInt("sort_order"));
        subject.setActive(resultSet.getBoolean("active"));
        return subject;
    }
}
