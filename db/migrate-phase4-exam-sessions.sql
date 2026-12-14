-- Phase 4 migration: persistent in-progress exam attempts.
USE online_exam;

CREATE TABLE IF NOT EXISTS exam_sessions (
  id INT AUTO_INCREMENT PRIMARY KEY,
  student_id INT NOT NULL,
  exam_id INT NOT NULL,
  status ENUM('IN_PROGRESS','SUBMITTED','EXPIRED') NOT NULL DEFAULT 'IN_PROGRESS',
  started_at DATETIME NOT NULL,
  deadline_at DATETIME NULL,
  current_index INT NOT NULL DEFAULT 0,
  snapshot_text MEDIUMTEXT NOT NULL,
  answers_text TEXT NULL,
  flagged_text TEXT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (student_id) REFERENCES users(id) ON DELETE CASCADE,
  FOREIGN KEY (exam_id) REFERENCES exams(id) ON DELETE CASCADE,
  INDEX idx_exam_sessions_student_exam (student_id, exam_id, status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
