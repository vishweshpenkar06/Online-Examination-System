CREATE DATABASE IF NOT EXISTS online_exam CHARACTER SET utf8mb4;
USE online_exam;

CREATE TABLE grades (
  id         INT AUTO_INCREMENT PRIMARY KEY,
  class_no   INT NOT NULL UNIQUE,
  label      VARCHAR(30) NOT NULL UNIQUE,
  stage      VARCHAR(40) NOT NULL,
  sort_order INT NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE subjects (
  id           INT AUTO_INCREMENT PRIMARY KEY,
  name         VARCHAR(80) NOT NULL UNIQUE,
  slug         VARCHAR(80) NOT NULL UNIQUE,
  accent_color VARCHAR(20) NULL,
  sort_order   INT NOT NULL DEFAULT 0,
  active       TINYINT(1) NOT NULL DEFAULT 1
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE grade_subjects (
  grade_id   INT NOT NULL,
  subject_id INT NOT NULL,
  PRIMARY KEY (grade_id, subject_id),
  FOREIGN KEY (grade_id) REFERENCES grades(id) ON DELETE CASCADE,
  FOREIGN KEY (subject_id) REFERENCES subjects(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE topics (
  id         INT AUTO_INCREMENT PRIMARY KEY,
  grade_id   INT NOT NULL,
  subject_id INT NOT NULL,
  name       VARCHAR(120) NOT NULL,
  UNIQUE KEY uq_topics_grade_subject_name (grade_id, subject_id, name),
  FOREIGN KEY (grade_id) REFERENCES grades(id) ON DELETE CASCADE,
  FOREIGN KEY (subject_id) REFERENCES subjects(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE users (
  id            INT AUTO_INCREMENT PRIMARY KEY,
  name          VARCHAR(100) NOT NULL,
  email         VARCHAR(150) NOT NULL UNIQUE,
  password_hash VARCHAR(72)  NOT NULL,
  role          ENUM('ADMIN','STUDENT') NOT NULL DEFAULT 'STUDENT',
  grade_id      INT NULL,
  created_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (grade_id) REFERENCES grades(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE questions (
  id             INT AUTO_INCREMENT PRIMARY KEY,
  question_text  VARCHAR(1000) NOT NULL,
  option_a       VARCHAR(255) NOT NULL,
  option_b       VARCHAR(255) NOT NULL,
  option_c       VARCHAR(255) NOT NULL,
  option_d       VARCHAR(255) NOT NULL,
  correct_option CHAR(1) NOT NULL CHECK (correct_option IN ('A','B','C','D')),
  grade_id       INT NULL,
  subject_id     INT NULL,
  topic_id       INT NULL,
  difficulty     ENUM('EASY','MEDIUM','HARD') NOT NULL DEFAULT 'MEDIUM',
  marks          INT NOT NULL DEFAULT 1 CHECK (marks > 0),
  explanation    TEXT NULL,
  status         ENUM('DRAFT','PUBLISHED','ARCHIVED') NOT NULL DEFAULT 'PUBLISHED',
  created_at     TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at     TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (grade_id) REFERENCES grades(id) ON DELETE SET NULL,
  FOREIGN KEY (subject_id) REFERENCES subjects(id) ON DELETE SET NULL,
  FOREIGN KEY (topic_id) REFERENCES topics(id) ON DELETE SET NULL,
  INDEX idx_questions_catalogue (grade_id, subject_id, status),
  INDEX idx_questions_topic (topic_id, status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE exams (
  id                INT AUTO_INCREMENT PRIMARY KEY,
  title             VARCHAR(180) NOT NULL,
  instructions      TEXT NULL,
  grade_id          INT NOT NULL,
  subject_id        INT NOT NULL,
  duration_minutes  INT NULL,
  max_attempts      INT NOT NULL DEFAULT 1 CHECK (max_attempts > 0),
  pass_percent      INT NOT NULL DEFAULT 40 CHECK (pass_percent BETWEEN 0 AND 100),
  negative_marking  DECIMAL(5,2) NOT NULL DEFAULT 0,
  shuffle_questions TINYINT(1) NOT NULL DEFAULT 0,
  shuffle_options   TINYINT(1) NOT NULL DEFAULT 0,
  result_mode       ENUM('IMMEDIATE','SCORE_ONLY','HIDDEN') NOT NULL DEFAULT 'IMMEDIATE',
  status            ENUM('DRAFT','PUBLISHED','ARCHIVED') NOT NULL DEFAULT 'DRAFT',
  starts_at         DATETIME NULL,
  ends_at           DATETIME NULL,
  created_by        INT NULL,
  created_at        TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at        TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (grade_id) REFERENCES grades(id) ON DELETE RESTRICT,
  FOREIGN KEY (subject_id) REFERENCES subjects(id) ON DELETE RESTRICT,
  FOREIGN KEY (created_by) REFERENCES users(id) ON DELETE SET NULL,
  INDEX idx_exams_catalogue (grade_id, subject_id, status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE exam_questions (
  exam_id     INT NOT NULL,
  question_id INT NOT NULL,
  position_no INT NOT NULL,
  marks       INT NOT NULL DEFAULT 1 CHECK (marks > 0),
  PRIMARY KEY (exam_id, question_id),
  UNIQUE KEY uq_exam_questions_position (exam_id, position_no),
  FOREIGN KEY (exam_id) REFERENCES exams(id) ON DELETE CASCADE,
  FOREIGN KEY (question_id) REFERENCES questions(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE exam_sessions (
  id            INT AUTO_INCREMENT PRIMARY KEY,
  student_id    INT NOT NULL,
  exam_id       INT NOT NULL,
  status        ENUM('IN_PROGRESS','SUBMITTED','EXPIRED') NOT NULL DEFAULT 'IN_PROGRESS',
  started_at    DATETIME NOT NULL,
  deadline_at   DATETIME NULL,
  current_index INT NOT NULL DEFAULT 0,
  snapshot_text MEDIUMTEXT NOT NULL,
  answers_text  TEXT NULL,
  flagged_text  TEXT NULL,
  created_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (student_id) REFERENCES users(id) ON DELETE CASCADE,
  FOREIGN KEY (exam_id) REFERENCES exams(id) ON DELETE CASCADE,
  INDEX idx_exam_sessions_student_exam (student_id, exam_id, status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE results (
  id                INT AUTO_INCREMENT PRIMARY KEY,
  student_id        INT NOT NULL,
  exam_id           INT NULL,
  attempt_no        INT NOT NULL DEFAULT 1,
  score             DECIMAL(8,2) NOT NULL DEFAULT 0,
  total             INT NOT NULL DEFAULT 0,
  max_marks         DECIMAL(8,2) NOT NULL DEFAULT 0,
  started_at        DATETIME NULL,
  submitted_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  time_used_seconds INT NOT NULL DEFAULT 0,
  passed            TINYINT(1) NULL,
  UNIQUE KEY uq_results_exam_student_attempt (exam_id, student_id, attempt_no),
  FOREIGN KEY (student_id) REFERENCES users(id) ON DELETE CASCADE,
  FOREIGN KEY (exam_id) REFERENCES exams(id) ON DELETE CASCADE,
  INDEX idx_results_student (student_id, submitted_at),
  INDEX idx_results_exam (exam_id, submitted_at),
  INDEX idx_results_exam_score (exam_id, score DESC),
  INDEX idx_results_student_exam (student_id, exam_id, submitted_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE result_answers (
  id              INT AUTO_INCREMENT PRIMARY KEY,
  result_id       INT NOT NULL,
  question_id     INT NULL,
  question_no     INT NOT NULL,
  question_text   VARCHAR(1000) NOT NULL,
  option_a        VARCHAR(255) NOT NULL,
  option_b        VARCHAR(255) NOT NULL,
  option_c        VARCHAR(255) NOT NULL,
  option_d        VARCHAR(255) NOT NULL,
  correct_option  CHAR(1) NOT NULL,
  selected_option CHAR(1) NULL,
  subject_name    VARCHAR(80) NULL,
  topic_name      VARCHAR(120) NULL,
  explanation     TEXT NULL,
  question_marks  DECIMAL(6,2) NOT NULL DEFAULT 1,
  marks_awarded   DECIMAL(6,2) NOT NULL DEFAULT 0,
  FOREIGN KEY (result_id) REFERENCES results(id) ON DELETE CASCADE,
  FOREIGN KEY (question_id) REFERENCES questions(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
