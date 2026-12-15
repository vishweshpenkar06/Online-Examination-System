package com.exam.service;

import com.exam.dao.ExamDAO;
import com.exam.dao.QuestionDAO;
import com.exam.dao.ResultDAO;
import com.exam.model.Exam;
import com.exam.model.Question;
import com.exam.model.Result;
import com.exam.model.ResultAnswer;
import com.exam.util.DataAccessException;

import java.sql.SQLException;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Optional;

public class ExamService {

    private final QuestionDAO questionDAO;
    private final ResultDAO resultDAO;
    private final ExamDAO examDAO;

    public ExamService() {
        this(new QuestionDAO(), new ResultDAO(), new ExamDAO());
    }

    public ExamService(QuestionDAO questionDAO, ResultDAO resultDAO) {
        this(questionDAO, resultDAO, new ExamDAO());
    }

    public ExamService(QuestionDAO questionDAO, ResultDAO resultDAO, ExamDAO examDAO) {
        this.questionDAO = questionDAO;
        this.resultDAO = resultDAO;
        this.examDAO = examDAO;
    }

    public List<Question> getQuestions() {
        try {
            return questionDAO.findAll();
        } catch (SQLException e) {
            throw new DataAccessException("Could not load exam questions", e);
        }
    }

    public int questionCount() {
        try {
            return questionDAO.count();
        } catch (SQLException e) {
            throw new DataAccessException("Could not count questions", e);
        }
    }

    public boolean hasAttempted(int studentId) {
        try {
            return resultDAO.existsByStudentId(studentId);
        } catch (SQLException e) {
            throw new DataAccessException("Could not check exam attempt", e);
        }
    }

    public Optional<Result> findResult(int studentId) {
        try {
            return resultDAO.findByStudentId(studentId);
        } catch (SQLException e) {
            throw new DataAccessException("Could not load result", e);
        }
    }

    public List<Exam> publishedExamsForGrade(int gradeId) {
        try {
            return examDAO.findPublishedByGrade(gradeId);
        } catch (SQLException e) {
            throw new DataAccessException("Could not load exams", e);
        }
    }

    public Optional<Exam> findExam(int examId) {
        try {
            return examDAO.findById(examId);
        } catch (SQLException e) {
            throw new DataAccessException("Could not load exam", e);
        }
    }

    public List<Question> questionsForExam(Exam exam) {
        try {
            List<Question> questions = new ArrayList<>(questionDAO.findForExam(exam.getId()));
            if (exam.isShuffleQuestions()) {
                Collections.shuffle(questions);
            }
            if (exam.isShuffleOptions()) {
                questions = shuffleOptions(questions);
            }
            return questions;
        } catch (SQLException e) {
            throw new DataAccessException("Could not load exam questions", e);
        }
    }

    public boolean isWithinWindow(Exam exam) {
        long now = System.currentTimeMillis();
        if (exam.getStartsAt() != null && exam.getStartsAt().getTime() > now) {
            return false;
        }
        return exam.getEndsAt() == null || exam.getEndsAt().getTime() >= now;
    }

    public boolean canStartExam(int studentGradeId, Exam exam, int attemptsUsed) {
        return exam != null
                && exam.isPublished()
                && studentGradeId > 0
                && exam.getGradeId() == studentGradeId
                && isWithinWindow(exam)
                && attemptsUsed < exam.getMaxAttempts();
    }

    public boolean isExpired(Exam exam, long startedAtMillis) {
        if (exam == null || exam.getDurationMinutes() == null || startedAtMillis <= 0) {
            return false;
        }
        long elapsedMillis = System.currentTimeMillis() - startedAtMillis;
        long allowedMillis = exam.getDurationMinutes() * 60_000L + 5_000L;
        return elapsedMillis > allowedMillis;
    }

    public boolean startedBeforeWindowEnd(Exam exam, long startedAtMillis) {
        return exam.getEndsAt() == null || startedAtMillis < exam.getEndsAt().getTime();
    }

