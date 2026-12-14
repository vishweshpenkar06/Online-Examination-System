USE online_exam;

INSERT INTO grades (class_no, label, stage, sort_order) VALUES
(1, 'Class 1', 'Foundation', 1),
(2, 'Class 2', 'Foundation', 2),
(3, 'Class 3', 'Foundation', 3),
(4, 'Class 4', 'Foundation', 4),
(5, 'Class 5', 'Foundation', 5),
(6, 'Class 6', 'Middle', 6),
(7, 'Class 7', 'Middle', 7),
(8, 'Class 8', 'Middle', 8),
(9, 'Class 9', 'Secondary', 9),
(10, 'Class 10', 'Secondary', 10),
(11, 'Class 11', 'Senior Secondary', 11),
(12, 'Class 12', 'Senior Secondary', 12)
ON DUPLICATE KEY UPDATE label = VALUES(label), stage = VALUES(stage), sort_order = VALUES(sort_order);

INSERT INTO subjects (name, slug, accent_color, sort_order, active) VALUES
('English', 'english', '#2447f0', 10, 1),
('Mathematics', 'mathematics', '#0f766e', 20, 1),
('Environmental Studies', 'environmental-studies', '#15803d', 30, 1),
('Science', 'science', '#0369a1', 40, 1),
('Social Science', 'social-science', '#a85a06', 50, 1),
('Hindi', 'hindi', '#b42318', 60, 1),
('Sanskrit', 'sanskrit', '#7c2d12', 70, 1),
('Computer Science', 'computer-science', '#5b21b6', 80, 1),
('Physics', 'physics', '#155e75', 90, 1),
('Chemistry', 'chemistry', '#166534', 100, 1),
('Biology', 'biology', '#15803d', 110, 1),
('Accountancy', 'accountancy', '#92400e', 120, 1),
('Business Studies', 'business-studies', '#334155', 130, 1),
('Economics', 'economics', '#854d0e', 140, 1)
ON DUPLICATE KEY UPDATE name = VALUES(name), accent_color = VALUES(accent_color), sort_order = VALUES(sort_order), active = VALUES(active);

-- Foundation grades
INSERT IGNORE INTO grade_subjects (grade_id, subject_id)
SELECT g.id, s.id FROM grades g JOIN subjects s ON s.slug IN ('english','mathematics','environmental-studies','hindi')
WHERE g.class_no BETWEEN 1 AND 5;

-- Middle grades
INSERT IGNORE INTO grade_subjects (grade_id, subject_id)
SELECT g.id, s.id FROM grades g JOIN subjects s ON s.slug IN ('english','mathematics','science','social-science','hindi','sanskrit','computer-science')
WHERE g.class_no BETWEEN 6 AND 8;

-- Secondary grades
INSERT IGNORE INTO grade_subjects (grade_id, subject_id)
SELECT g.id, s.id FROM grades g JOIN subjects s ON s.slug IN ('english','mathematics','science','social-science','sanskrit','computer-science')
WHERE g.class_no BETWEEN 9 AND 10;

-- Senior secondary: common subjects plus stream subjects
INSERT IGNORE INTO grade_subjects (grade_id, subject_id)
SELECT g.id, s.id FROM grades g JOIN subjects s ON s.slug IN ('english','mathematics','physics','chemistry','biology','computer-science','accountancy','business-studies','economics')
WHERE g.class_no BETWEEN 11 AND 12;

INSERT IGNORE INTO topics (grade_id, subject_id, name)
SELECT g.id, s.id, t.topic_name
FROM grades g
JOIN subjects s ON s.slug = 'computer-science'
JOIN (SELECT 'Java & OOP' AS topic_name UNION ALL SELECT 'Programming Fundamentals') t
WHERE g.class_no = 12;

INSERT INTO questions (question_text, option_a, option_b, option_c, option_d, correct_option, grade_id, subject_id, topic_id, difficulty, marks, explanation, status)
SELECT q.question_text, q.option_a, q.option_b, q.option_c, q.option_d, q.correct_option,
       g.id, s.id, tp.id, 'MEDIUM', 1, NULL, 'PUBLISHED'
FROM (
    SELECT 'Which keyword is used to inherit a class in Java?' AS question_text, 'implements' AS option_a, 'extends' AS option_b, 'inherits' AS option_c, 'super' AS option_d, 'B' AS correct_option
    UNION ALL SELECT 'Which OOP concept hides internal details and exposes only what is needed?', 'Encapsulation', 'Inheritance', 'Polymorphism', 'Abstraction', 'A'
    UNION ALL SELECT 'Which collection does not allow duplicate elements?', 'ArrayList', 'LinkedList', 'Set', 'Map', 'C'
    UNION ALL SELECT 'What is the default value of a boolean instance field in Java?', 'true', 'false', '0', 'null', 'B'
    UNION ALL SELECT 'Which method is the entry point of a Java program?', 'start()', 'main()', 'run()', 'init()', 'B'
    UNION ALL SELECT 'Which keyword prevents a class from being inherited?', 'static', 'final', 'private', 'volatile', 'B'
    UNION ALL SELECT 'Which exception is unchecked?', 'IOException', 'SQLException', 'NullPointerException', 'FileNotFoundException', 'C'
    UNION ALL SELECT 'What does JVM stand for?', 'Java Virtual Machine', 'Java Verified Method', 'Just Virtual Memory', 'Java Variable Manager', 'A'
    UNION ALL SELECT 'Which access modifier makes a member visible only within its own class?', 'public', 'protected', 'default', 'private', 'D'
    UNION ALL SELECT 'Which interface is used to define a task for a thread?', 'Runnable', 'Serializable', 'Comparable', 'Cloneable', 'A'
) q
JOIN grades g ON g.class_no = 12
JOIN subjects s ON s.slug = 'computer-science'
LEFT JOIN topics tp ON tp.grade_id = g.id AND tp.subject_id = s.id AND tp.name = 'Java & OOP'
WHERE NOT EXISTS (SELECT 1 FROM questions existing WHERE existing.question_text = q.question_text AND existing.grade_id = g.id AND existing.subject_id = s.id);

INSERT IGNORE INTO exams (title, instructions, grade_id, subject_id, duration_minutes, max_attempts, pass_percent, negative_marking, shuffle_questions, shuffle_options, result_mode, status)
SELECT 'Java & OOP Fundamentals', 'Answer every question carefully. This legacy exam was migrated from the original single-paper system.', g.id, s.id, NULL, 1, 40, 0, 0, 0, 'IMMEDIATE', 'PUBLISHED'
FROM grades g JOIN subjects s ON s.slug = 'computer-science' WHERE g.class_no = 12;

INSERT IGNORE INTO exam_questions (exam_id, question_id, position_no, marks)
SELECT e.id, q.id, ROW_NUMBER() OVER (ORDER BY q.id), q.marks
FROM exams e
JOIN questions q ON q.grade_id = e.grade_id AND q.subject_id = e.subject_id AND q.status = 'PUBLISHED'
WHERE e.title = 'Java & OOP Fundamentals';
