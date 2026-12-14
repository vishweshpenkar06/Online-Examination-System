-- One-time migration from the single-paper schema to grade/subject exams.
-- Run once against an existing online_exam database:
--   mysql -uroot -p online_exam < db/migrate-grade-subject-exams.sql

USE online_exam;

CREATE TABLE IF NOT EXISTS grades (
  id INT AUTO_INCREMENT PRIMARY KEY,
  class_no INT NOT NULL UNIQUE,
  label VARCHAR(30) NOT NULL UNIQUE,
  stage VARCHAR(40) NOT NULL,
  sort_order INT NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS subjects (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(80) NOT NULL UNIQUE,
  slug VARCHAR(80) NOT NULL UNIQUE,
  accent_color VARCHAR(20) NULL,
  sort_order INT NOT NULL DEFAULT 0,
  active TINYINT(1) NOT NULL DEFAULT 1
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS grade_subjects (
  grade_id INT NOT NULL,
  subject_id INT NOT NULL,
  PRIMARY KEY (grade_id, subject_id),
  FOREIGN KEY (grade_id) REFERENCES grades(id) ON DELETE CASCADE,
  FOREIGN KEY (subject_id) REFERENCES subjects(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS topics (
  id INT AUTO_INCREMENT PRIMARY KEY,
  grade_id INT NOT NULL,
  subject_id INT NOT NULL,
  name VARCHAR(120) NOT NULL,
  UNIQUE KEY uq_topics_grade_subject_name (grade_id, subject_id, name),
  FOREIGN KEY (grade_id) REFERENCES grades(id) ON DELETE CASCADE,
  FOREIGN KEY (subject_id) REFERENCES subjects(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

ALTER TABLE users
  ADD COLUMN grade_id INT NULL AFTER role,
  ADD INDEX idx_users_grade (grade_id),
  ADD CONSTRAINT fk_users_grade FOREIGN KEY (grade_id) REFERENCES grades(id) ON DELETE SET NULL;

ALTER TABLE questions
  ADD COLUMN grade_id INT NULL AFTER correct_option,
  ADD COLUMN subject_id INT NULL AFTER grade_id,
  ADD COLUMN topic_id INT NULL AFTER subject_id,
  ADD COLUMN difficulty ENUM('EASY','MEDIUM','HARD') NOT NULL DEFAULT 'MEDIUM' AFTER topic_id,
  ADD COLUMN marks INT NOT NULL DEFAULT 1 AFTER difficulty,
  ADD COLUMN explanation TEXT NULL AFTER marks,
  ADD COLUMN status ENUM('DRAFT','PUBLISHED','ARCHIVED') NOT NULL DEFAULT 'PUBLISHED' AFTER explanation,
  ADD INDEX idx_questions_catalogue (grade_id, subject_id, status),
  ADD INDEX idx_questions_topic (topic_id, status),
  ADD CONSTRAINT fk_questions_grade FOREIGN KEY (grade_id) REFERENCES grades(id) ON DELETE SET NULL,
  ADD CONSTRAINT fk_questions_subject FOREIGN KEY (subject_id) REFERENCES subjects(id) ON DELETE SET NULL,
  ADD CONSTRAINT fk_questions_topic FOREIGN KEY (topic_id) REFERENCES topics(id) ON DELETE SET NULL;

CREATE TABLE IF NOT EXISTS exams (
  id INT AUTO_INCREMENT PRIMARY KEY,
  title VARCHAR(180) NOT NULL,
  instructions TEXT NULL,
  grade_id INT NOT NULL,
  subject_id INT NOT NULL,
  duration_minutes INT NULL,
  max_attempts INT NOT NULL DEFAULT 1,
  pass_percent INT NOT NULL DEFAULT 40,
  negative_marking DECIMAL(5,2) NOT NULL DEFAULT 0,
  shuffle_questions TINYINT(1) NOT NULL DEFAULT 0,
  shuffle_options TINYINT(1) NOT NULL DEFAULT 0,
  result_mode ENUM('IMMEDIATE','SCORE_ONLY','HIDDEN') NOT NULL DEFAULT 'IMMEDIATE',
  status ENUM('DRAFT','PUBLISHED','ARCHIVED') NOT NULL DEFAULT 'DRAFT',
  starts_at DATETIME NULL,
  ends_at DATETIME NULL,
  created_by INT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (grade_id) REFERENCES grades(id) ON DELETE RESTRICT,
  FOREIGN KEY (subject_id) REFERENCES subjects(id) ON DELETE RESTRICT,
  FOREIGN KEY (created_by) REFERENCES users(id) ON DELETE SET NULL,
  INDEX idx_exams_catalogue (grade_id, subject_id, status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS exam_questions (
  exam_id INT NOT NULL,
  question_id INT NOT NULL,
  position_no INT NOT NULL,
  marks INT NOT NULL DEFAULT 1,
  PRIMARY KEY (exam_id, question_id),
  UNIQUE KEY uq_exam_questions_position (exam_id, position_no),
  FOREIGN KEY (exam_id) REFERENCES exams(id) ON DELETE CASCADE,
  FOREIGN KEY (question_id) REFERENCES questions(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

ALTER TABLE results
  DROP INDEX student_id,
  ADD COLUMN exam_id INT NULL AFTER student_id,
  ADD COLUMN attempt_no INT NOT NULL DEFAULT 1 AFTER exam_id,
  ADD COLUMN max_marks DECIMAL(8,2) NOT NULL DEFAULT 0 AFTER total,
  ADD COLUMN started_at DATETIME NULL AFTER max_marks,
  ADD COLUMN time_used_seconds INT NOT NULL DEFAULT 0 AFTER submitted_at,
  ADD COLUMN passed TINYINT(1) NULL AFTER time_used_seconds,
  MODIFY score DECIMAL(8,2) NOT NULL DEFAULT 0,
  ADD UNIQUE KEY uq_results_exam_student_attempt (exam_id, student_id, attempt_no),
  ADD INDEX idx_results_student (student_id, submitted_at),
  ADD INDEX idx_results_exam (exam_id, submitted_at),
  ADD CONSTRAINT fk_results_exam FOREIGN KEY (exam_id) REFERENCES exams(id) ON DELETE CASCADE;

ALTER TABLE result_answers
  ADD COLUMN question_id INT NULL AFTER result_id,
  ADD COLUMN subject_name VARCHAR(80) NULL AFTER selected_option,
  ADD COLUMN topic_name VARCHAR(120) NULL AFTER subject_name,
  ADD COLUMN explanation TEXT NULL AFTER topic_name,
  ADD COLUMN question_marks DECIMAL(6,2) NOT NULL DEFAULT 1 AFTER explanation,
  ADD COLUMN marks_awarded DECIMAL(6,2) NOT NULL DEFAULT 0 AFTER question_marks,
  ADD CONSTRAINT fk_result_answers_question FOREIGN KEY (question_id) REFERENCES questions(id) ON DELETE SET NULL;

INSERT INTO grades (class_no, label, stage, sort_order) VALUES
(1, 'Class 1', 'Foundation', 1), (2, 'Class 2', 'Foundation', 2), (3, 'Class 3', 'Foundation', 3),
(4, 'Class 4', 'Foundation', 4), (5, 'Class 5', 'Foundation', 5), (6, 'Class 6', 'Middle', 6),
(7, 'Class 7', 'Middle', 7), (8, 'Class 8', 'Middle', 8), (9, 'Class 9', 'Secondary', 9),
(10, 'Class 10', 'Secondary', 10), (11, 'Class 11', 'Senior Secondary', 11),
(12, 'Class 12', 'Senior Secondary', 12)
ON DUPLICATE KEY UPDATE label = VALUES(label), stage = VALUES(stage), sort_order = VALUES(sort_order);

INSERT INTO subjects (name, slug, accent_color, sort_order, active) VALUES
('English', 'english', '#2447f0', 10, 1), ('Mathematics', 'mathematics', '#0f766e', 20, 1),
('Environmental Studies', 'environmental-studies', '#15803d', 30, 1), ('Science', 'science', '#0369a1', 40, 1),
('Social Science', 'social-science', '#a85a06', 50, 1), ('Hindi', 'hindi', '#b42318', 60, 1),
('Sanskrit', 'sanskrit', '#7c2d12', 70, 1), ('Computer Science', 'computer-science', '#5b21b6', 80, 1),
('Physics', 'physics', '#155e75', 90, 1), ('Chemistry', 'chemistry', '#166534', 100, 1),
('Biology', 'biology', '#15803d', 110, 1), ('Accountancy', 'accountancy', '#92400e', 120, 1),
('Business Studies', 'business-studies', '#334155', 130, 1), ('Economics', 'economics', '#854d0e', 140, 1)
ON DUPLICATE KEY UPDATE name = VALUES(name), accent_color = VALUES(accent_color), sort_order = VALUES(sort_order), active = VALUES(active);

INSERT IGNORE INTO grade_subjects (grade_id, subject_id)
SELECT g.id, s.id FROM grades g JOIN subjects s ON s.slug IN ('english','mathematics','environmental-studies','hindi')
WHERE g.class_no BETWEEN 1 AND 5;
INSERT IGNORE INTO grade_subjects (grade_id, subject_id)
SELECT g.id, s.id FROM grades g JOIN subjects s ON s.slug IN ('english','mathematics','science','social-science','hindi','sanskrit','computer-science')
WHERE g.class_no BETWEEN 6 AND 8;
INSERT IGNORE INTO grade_subjects (grade_id, subject_id)
SELECT g.id, s.id FROM grades g JOIN subjects s ON s.slug IN ('english','mathematics','science','social-science','sanskrit','computer-science')
WHERE g.class_no BETWEEN 9 AND 10;
INSERT IGNORE INTO grade_subjects (grade_id, subject_id)
SELECT g.id, s.id FROM grades g JOIN subjects s ON s.slug IN ('english','mathematics','physics','chemistry','biology','computer-science','accountancy','business-studies','economics')
WHERE g.class_no BETWEEN 11 AND 12;

INSERT IGNORE INTO topics (grade_id, subject_id, name)
SELECT g.id, s.id, 'Java & OOP' FROM grades g JOIN subjects s ON s.slug = 'computer-science' WHERE g.class_no = 12;

UPDATE questions q
JOIN grades g ON g.class_no = 12
JOIN subjects s ON s.slug = 'computer-science'
LEFT JOIN topics t ON t.grade_id = g.id AND t.subject_id = s.id AND t.name = 'Java & OOP'
SET q.grade_id = g.id, q.subject_id = s.id, q.topic_id = t.id, q.difficulty = 'MEDIUM', q.marks = 1, q.status = 'PUBLISHED'
WHERE q.grade_id IS NULL;

INSERT IGNORE INTO exams (title, instructions, grade_id, subject_id, max_attempts, pass_percent, negative_marking, result_mode, status)
SELECT 'Java & OOP Fundamentals', 'Answer every question carefully. This legacy exam was migrated from the original single-paper system.', g.id, s.id, 1, 40, 0, 'IMMEDIATE', 'PUBLISHED'
FROM grades g JOIN subjects s ON s.slug = 'computer-science' WHERE g.class_no = 12;

INSERT IGNORE INTO exam_questions (exam_id, question_id, position_no, marks)
SELECT e.id, q.id, ROW_NUMBER() OVER (ORDER BY q.id), q.marks
FROM exams e
JOIN questions q ON q.grade_id = e.grade_id AND q.subject_id = e.subject_id AND q.status = 'PUBLISHED'
WHERE e.title = 'Java & OOP Fundamentals';

UPDATE results r
JOIN exams e ON e.title = 'Java & OOP Fundamentals'
SET r.exam_id = e.id, r.attempt_no = 1, r.max_marks = r.total,
    r.passed = CASE WHEN r.total > 0 AND (r.score * 100 / r.total) >= e.pass_percent THEN 1 ELSE 0 END
WHERE r.exam_id IS NULL;
