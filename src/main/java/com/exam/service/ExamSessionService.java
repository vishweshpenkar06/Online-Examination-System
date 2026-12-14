package com.exam.service;

import com.exam.dao.ExamSessionDAO;
import com.exam.model.Exam;
import com.exam.model.ExamSession;
import com.exam.model.Question;
import com.exam.util.DataAccessException;

import java.nio.charset.StandardCharsets;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.Base64;
import java.util.LinkedHashMap;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.Set;

public class ExamSessionService {

    private final ExamSessionDAO sessionDAO;
    private final ExamService examService;

    public ExamSessionService() {
        this(new ExamSessionDAO(), new ExamService());
    }

    public ExamSessionService(ExamSessionDAO sessionDAO, ExamService examService) {
        this.sessionDAO = sessionDAO;
        this.examService = examService;
    }

    public record StartedExam(ExamSession session, List<Question> questions,
                              Map<Integer, String> selections, Set<Integer> flagged, int currentIndex) {
    }

    public Optional<StartedExam> findInProgress(int studentId, int examId) {
        try {
            return sessionDAO.findInProgress(studentId, examId)
                    .filter(session -> !session.isExpired())
                    .map(session -> new StartedExam(
                            session,
                            decodeSnapshot(session.getSnapshotText()),
                            decodeAnswers(session.getAnswersText()),
                            decodeFlagged(session.getFlaggedText()),
                            session.getCurrentIndex()));
        } catch (SQLException e) {
            throw new DataAccessException("Could not load exam attempt", e);
        }
    }

    public boolean hasInProgress(int studentId, int examId) {
        return findInProgress(studentId, examId).isPresent();
    }

    public StartedExam startOrResume(int studentId, int studentGradeId, Exam exam) {
        Optional<StartedExam> existing = findInProgress(studentId, exam.getId());
        if (existing.isPresent()) {
            return existing.get();
        }
        int used = examService.attemptsUsed(studentId, exam.getId());
        if (!examService.canStartExam(studentGradeId, exam, used)) {
            throw new IllegalStateException("Exam is not available");
        }
        List<Question> questions = examService.questionsForExam(exam);
        if (questions.isEmpty()) {
            throw new IllegalStateException("Exam has no questions");
        }
        Timestamp startedAt = new Timestamp(System.currentTimeMillis());
        ExamSession session = new ExamSession();
        session.setStudentId(studentId);
        session.setExamId(exam.getId());
        session.setStartedAt(startedAt);
        if (exam.getDurationMinutes() != null) {
            session.setDeadlineAt(new Timestamp(startedAt.getTime() + exam.getDurationMinutes() * 60_000L));
        }
        session.setSnapshotText(encodeSnapshot(questions));
        session.setAnswersText("");
        session.setFlaggedText("");
        try {
            sessionDAO.insert(session);
        } catch (SQLException e) {
            throw new DataAccessException("Could not start exam attempt", e);
        }
        return new StartedExam(session, questions, Map.of(), Set.of(), 0);
    }

    public void saveProgress(int sessionId, Map<Integer, String> selections, Set<Integer> flagged, int currentIndex) {
        try {
            ExamSession session = sessionDAO.findById(sessionId)
                    .orElseThrow(() -> new IllegalStateException("Exam attempt not found"));
            if (session.isExpired()) {
                throw new IllegalStateException("Exam attempt expired");
            }
            session.setAnswersText(encodeAnswers(selections));
            session.setFlaggedText(encodeFlagged(flagged));
            session.setCurrentIndex(Math.max(0, currentIndex));
            sessionDAO.updateProgress(session);
        } catch (SQLException e) {
            throw new DataAccessException("Could not save exam progress", e);
        }
    }

    public void delete(int sessionId) {
        try {
            sessionDAO.delete(sessionId);
        } catch (SQLException e) {
            throw new DataAccessException("Could not clear exam attempt", e);
        }
    }

