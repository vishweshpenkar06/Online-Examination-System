package com.exam.util;

import org.junit.jupiter.api.Test;

import java.util.Map;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

class ValidationUtilTest {

    @Test
    void acceptsValidRegistration() {
        Map<String, String> errors = ValidationUtil.validateRegistration(
                "Asha Rao", " Asha@Example.com ", "password123", "password123");

        assertTrue(errors.isEmpty());
        assertEquals("asha@example.com", ValidationUtil.normalizeEmail(" Asha@Example.com "));
    }

    @Test
    void rejectsInvalidRegistrationFields() {
        Map<String, String> errors = ValidationUtil.validateRegistration(
                " ", "not-an-email", "short", "different");

        assertTrue(errors.containsKey("name"));
        assertTrue(errors.containsKey("email"));
        assertTrue(errors.containsKey("password"));
        assertTrue(errors.containsKey("confirmPassword"));
    }

    @Test
    void rejectsOverlongNameAndEmail() {
        Map<String, String> errors = ValidationUtil.validateRegistration(
                "a".repeat(101), "a".repeat(151) + "@example.com", "password123", "password123");

        assertTrue(errors.containsKey("name"));
        assertTrue(errors.containsKey("email"));
    }

    @Test
    void rejectsPasswordBeyondBcryptLimit() {
        String password = "a".repeat(73);
        Map<String, String> errors = ValidationUtil.validateRegistration(
                "Asha", "asha@example.com", password, password);

        assertTrue(errors.containsKey("password"));
    }

    @Test
    void registrationGradeIsValidatedWhenSupplied() {
        assertTrue(ValidationUtil.validateRegistration(
                "Asha Rao", "asha@example.com", "password123", "password123", 3).isEmpty());
        assertTrue(ValidationUtil.validateRegistration(
                "Asha Rao", "asha@example.com", "password123", "password123", 0).containsKey("gradeId"));
    }

    @Test
    void acceptsValidQuestion() {
        Map<String, String> errors = ValidationUtil.validateQuestion(
                "What is Java?", "A language", "A coffee", "An island", "A tool", "A");

        assertTrue(errors.isEmpty());
    }

    @Test
    void rejectsInvalidQuestion() {
        Map<String, String> errors = ValidationUtil.validateQuestion(" ", "", "B", "", "D", "Z");

        assertTrue(errors.containsKey("questionText"));
        assertTrue(errors.containsKey("optionA"));
        assertTrue(errors.containsKey("optionC"));
        assertTrue(errors.containsKey("correctOption"));
        assertFalse(errors.containsKey("optionB"));
        assertFalse(errors.containsKey("optionD"));
    }
}
