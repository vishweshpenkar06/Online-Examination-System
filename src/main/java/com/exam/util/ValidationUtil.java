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

        return errors;
    }

    public static Map<String, String> validateQuestion(String questionText, String optionA, String optionB,
                                                       String optionC, String optionD, String correctOption) {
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

        String correct = trim(correctOption).toUpperCase(Locale.ROOT);
        if (!correct.matches("[ABCD]")) {
            errors.put("correctOption", "Choose the correct option.");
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