    static List<Question> shuffleOptions(List<Question> questions) {
        List<Question> shuffled = new ArrayList<>();
        String[] keys = {"A", "B", "C", "D"};
        for (Question source : questions) {
            List<Integer> order = new ArrayList<>(List.of(0, 1, 2, 3));
            Collections.shuffle(order);
            List<String> sourceOptions = List.of(source.getOptionA(), source.getOptionB(), source.getOptionC(), source.getOptionD());
            List<String> options = order.stream().map(sourceOptions::get).toList();
            int correctIndex = switch (source.getCorrectOption()) {
                case "A" -> 0;
                case "B" -> 1;
                case "C" -> 2;
                default -> 3;
            };
            int shuffledCorrectPosition = order.indexOf(correctIndex);
            Question copy = new Question();
            copy.setId(source.getId());
            copy.setQuestionText(source.getQuestionText());
            copy.setOptionA(options.get(0));
            copy.setOptionB(options.get(1));
            copy.setOptionC(options.get(2));
            copy.setOptionD(options.get(3));
            copy.setCorrectOption(keys[shuffledCorrectPosition]);
            copy.setGradeId(source.getGradeId());
            copy.setSubjectId(source.getSubjectId());
            copy.setTopicId(source.getTopicId());
            copy.setDifficulty(source.getDifficulty());
            copy.setMarks(source.getMarks());
            copy.setExplanation(source.getExplanation());
            copy.setStatus(source.getStatus());
            copy.setGradeLabel(source.getGradeLabel());
            copy.setSubjectName(source.getSubjectName());
            copy.setTopicName(source.getTopicName());
            shuffled.add(copy);
        }
        return shuffled;
    }

    public int attemptsUsed(int studentId, int examId) {
        try {
            return resultDAO.countAttempts(studentId, examId);
        } catch (SQLException e) {
            throw new DataAccessException("Could not count attempts", e);
        }
    }

    public boolean hasAttempted(int studentId, int examId) {
        try {
            return resultDAO.existsByStudentAndExam(studentId, examId);
        } catch (SQLException e) {
            throw new DataAccessException("Could not check exam attempt", e);
        }
    }

    public Optional<Result> findLatestResult(int studentId, int examId) {
        try {
            return resultDAO.findLatestByStudentAndExam(studentId, examId);
        } catch (SQLException e) {
            throw new DataAccessException("Could not load result", e);
        }
    }

    public Optional<Result> findResultById(int resultId) {
        try {
            return resultDAO.findById(resultId);
        } catch (SQLException e) {
            throw new DataAccessException("Could not load result", e);
        }
    }

    public List<Result> findStudentResults(int studentId) {
        try {
            return resultDAO.findByStudentIdList(studentId);
        } catch (SQLException e) {
            throw new DataAccessException("Could not load student results", e);
        }
    }

    public List<Result> findAllResults(Integer gradeId, Integer subjectId, Integer examId) {
        try {
            return resultDAO.findAll(gradeId, subjectId, examId);
        } catch (SQLException e) {
            throw new DataAccessException("Could not load results", e);
        }
    }

    public List<Result> findRecentResults(int limit) {
        try {
            return resultDAO.findRecent(limit);
        } catch (SQLException e) {
            throw new DataAccessException("Could not load recent results", e);
        }
    }

    public List<Result> findGradeLeaderboard(int gradeId, int limit) {
        try {
            return resultDAO.findLeaderboardByGrade(gradeId, limit);
        } catch (SQLException e) {
            throw new DataAccessException("Could not load leaderboard", e);
        }
    }

    public List<Result> findResultsPaged(Integer gradeId, Integer subjectId, Integer examId, int page, int size) {
        try {
            return resultDAO.findAllPaged(gradeId, subjectId, examId, Math.max(0, (page - 1) * size), size);
        } catch (SQLException e) {
            throw new DataAccessException("Could not load results", e);
        }
    }

    public int countResults(Integer gradeId, Integer subjectId, Integer examId) {
        try {
            return resultDAO.countAll(gradeId, subjectId, examId);
        } catch (SQLException e) {
            throw new DataAccessException("Could not count results", e);
        }
    }

    public int averagePercent(Integer gradeId, Integer subjectId, Integer examId) {
        try {
            return (int) Math.round(resultDAO.averagePercent(gradeId, subjectId, examId));
        } catch (SQLException e) {
            throw new DataAccessException("Could not summarise results", e);
        }
    }

    public int countPassedResults(Integer gradeId, Integer subjectId, Integer examId) {
        try {
            return resultDAO.countPassed(gradeId, subjectId, examId);
        } catch (SQLException e) {
            throw new DataAccessException("Could not summarise results", e);
        }
    }

    public List<ResultAnswer> findAnswers(int resultId) {
        try {
            return resultDAO.findAnswers(resultId);
        } catch (SQLException e) {
            throw new DataAccessException("Could not load result answers", e);
        }
    }

