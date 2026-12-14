package com.exam.service;

import com.exam.model.Question;
import com.exam.model.ResultAnswer;
import org.junit.jupiter.api.Test;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertNull;
import static org.junit.jupiter.api.Assertions.assertTrue;

class ExamServiceTest {

    @Test
    void scoresAllCorrectAnswers() {
        List<Question> questions = List.of(question(1, "A"), question(2, "B"), question(3, "C"));
        Map<Integer, String> selections = Map.of(1, "A", 2, "B", 3, "C");

        assertEquals(3, ExamService.score(questions, selections));
    }

    @Test
    void scoresAllWrongAnswersAsZero() {
        List<Question> questions = List.of(question(1, "A"), question(2, "B"));
        Map<Integer, String> selections = Map.of(1, "B", 2, "A");

        assertEquals(0, ExamService.score(questions, selections));
    }

    @Test
    void treatsMissingAndBlankAnswersAsUnanswered() {
        List<Question> questions = List.of(question(1, "A"), question(2, "B"), question(3, "C"));
        Map<Integer, String> selections = new HashMap<>();
        selections.put(1, "A");
        selections.put(2, " ");

        assertEquals(1, ExamService.score(questions, selections));
    }

    @Test
    void ignoresInvalidOptionValues() {
        List<Question> questions = List.of(question(1, "A"));
        Map<Integer, String> selections = Map.of(1, "E");

        assertEquals(0, ExamService.score(questions, selections));
    }

    @Test
    void acceptsLowercaseAndWhitespaceInSelections() {
        List<Question> questions = List.of(question(1, "A"));
        Map<Integer, String> selections = Map.of(1, " a ");

        assertEquals(1, ExamService.score(questions, selections));
    }

    @Test
    void buildsSnapshotAnswersWithNumberAndSelectedValues() {
        List<Question> questions = List.of(question(1, "A"), question(2, "B"));
        Map<Integer, String> selections = Map.of(2, "b");

        List<ResultAnswer> answers = ExamService.buildAnswers(questions, selections);

        assertEquals(2, answers.size());
        assertEquals(1, answers.get(0).getQuestionNo());
        assertFalse(answers.get(0).isCorrect());
        assertEquals("Not answered", answers.get(0).getSelectedText());
        assertEquals(2, answers.get(1).getQuestionNo());
        assertTrue(answers.get(1).isCorrect());
        assertEquals("Option B", answers.get(1).getSelectedText());
        assertEquals("Option B", answers.get(1).getCorrectText());
    }

    @Test
    void appliesMarksAndNegativeMarking() {
        Question first = question(1, "A");
        first.setMarks(2);
        first.setExplanation("Because A");
        first.setTopicName("Fractions");
        Question second = question(2, "B");
        second.setMarks(1);
        Map<Integer, String> selections = Map.of(1, "A", 2, "A");

        assertEquals(1.5, ExamService.scoreMarks(List.of(first, second), selections, 0.5));
        List<ResultAnswer> answers = ExamService.buildAnswers(List.of(first, second), selections, 0.5);
        assertEquals(2, answers.get(0).getMarksAwarded());
        assertEquals(-0.5, answers.get(1).getMarksAwarded());
        assertEquals("Because A", answers.get(0).getExplanation());
        assertEquals("Fractions", answers.get(0).getTopicName());
    }

    @Test
    void shuffleOptionsPreservesCorrectText() {
        Question question = question(7, "C");
        Question shuffled = ExamService.shuffleOptions(List.of(question)).get(0);

        assertEquals(correctText(question), correctText(shuffled));
        assertEquals(List.of(question.getOptionA(), question.getOptionB(), question.getOptionC(), question.getOptionD()).stream().sorted().toList(),
                List.of(shuffled.getOptionA(), shuffled.getOptionB(), shuffled.getOptionC(), shuffled.getOptionD()).stream().sorted().toList());
    }

    @Test
    void normalizesOptionValues() {
        assertEquals("A", ExamService.normalizeOption(" a "));
        assertNull(ExamService.normalizeOption("AB"));
        assertNull(ExamService.normalizeOption("1"));
        assertNull(ExamService.normalizeOption(null));
    }

    private String correctText(Question question) {
        return switch (question.getCorrectOption()) {
            case "A" -> question.getOptionA();
            case "B" -> question.getOptionB();
            case "C" -> question.getOptionC();
            default -> question.getOptionD();
        };
    }

    private Question question(int id, String correctOption) {
        Question question = new Question();
        question.setId(id);
        question.setQuestionText("Question " + id);
        question.setOptionA("Option A");
        question.setOptionB("Option B");
        question.setOptionC("Option C");
        question.setOptionD("Option D");
        question.setCorrectOption(correctOption);
        return question;
    }
}
