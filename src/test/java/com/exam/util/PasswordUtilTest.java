package com.exam.util;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertNotEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;

class PasswordUtilTest {

    @Test
    void hashesAndVerifiesPassword() {
        String hash = PasswordUtil.hash("password123");

        assertNotEquals("password123", hash);
        assertTrue(hash.startsWith("$2a$12$"));
        assertTrue(PasswordUtil.verify("password123", hash));
        assertFalse(PasswordUtil.verify("wrong-password", hash));
    }

    @Test
    void rejectsMissingOrMalformedHashes() {
        assertFalse(PasswordUtil.verify("password123", null));
        assertFalse(PasswordUtil.verify("password123", ""));
        assertFalse(PasswordUtil.verify("password123", "not-a-hash"));
    }
}
