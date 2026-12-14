package com.exam.service;

import com.exam.model.Result;
import com.exam.model.ResultAnswer;
import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

class ResultTest {

    @Test
    void calculatesPercentageAndHandlesZeroTotal() {
        Result result = new Result();
        result.setScore(5);
        result.setTotal(10);
        assertEquals(50, result.getPercentage());

        result.setTotal(0);
        assertEquals(0, result.getPercentage());
    }

    @Test
    void exposesAnswerTextAndCorrectness() {
        ResultAnswer answer = new ResultAnswer();
        answer.setOptionA("Alpha");
        answer.setOptionB("Beta");
        answer.setOptionC("Gamma");
        answer.setOptionD("Delta");
        answer.setCorrectOption("B");
        answer.setSelectedOption("B");

        assertTrue(answer.isCorrect());
        assertEquals("Beta", answer.getSelectedText());
        assertEquals("Beta", answer.getCorrectText());

        answer.setSelectedOption(null);
        assertFalse(answer.isCorrect());
        assertEquals("Not answered", answer.getSelectedText());
    }
}
