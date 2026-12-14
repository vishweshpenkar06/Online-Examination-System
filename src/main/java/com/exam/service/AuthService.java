package com.exam.service;

import com.exam.dao.UserDAO;
import com.exam.model.User;
import com.exam.util.DataAccessException;
import com.exam.util.PasswordUtil;
import com.exam.util.ValidationUtil;

import java.sql.SQLException;
import java.sql.SQLIntegrityConstraintViolationException;
import java.util.LinkedHashMap;
import java.util.Map;
import java.util.Optional;
import java.util.logging.Logger;

public class AuthService {

    private static final Logger LOG = Logger.getLogger(AuthService.class.getName());
    private static final String DUMMY_HASH = PasswordUtil.hash("dummy-password-for-timing-equalization");
    private final UserDAO userDAO;

    public AuthService() {
        this(new UserDAO());
    }

    public AuthService(UserDAO userDAO) {
        this.userDAO = userDAO;
    }

    public Optional<User> login(String email, String password) {
        String cleanEmail = ValidationUtil.normalizeEmail(email);
        if (cleanEmail.isEmpty() || password == null || password.isEmpty()) {
            return Optional.empty();
        }
        try {
            Optional<User> user = userDAO.findByEmail(cleanEmail);
            if (user.isPresent() && PasswordUtil.verify(password, user.get().getPasswordHash())) {
                return user;
            }
            if (user.isEmpty()) {
                PasswordUtil.verify(password, DUMMY_HASH);
            }
            return Optional.empty();
        } catch (SQLException e) {
            throw new DataAccessException("Could not sign in", e);
        }
    }

    public int register(String name, String email, String password, String confirmPassword) {
        return register(name, email, password, confirmPassword, null);
    }

    public int register(String name, String email, String password, String confirmPassword, Integer gradeId) {
        Map<String, String> errors = ValidationUtil.validateRegistration(name, email, password, confirmPassword, gradeId);
        if (gradeId == null || gradeId <= 0) {
            errors.put("gradeId", "Choose your class.");
        } else if (new TaxonomyService().gradeById(gradeId).isEmpty()) {
            errors.put("gradeId", "Choose a valid class.");
        }
        if (!errors.isEmpty()) {
            throw new ValidationException(errors);
        }

        String cleanName = ValidationUtil.trim(name);
        String cleanEmail = ValidationUtil.normalizeEmail(email);
        try {
            if (userDAO.findByEmail(cleanEmail).isPresent()) {
                throw emailTaken();
            }
            User user = new User();
            user.setName(cleanName);
            user.setEmail(cleanEmail);
            user.setPasswordHash(PasswordUtil.hash(password));
            user.setRole("STUDENT");
            user.setGradeId(gradeId);
            return userDAO.insert(user);
        } catch (SQLIntegrityConstraintViolationException e) {
            throw emailTaken();
        } catch (SQLException e) {
            if ("23000".equals(e.getSQLState())) {
                throw emailTaken();
            }
            throw new DataAccessException("Could not register user", e);
        }
    }

    public void changePassword(int userId, String currentPassword, String newPassword, String confirmPassword) {
        Map<String, String> errors = new LinkedHashMap<>();
        if (currentPassword == null || currentPassword.isEmpty()) {
            errors.put("currentPassword", "Enter your current password.");
        }
        if (newPassword == null || newPassword.isEmpty()) {
            errors.put("newPassword", "Enter a new password.");
        } else if (newPassword.length() < 8) {
            errors.put("newPassword", "Password must be at least 8 characters.");
        } else if (newPassword.getBytes(java.nio.charset.StandardCharsets.UTF_8).length > 72) {
            errors.put("newPassword", "Password is too long.");
        }
        if (confirmPassword == null || !confirmPassword.equals(newPassword)) {
            errors.put("confirmPassword", "Passwords do not match.");
        }
        if (!errors.isEmpty()) {
            throw new ValidationException(errors);
        }
        try {
            Optional<User> user = userDAO.findById(userId);
            if (user.isEmpty() || !PasswordUtil.verify(currentPassword, user.get().getPasswordHash())) {
                errors.put("currentPassword", "Current password is incorrect.");
                throw new ValidationException(errors);
            }
            if (!userDAO.updatePassword(userId, PasswordUtil.hash(newPassword))) {
                throw new DataAccessException("Could not update password");
            }
        } catch (SQLException e) {
            throw new DataAccessException("Could not update password", e);
        }
    }

    public int countStudents() {
        try {
            return userDAO.countStudents();
        } catch (SQLException e) {
            throw new DataAccessException("Could not count students", e);
        }
    }

    public void ensureAdmin(String email, String password) {
        String cleanEmail = ValidationUtil.normalizeEmail(email);
        if (cleanEmail.isEmpty() || password == null || password.length() < 8) {
            throw new IllegalStateException("ADMIN_EMAIL and a password of at least 8 characters are required");
        }
        try {
            Optional<User> existing = userDAO.findByEmail(cleanEmail);
            if (existing.isPresent()) {
                if (!"ADMIN".equals(existing.get().getRole())) {
                    LOG.warning("Configured admin email belongs to a non-admin account");
                }
                return;
            }
            User admin = new User();
            admin.setName("Administrator");
            admin.setEmail(cleanEmail);
            admin.setPasswordHash(PasswordUtil.hash(password));
            admin.setRole("ADMIN");
            userDAO.insert(admin);
            LOG.info("Admin account created");
        } catch (SQLException e) {
            throw new DataAccessException("Could not create admin account", e);
        }
    }

    private ValidationException emailTaken() {
        Map<String, String> errors = new LinkedHashMap<>();
        errors.put("email", "That email is already registered.");
        return new ValidationException(errors);
    }
}
