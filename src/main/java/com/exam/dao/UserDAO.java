package com.exam.dao;

import com.exam.model.User;
import com.exam.util.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.Optional;

public class UserDAO {

    public Optional<User> findByEmail(String email) throws SQLException {
        String sql = "SELECT u.id, u.name, u.email, u.password_hash, u.role, u.grade_id, g.label AS grade_label "
                + "FROM users u LEFT JOIN grades g ON g.id = u.grade_id WHERE u.email = ?";
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setString(1, email);
            try (ResultSet resultSet = statement.executeQuery()) {
                if (resultSet.next()) {
                    return Optional.of(map(resultSet));
                }
            }
        }
        return Optional.empty();
    }

    public Optional<User> findById(int id) throws SQLException {
        String sql = "SELECT u.id, u.name, u.email, u.password_hash, u.role, u.grade_id, g.label AS grade_label "
                + "FROM users u LEFT JOIN grades g ON g.id = u.grade_id WHERE u.id = ?";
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

    public int insert(User user) throws SQLException {
        String sql = "INSERT INTO users (name, email, password_hash, role, grade_id) VALUES (?, ?, ?, ?, ?)";
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            statement.setString(1, user.getName());
            statement.setString(2, user.getEmail());
            statement.setString(3, user.getPasswordHash());
            statement.setString(4, user.getRole());
            if (user.getGradeId() == null) {
                statement.setObject(5, null);
            } else {
                statement.setInt(5, user.getGradeId());
            }
            statement.executeUpdate();
            try (ResultSet keys = statement.getGeneratedKeys()) {
                if (keys.next()) {
                    int id = keys.getInt(1);
                    user.setId(id);
                    return id;
                }
            }
        }
        throw new SQLException("User insert did not return an id");
    }

    public java.util.List<User> findAll() throws SQLException {
        String sql = "SELECT u.id, u.name, u.email, u.password_hash, u.role, u.grade_id, g.label AS grade_label "
                + "FROM users u LEFT JOIN grades g ON g.id = u.grade_id ORDER BY u.role, u.name";
        java.util.List<User> users = new java.util.ArrayList<>();
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql);
             ResultSet resultSet = statement.executeQuery()) {
            while (resultSet.next()) {
                users.add(map(resultSet));
            }
        }
        return users;
    }

    public boolean updatePassword(int userId, String passwordHash) throws SQLException {
        String sql = "UPDATE users SET password_hash = ? WHERE id = ?";
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setString(1, passwordHash);
            statement.setInt(2, userId);
            return statement.executeUpdate() == 1;
        }
    }

    public boolean updateGrade(int userId, Integer gradeId) throws SQLException {
        String sql = "UPDATE users SET grade_id = ? WHERE id = ?";
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            if (gradeId == null) {
                statement.setObject(1, null);
            } else {
                statement.setInt(1, gradeId);
            }
            statement.setInt(2, userId);
            return statement.executeUpdate() == 1;
        }
    }

    public int countStudents() throws SQLException {
        String sql = "SELECT COUNT(*) FROM users WHERE role = 'STUDENT'";
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql);
             ResultSet resultSet = statement.executeQuery()) {
            resultSet.next();
            return resultSet.getInt(1);
        }
    }

    private User map(ResultSet resultSet) throws SQLException {
        User user = new User();
        user.setId(resultSet.getInt("id"));
        user.setName(resultSet.getString("name"));
        user.setEmail(resultSet.getString("email"));
        user.setPasswordHash(resultSet.getString("password_hash"));
        user.setRole(resultSet.getString("role"));
        int gradeId = resultSet.getInt("grade_id");
        user.setGradeId(resultSet.wasNull() ? null : gradeId);
        user.setGradeLabel(resultSet.getString("grade_label"));
        return user;
    }
}
