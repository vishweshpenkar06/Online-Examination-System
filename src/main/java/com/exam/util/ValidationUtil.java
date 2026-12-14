package com.exam.util;

import java.nio.charset.StandardCharsets;
import java.util.LinkedHashMap;
import java.util.Locale;
import java.util.Map;
import java.util.regex.Pattern;

public final class ValidationUtil {

    private static final Pattern EMAIL_PATTERN = Pattern.compile("^[^\\s@]+@[^\\s@]+\\.[^\\s@]+$");
    private static final int BCRYPT_MAX_BYTES = 72;

    private ValidationUtil() {
    }

    public static String trim(String value) {
        return value == null ? "" : value.trim();
    }

    public static String normalizeEmail(String email) {
        return trim(email).toLowerCase(Locale.ROOT);
    }

    public static Map<String, String> validateRegistration(String name, String email, String password, String confirmPassword) {
        return validateRegistration(name, email, password, confirmPassword, null);
    }

    public static Map<String, String> validateRegistration(String name, String email, String password, String confirmPassword, Integer gradeId) {
        Map<String, String> errors = new LinkedHashMap<>();
        String cleanName = trim(name);
        String cleanEmail = normalizeEmail(email);

        if (cleanName.isEmpty()) {
            errors.put("name", "Enter your full name.");
        } else if (cleanName.length() > 100) {
            errors.put("name", "Name must be 100 characters or fewer.");
        }

        if (cleanEmail.isEmpty()) {
            errors.put("email", "Enter your email address.");
        } else if (cleanEmail.length() > 150 || !EMAIL_PATTERN.matcher(cleanEmail).matches()) {
            errors.put("email", "Enter a valid email address.");
        }

        if (password == null || password.isEmpty()) {
            errors.put("password", "Enter a password.");
        } else if (password.length() < 8) {
            errors.put("password", "Password must be at least 8 characters.");
        } else if (password.getBytes(StandardCharsets.UTF_8).length > BCRYPT_MAX_BYTES) {
            errors.put("password", "Password is too long.");
        }

        if (confirmPassword == null || confirmPassword.isEmpty()) {
            errors.put("confirmPassword", "Confirm your password.");
        } else if (password != null && !password.equals(confirmPassword)) {
            errors.put("confirmPassword", "Passwords do not match.");
        }

        if (gradeId != null && gradeId <= 0) {
            errors.put("gradeId", "Choose your class.");
        }

        return errors;
    }

    public static Map<String, String> validateQuestion(String questionText, String optionA, String optionB,
                                                       String optionC, String optionD, String correctOption) {
        return validateQuestion(questionText, optionA, optionB, optionC, optionD, correctOption,
                null, null, null, "MEDIUM", 1, null, "PUBLISHED");
    }

    public static Map<String, String> validateQuestion(String questionText, String optionA, String optionB,
                                                       String optionC, String optionD, String correctOption,
                                                       Integer gradeId, Integer subjectId, Integer topicId,
                                                       String difficulty, int marks, String explanation, String status) {
        Map<String, String> errors = new LinkedHashMap<>();
        String text = trim(questionText);

        if (text.isEmpty()) {
            errors.put("questionText", "Enter the question.");
        } else if (text.length() > 1000) {
            errors.put("questionText", "Question must be 1000 characters or fewer.");
        }

        checkOption(errors, "optionA", "Option A", optionA);
        checkOption(errors, "optionB", "Option B", optionB);
        checkOption(errors, "optionC", "Option C", optionC);
        checkOption(errors, "optionD", "Option D", optionD);
        java.util.Set<String> seenOptions = new java.util.HashSet<>();
        for (String option : new String[] {optionA, optionB, optionC, optionD}) {
            String cleanOption = trim(option).toLowerCase(java.util.Locale.ROOT);
            if (!cleanOption.isEmpty() && !seenOptions.add(cleanOption)) {
                errors.put("options", "Options must be different from one another.");
                break;
            }
        }

        String correct = trim(correctOption).toUpperCase(Locale.ROOT);
        if (!correct.matches("[ABCD]")) {
            errors.put("correctOption", "Choose the correct option.");
        }

        if (gradeId != null && gradeId <= 0) {
            errors.put("gradeId", "Choose a valid grade.");
        }
        if (subjectId != null && subjectId <= 0) {
            errors.put("subjectId", "Choose a valid subject.");
        }
        if (topicId != null && topicId <= 0) {
            errors.put("topicId", "Choose a valid topic.");
        }
        String cleanDifficulty = trim(difficulty).toUpperCase(Locale.ROOT);
        if (!cleanDifficulty.isEmpty() && !cleanDifficulty.matches("EASY|MEDIUM|HARD")) {
            errors.put("difficulty", "Choose a valid difficulty.");
        }
        if (marks <= 0 || marks > 100) {
            errors.put("marks", "Marks must be between 1 and 100.");
        }
        if (explanation != null && explanation.length() > 5000) {
            errors.put("explanation", "Explanation must be 5000 characters or fewer.");
        }
        String cleanStatus = trim(status).toUpperCase(Locale.ROOT);
        if (!cleanStatus.isEmpty() && !cleanStatus.matches("DRAFT|PUBLISHED|ARCHIVED")) {
            errors.put("status", "Choose a valid status.");
        }

        return errors;
    }

    private static void checkOption(Map<String, String> errors, String field, String label, String value) {
        String cleanValue = trim(value);
        if (cleanValue.isEmpty()) {
            errors.put(field, label + " is required.");
        } else if (cleanValue.length() > 255) {
            errors.put(field, label + " must be 255 characters or fewer.");
        }
    }
}
