package com.exam.service;

import com.exam.dao.ExamDAO;
import com.exam.dao.QuestionDAO;
import com.exam.dao.ResultDAO;
import com.exam.dao.TaxonomyDAO;
import com.exam.dao.UserDAO;
import com.exam.model.Exam;
import com.exam.model.Grade;
import com.exam.model.Question;
import com.exam.model.Result;
import com.exam.model.ResultAnswer;
import com.exam.model.User;
import com.exam.util.DBConnection;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.condition.EnabledIfEnvironmentVariable;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.SQLException;
import java.util.List;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;

@EnabledIfEnvironmentVariable(named = "DB_URL", matches = ".+")
class DaoIntegrationTest {

    private final UserDAO userDAO = new UserDAO();
    private final QuestionDAO questionDAO = new QuestionDAO();
    private final ResultDAO resultDAO = new ResultDAO();
    private final TaxonomyDAO taxonomyDAO = new TaxonomyDAO();
    private final ExamDAO examDAO = new ExamDAO();

    @Test
    void userDaoReadsAndWritesRows() throws Exception {
        String email = "dao-user-" + System.nanoTime() + "@example.com";
        User user = new User();
        user.setName("DAO Test");
        user.setEmail(email);
        user.setPasswordHash("hash");
        user.setRole("STUDENT");

        int id = userDAO.insert(user);
        try {
            assertTrue(id > 0);
            Optional<User> found = userDAO.findByEmail(email);
            assertTrue(found.isPresent());
            assertEquals("DAO Test", found.get().getName());
            assertTrue(userDAO.countStudents() >= 1);
        } finally {
            deleteUser(id);
        }
        assertFalse(userDAO.findByEmail(email).isPresent());
    }

    @Test
    void questionDaoReadsAndWritesRows() throws Exception {
        Question question = validQuestion("DAO question " + System.nanoTime());
        int id = questionDAO.insert(question);
        try {
            assertTrue(id > 0);
            Optional<Question> found = questionDAO.findById(id);
            assertTrue(found.isPresent());
            assertEquals(question.getQuestionText(), found.get().getQuestionText());

            found.get().setOptionA("Updated option");
            assertTrue(questionDAO.update(found.get()));
            assertEquals("Updated option", questionDAO.findById(id).orElseThrow().getOptionA());
            assertTrue(questionDAO.findAll().stream().anyMatch(q -> q.getId() == id));
        } finally {
            questionDAO.delete(id);
        }
        assertTrue(questionDAO.findById(id).isEmpty());
    }

    @Test
    void resultDaoSavesResultAndAnswersInOneTransaction() throws Exception {
        String email = "dao-result-" + System.nanoTime() + "@example.com";
        User user = new User();
        user.setName("Result Test");
        user.setEmail(email);
        user.setPasswordHash("hash");
        user.setRole("STUDENT");
        int studentId = userDAO.insert(user);

        Result result = new Result();
        result.setStudentId(studentId);
        result.setScore(1);
        result.setTotal(2);
        List<ResultAnswer> answers = List.of(
                answer(1, "A", "A"),
                answer(2, "B", null)
        );

        try {
            int resultId = resultDAO.save(result, answers);
            assertTrue(resultId > 0);
            assertTrue(resultDAO.existsByStudentId(studentId));
            Result saved = resultDAO.findByStudentId(studentId).orElseThrow();
            assertEquals(1, saved.getScore());
            assertEquals(50, saved.getPercentage());
            List<ResultAnswer> savedAnswers = resultDAO.findAnswers(resultId);
            assertEquals(2, savedAnswers.size());
            assertTrue(savedAnswers.get(0).isCorrect());
            assertFalse(savedAnswers.get(1).isCorrect());
            assertEquals(resultId, savedAnswers.get(0).getResultId());
            assertEquals(resultId, answers.get(0).getResultId());

            Result duplicate = new Result();
            duplicate.setStudentId(studentId);
            duplicate.setScore(2);
            duplicate.setTotal(2);
            assertThrows(SQLException.class, () -> resultDAO.save(duplicate, List.of()));
            assertEquals(1, resultDAO.findByStudentId(studentId).orElseThrow().getScore());
            assertEquals(2, resultDAO.findAnswers(resultId).size());
        } finally {
            deleteUser(studentId);
        }
    }

    @Test
    void taxonomyAndExamDaosReadSeedCatalogue() throws Exception {
        List<Grade> grades = taxonomyDAO.findGrades();
        assertEquals(12, grades.size());
        Grade class12 = grades.stream().filter(grade -> grade.getClassNo() == 12).findFirst().orElseThrow();
        assertFalse(taxonomyDAO.findSubjectsByGrade(class12.getId()).isEmpty());

        List<Exam> exams = examDAO.findPublishedByGrade(class12.getId());
        assertFalse(exams.isEmpty());
        Exam javaExam = exams.stream()
                .filter(exam -> "Java & OOP Fundamentals".equals(exam.getTitle()))
                .findFirst()
                .orElseThrow();
        assertFalse(questionDAO.findForExam(javaExam.getId()).isEmpty());
    }

    private Question validQuestion(String text) {
        Question question = new Question();
        question.setQuestionText(text);
        question.setOptionA("A");
        question.setOptionB("B");
        question.setOptionC("C");
        question.setOptionD("D");
        question.setCorrectOption("A");
        return question;
    }

    private ResultAnswer answer(int number, String correct, String selected) {
        ResultAnswer answer = new ResultAnswer();
        answer.setQuestionNo(number);
        answer.setQuestionText("Question " + number);
        answer.setOptionA("A");
        answer.setOptionB("B");
        answer.setOptionC("C");
        answer.setOptionD("D");
        answer.setCorrectOption(correct);
        answer.setSelectedOption(selected);
        return answer;
    }

    private void deleteUser(int id) throws SQLException {
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement("DELETE FROM users WHERE id = ?")) {
            statement.setInt(1, id);
            statement.executeUpdate();
        }
    }
}