    public int submit(int studentId, List<Question> questions, Map<Integer, String> selections) {
        Result result = new Result();
        result.setStudentId(studentId);
        result.setScore(score(questions, selections));
        result.setTotal(questions.size());

        try {
            return resultDAO.save(result, buildAnswers(questions, selections));
        } catch (SQLException e) {
            if (e.getErrorCode() == 1062 || "23000".equals(e.getSQLState())) {
                throw new AlreadyAttemptedException();
            }
            throw new DataAccessException("Could not save result", e);
        }
    }

    public int submitExam(int studentId, Exam exam, List<Question> questions,
                          Map<Integer, String> selections, Timestamp startedAt, int timeUsedSeconds) {
        int attemptsUsed = attemptsUsed(studentId, exam.getId());
        if (attemptsUsed >= exam.getMaxAttempts()) {
            throw new AlreadyAttemptedException();
        }

        List<ResultAnswer> answers = buildAnswers(questions, selections, exam.getNegativeMarking());
        double maxMarks = questions.stream().mapToDouble(q -> Math.max(1, q.getMarks())).sum();
        double rawScore = answers.stream().mapToDouble(ResultAnswer::getMarksAwarded).sum();
        double score = Math.max(0, rawScore);

        Result result = new Result();
        result.setStudentId(studentId);
        result.setExamId(exam.getId());
        result.setAttemptNo(attemptsUsed + 1);
        result.setScore(score);
        result.setTotal(questions.size());
        result.setMaxMarks(maxMarks);
        result.setStartedAt(startedAt);
        result.setTimeUsedSeconds(Math.max(0, timeUsedSeconds));
        double percentage = maxMarks == 0 ? 0 : score * 100d / maxMarks;
        result.setPassed(percentage >= exam.getPassPercent());

        try {
            return resultDAO.save(result, answers);
        } catch (SQLException e) {
            if (e.getErrorCode() == 1062 || "23000".equals(e.getSQLState())) {
                throw new AlreadyAttemptedException();
            }
            throw new DataAccessException("Could not save exam attempt", e);
        }
    }

    public static int score(List<Question> questions, Map<Integer, String> selections) {
        int score = 0;
        for (Question question : questions) {
            String selected = normalizeOption(selections == null ? null : selections.get(question.getId()));
            if (selected != null && selected.equals(question.getCorrectOption())) {
                score++;
            }
        }
        return score;
    }

    public static double scoreMarks(List<Question> questions, Map<Integer, String> selections, double negativeMarking) {
        return buildAnswers(questions, selections, negativeMarking).stream()
                .mapToDouble(ResultAnswer::getMarksAwarded)
                .sum();
    }

    static List<ResultAnswer> buildAnswers(List<Question> questions, Map<Integer, String> selections) {
        return buildAnswers(questions, selections, 0);
    }

    static List<ResultAnswer> buildAnswers(List<Question> questions, Map<Integer, String> selections, double negativeMarking) {
        List<ResultAnswer> answers = new ArrayList<>();
        for (int i = 0; i < questions.size(); i++) {
            Question question = questions.get(i);
            ResultAnswer answer = new ResultAnswer();
            answer.setQuestionNo(i + 1);
            answer.setQuestionId(question.getId());
            answer.setQuestionText(question.getQuestionText());
            answer.setOptionA(question.getOptionA());
            answer.setOptionB(question.getOptionB());
            answer.setOptionC(question.getOptionC());
            answer.setOptionD(question.getOptionD());
            answer.setCorrectOption(question.getCorrectOption());
            String selected = normalizeOption(selections == null ? null : selections.get(question.getId()));
            answer.setSelectedOption(selected);
            answer.setSubjectName(question.getSubjectName());
            answer.setTopicName(question.getTopicName());
            answer.setExplanation(question.getExplanation());
            double marks = Math.max(1, question.getMarks());
            answer.setQuestionMarks(marks);
            if (selected == null) {
                answer.setMarksAwarded(0);
            } else if (selected.equals(question.getCorrectOption())) {
                answer.setMarksAwarded(marks);
            } else {
                answer.setMarksAwarded(-Math.max(0, negativeMarking));
            }
            answers.add(answer);
        }
        return answers;
    }

    public static String normalizeOption(String value) {
        if (value == null) {
            return null;
        }
        String option = value.trim().toUpperCase(Locale.ROOT);
        return option.matches("[ABCD]") ? option : null;
    }
}
