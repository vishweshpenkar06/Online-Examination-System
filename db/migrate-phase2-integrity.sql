-- Phase 2 integrity migration (run once against the Phase 1 migrated database).
USE online_exam;

ALTER TABLE questions
  ADD COLUMN updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP AFTER created_at;

ALTER TABLE users
  ADD COLUMN updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP AFTER created_at;

ALTER TABLE exams
  ADD CONSTRAINT chk_exams_max_attempts CHECK (max_attempts > 0),
  ADD CONSTRAINT chk_exams_pass_percent CHECK (pass_percent BETWEEN 0 AND 100),
  ADD CONSTRAINT chk_exams_negative_marking CHECK (negative_marking >= 0);

ALTER TABLE exam_questions
  ADD CONSTRAINT chk_exam_questions_marks CHECK (marks > 0);

CREATE INDEX idx_results_student_exam ON results (student_id, exam_id, submitted_at);
CREATE INDEX idx_questions_status_grade_subject ON questions (status, grade_id, subject_id);