    public Optional<ExamSession> findById(int sessionId) {
        try {
            return sessionDAO.findById(sessionId);
        } catch (SQLException e) {
            throw new DataAccessException("Could not load exam attempt", e);
        }
    }

    static String encodeSnapshot(List<Question> questions) {
        List<String> encodedQuestions = new ArrayList<>();
        for (Question q : questions) {
            List<String> fields = List.of(
                    String.valueOf(q.getId()),
                    b64(q.getQuestionText()), b64(q.getOptionA()), b64(q.getOptionB()),
                    b64(q.getOptionC()), b64(q.getOptionD()), q.getCorrectOption(),
                    b64(q.getSubjectName()), b64(q.getTopicName()), b64(q.getExplanation()),
                    String.valueOf(Math.max(1, q.getMarks())));
            encodedQuestions.add(String.join("|", fields));
        }
        return String.join("~", encodedQuestions);
    }

    static List<Question> decodeSnapshot(String snapshotText) {
        List<Question> questions = new ArrayList<>();
        if (snapshotText == null || snapshotText.isBlank()) {
            return questions;
        }
        for (String encoded : snapshotText.split("~")) {
            String[] fields = encoded.split("\\|", -1);
            if (fields.length < 11) {
                continue;
            }
            Question q = new Question();
            q.setId(Integer.parseInt(fields[0]));
            q.setQuestionText(unb64(fields[1]));
            q.setOptionA(unb64(fields[2]));
            q.setOptionB(unb64(fields[3]));
            q.setOptionC(unb64(fields[4]));
            q.setOptionD(unb64(fields[5]));
            q.setCorrectOption(fields[6]);
            q.setSubjectName(unb64(fields[7]));
            q.setTopicName(unb64(fields[8]));
            q.setExplanation(unb64(fields[9]));
            q.setMarks(Integer.parseInt(fields[10]));
            questions.add(q);
        }
        return questions;
    }

    static String encodeAnswers(Map<Integer, String> selections) {
        if (selections == null || selections.isEmpty()) {
            return "";
        }
        List<String> parts = new ArrayList<>();
        selections.entrySet().stream()
                .filter(entry -> entry.getValue() != null && !entry.getValue().isBlank())
                .sorted(Map.Entry.comparingByKey())
                .forEach(entry -> parts.add(entry.getKey() + "=" + entry.getValue()));
        return String.join(";", parts);
    }

    static Map<Integer, String> decodeAnswers(String answersText) {
        Map<Integer, String> selections = new LinkedHashMap<>();
        if (answersText == null || answersText.isBlank()) {
            return selections;
        }
        for (String part : answersText.split(";")) {
            String[] pair = part.split("=", 2);
            if (pair.length == 2) {
                try {
                    selections.put(Integer.parseInt(pair[0]), pair[1]);
                } catch (NumberFormatException ignored) {
                    // Skip malformed saved answer.
                }
            }
        }
        return selections;
    }

    static String encodeFlagged(Set<Integer> flagged) {
        if (flagged == null || flagged.isEmpty()) {
            return "";
        }
        List<String> parts = flagged.stream().sorted().map(String::valueOf).toList();
        return String.join(",", parts);
    }

    static Set<Integer> decodeFlagged(String flaggedText) {
        Set<Integer> flagged = new LinkedHashSet<>();
        if (flaggedText == null || flaggedText.isBlank()) {
            return flagged;
        }
        for (String part : flaggedText.split(",")) {
            try {
                flagged.add(Integer.parseInt(part.trim()));
            } catch (NumberFormatException ignored) {
                // Skip malformed flag.
            }
        }
        return flagged;
    }

    private static String b64(String value) {
        if (value == null) {
            return "-";
        }
        return Base64.getUrlEncoder().withoutPadding().encodeToString(value.getBytes(StandardCharsets.UTF_8));
    }

    private static String unb64(String value) {
        if (value == null || "-".equals(value)) {
            return null;
        }
        return new String(Base64.getUrlDecoder().decode(value), StandardCharsets.UTF_8);
    }
}
