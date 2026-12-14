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

INSERT INTO exams (title, instructions, grade_id, subject_id, duration_minutes, max_attempts, pass_percent, negative_marking, shuffle_questions, shuffle_options, result_mode, status)
SELECT 'Java & OOP Fundamentals', 'Answer every question carefully. This legacy exam was migrated from the original single-paper system.', g.id, s.id, NULL, 1, 40, 0, 0, 0, 'IMMEDIATE', 'PUBLISHED'
FROM grades g JOIN subjects s ON s.slug = 'computer-science' WHERE g.class_no = 12
  AND NOT EXISTS (SELECT 1 FROM exams e WHERE e.title = 'Java & OOP Fundamentals');

INSERT IGNORE INTO exam_questions (exam_id, question_id, position_no, marks)
SELECT e.id, q.id, ROW_NUMBER() OVER (ORDER BY q.id), q.marks
FROM exams e
JOIN questions q ON q.grade_id = e.grade_id AND q.subject_id = e.subject_id AND q.status = 'PUBLISHED'
WHERE e.title = 'Java & OOP Fundamentals';

-- Sample catalogue content: at least one published paper per stage.
INSERT IGNORE INTO topics (grade_id, subject_id, name)
SELECT g.id, s.id, t.topic_name
FROM (SELECT 3 AS class_no, 'english' AS slug, 'Vocabulary' AS topic_name
      UNION ALL SELECT 3, 'mathematics', 'Number Operations'
      UNION ALL SELECT 3, 'environmental-studies', 'Plants Around Us'
      UNION ALL SELECT 7, 'mathematics', 'Fractions'
      UNION ALL SELECT 7, 'science', 'Photosynthesis'
      UNION ALL SELECT 7, 'social-science', 'Maps and Government'
      UNION ALL SELECT 10, 'mathematics', 'Quadratic Equations'
      UNION ALL SELECT 10, 'science', 'Acids and Bases'
      UNION ALL SELECT 10, 'english', 'Grammar'
      UNION ALL SELECT 12, 'physics', 'Units and Measurement') t
JOIN grades g ON g.class_no = t.class_no
JOIN subjects s ON s.slug = t.slug;

INSERT INTO questions (question_text, option_a, option_b, option_c, option_d, correct_option, grade_id, subject_id, topic_id, difficulty, marks, explanation, status)
SELECT q.question_text, q.option_a, q.option_b, q.option_c, q.option_d, q.correct_option,
       g.id, s.id, tp.id, q.difficulty, q.marks, q.explanation, 'PUBLISHED'
FROM (
    SELECT 3 AS class_no, 'english' AS subject_slug, 'Vocabulary' AS topic_name, 'EASY' AS difficulty, 1 AS marks,
           'Which word is the opposite of happy?' AS question_text, 'joyful' AS option_a, 'sad' AS option_b, 'bright' AS option_c, 'kind' AS option_d, 'B' AS correct_option,
           'Opposite means reverse meaning, so sad is opposite to happy.' AS explanation
    UNION ALL SELECT 3, 'english', 'Vocabulary', 'EASY', 1,
           'Choose the correct spelling:', 'becouse', 'because', 'becuse', 'bekause', 'B', 'Because is spelled b-e-c-a-u-s-e.'
    UNION ALL SELECT 3, 'mathematics', 'Number Operations', 'EASY', 1,
           'What is 27 + 15?', '32', '42', '52', '41', 'B', '27 + 15 = 42.'
    UNION ALL SELECT 3, 'mathematics', 'Number Operations', 'EASY', 1,
           'Which number is even?', '7', '9', '12', '15', 'C', '12 divides exactly by 2.'
    UNION ALL SELECT 3, 'environmental-studies', 'Plants Around Us', 'EASY', 1,
           'Which part of a plant makes food?', 'Root', 'Leaf', 'Flower', 'Stem', 'B', 'Leaves use sunlight to make food.'
    UNION ALL SELECT 7, 'mathematics', 'Fractions', 'MEDIUM', 2,
           'What is 3/4 + 1/4?', '1/2', '1', '4/4 is wrong', '2/8', 'B', '3/4 + 1/4 = 4/4 = 1.'
    UNION ALL SELECT 7, 'science', 'Photosynthesis', 'MEDIUM', 1,
           'Which gas do plants take in for photosynthesis?', 'Oxygen', 'Carbon dioxide', 'Nitrogen', 'Hydrogen', 'B', 'Plants absorb carbon dioxide for photosynthesis.'
    UNION ALL SELECT 7, 'social-science', 'Maps and Government', 'MEDIUM', 1,
           'Which direction is opposite to north?', 'East', 'West', 'South', 'Up', 'C', 'South is opposite to north.'
    UNION ALL SELECT 10, 'mathematics', 'Quadratic Equations', 'MEDIUM', 2,
           'What is one root of x^2 - 5x + 6 = 0?', '2', '5', '-6', '0', 'A', '(x - 2)(x - 3) = 0 gives roots 2 and 3.'
    UNION ALL SELECT 10, 'science', 'Acids and Bases', 'MEDIUM', 1,
           'Which solution is basic?', 'Lemon juice', 'Vinegar', 'Soap solution', 'Rainwater', 'C', 'Soap solution is basic in nature.'
    UNION ALL SELECT 10, 'english', 'Grammar', 'MEDIUM', 1,
           'Choose the sentence with correct subject-verb agreement:', 'The team are ready.', 'The team is ready.', 'The team were ready yesterday.', 'The team be ready.', 'B', 'Team is treated as singular here, so is is correct.'
    UNION ALL SELECT 12, 'physics', 'Units and Measurement', 'HARD', 2,
           'Which unit measures electric current?', 'Volt', 'Ohm', 'Ampere', 'Watt', 'C', 'Electric current is measured in amperes.'
) q
JOIN grades g ON g.class_no = q.class_no
JOIN subjects s ON s.slug = q.subject_slug
LEFT JOIN topics tp ON tp.grade_id = g.id AND tp.subject_id = s.id AND tp.name = q.topic_name
WHERE NOT EXISTS (
    SELECT 1 FROM questions existing
    WHERE existing.question_text = q.question_text AND existing.grade_id = g.id AND existing.subject_id = s.id
);

INSERT INTO exams (title, instructions, grade_id, subject_id, duration_minutes, max_attempts, pass_percent, negative_marking, shuffle_questions, shuffle_options, result_mode, status)
SELECT sample.title, sample.instructions, g.id, s.id, sample.duration_minutes, sample.max_attempts, sample.pass_percent, sample.negative_marking, sample.shuffle_questions, sample.shuffle_options, 'IMMEDIATE', 'PUBLISHED'
FROM (
    SELECT 'Class 3 English Basics' AS title, 'Answer every question. Read each word carefully.' AS instructions, 3 AS class_no, 'english' AS subject_slug, NULL AS duration_minutes, 3 AS max_attempts, 50 AS pass_percent, 0 AS negative_marking, 0 AS shuffle_questions, 0 AS shuffle_options
    UNION ALL SELECT 'Class 3 Maths Sprint', 'Short practice paper. Show your thinking before choosing.', 3, 'mathematics', 10, 3, 50, 0, 0, 0
    UNION ALL SELECT 'Class 3 EVS Plants', 'Choose the best answer for each plant question.', 3, 'environmental-studies', NULL, 3, 50, 0, 0, 0
    UNION ALL SELECT 'Class 7 Fractions', 'Mixed foundation paper. Wrong answers have no negative marking in this sample.', 7, 'mathematics', 15, 2, 40, 0, 1, 0
    UNION ALL SELECT 'Class 10 Acids and Bases', 'Board-style sampler across maths, science, and English grammar.', 10, 'science', 20, 1, 40, 0, 1, 0
    UNION ALL SELECT 'Class 12 Physics Units', 'Senior-secondary physics check on units and measurement.', 12, 'physics', 10, 1, 40, 0, 0, 0
) sample
JOIN grades g ON g.class_no = sample.class_no
JOIN subjects s ON s.slug = sample.subject_slug
WHERE NOT EXISTS (SELECT 1 FROM exams e WHERE e.title = sample.title);

INSERT IGNORE INTO exam_questions (exam_id, question_id, position_no, marks)
SELECT e.id, q.id, ROW_NUMBER() OVER (PARTITION BY e.id ORDER BY q.id), q.marks
FROM exams e
JOIN questions q ON q.grade_id = e.grade_id AND q.subject_id = e.subject_id AND q.status = 'PUBLISHED'
WHERE e.title IN ('Class 3 English Basics','Class 3 Maths Sprint','Class 3 EVS Plants','Class 7 Fractions','Class 10 Acids and Bases','Class 12 Physics Units');

-- Phase 8 catalogue expansion: early-years, middle, and senior-stream samples.
INSERT IGNORE INTO topics (grade_id, subject_id, name)
SELECT g.id, s.id, t.topic_name
FROM (SELECT 1 AS class_no, 'english' AS slug, 'Alphabet Sounds' AS topic_name
      UNION ALL SELECT 1, 'mathematics', 'Counting'
      UNION ALL SELECT 5, 'environmental-studies', 'Water'
      UNION ALL SELECT 5, 'mathematics', 'Fractions Intro'
      UNION ALL SELECT 8, 'science', 'Sound'
      UNION ALL SELECT 8, 'social-science', 'Civics Basics'
      UNION ALL SELECT 11, 'accountancy', 'Journal Basics'
      UNION ALL SELECT 11, 'business-studies', 'Marketing Basics') t
JOIN grades g ON g.class_no = t.class_no
JOIN subjects s ON s.slug = t.slug;

INSERT INTO questions (question_text, option_a, option_b, option_c, option_d, correct_option, grade_id, subject_id, topic_id, difficulty, marks, explanation, status)
SELECT q.question_text, q.option_a, q.option_b, q.option_c, q.option_d, q.correct_option,
       g.id, s.id, tp.id, q.difficulty, q.marks, q.explanation, 'PUBLISHED'
FROM (
    SELECT 1 AS class_no, 'english' AS subject_slug, 'Alphabet Sounds' AS topic_name, 'EASY' AS difficulty, 1 AS marks,
           'Which word starts with the sound of B?' AS question_text, 'Cat' AS option_a, 'Ball' AS option_b, 'Dog' AS option_c, 'Sun' AS option_d, 'B' AS correct_option,
           'Ball starts with the B sound.' AS explanation
    UNION ALL SELECT 1, 'mathematics', 'Counting', 'EASY', 1,
           'How many legs does a spider have?', '4', '6', '8', '10', 'C', 'A spider has eight legs.'
    UNION ALL SELECT 5, 'environmental-studies', 'Water', 'EASY', 1,
           'Which of these is a source of clean drinking water?', 'Pond water with dirt', 'Hand pump water', 'Dirty pipe water', 'Sea water', 'B', 'Hand pump water is generally cleaner for drinking.'
    UNION ALL SELECT 5, 'mathematics', 'Fractions Intro', 'EASY', 1,
           'One half of 8 is:', '2', '4', '6', '16', 'B', 'Half of 8 is 4.'
    UNION ALL SELECT 8, 'science', 'Sound', 'MEDIUM', 1,
           'Sound travels fastest through which medium?', 'Vacuum', 'Air', 'Water', 'Steel', 'D', 'Sound travels fastest through solids such as steel.'
    UNION ALL SELECT 8, 'social-science', 'Civics Basics', 'MEDIUM', 1,
           'Who is the head of a Panchayat?', 'Sarpanch', 'Collector', 'Governor', 'MLA', 'A', 'The Sarpanch heads the Gram Panchayat.'
    UNION ALL SELECT 11, 'accountancy', 'Journal Basics', 'MEDIUM', 2,
           'In double entry, every debit has a:', 'Same debit', 'Corresponding credit', 'Loan', 'Discount', 'B', 'Double entry records a debit and a corresponding credit.'
    UNION ALL SELECT 11, 'business-studies', 'Marketing Basics', 'MEDIUM', 1,
           'Which is an element of the marketing mix?', 'Place', 'Profit only', 'Tax', 'Wage', 'A', 'Place is one of the four Ps of marketing.'
) q
JOIN grades g ON g.class_no = q.class_no
JOIN subjects s ON s.slug = q.subject_slug
LEFT JOIN topics tp ON tp.grade_id = g.id AND tp.subject_id = s.id AND tp.name = q.topic_name
WHERE NOT EXISTS (
    SELECT 1 FROM questions existing
    WHERE existing.question_text = q.question_text AND existing.grade_id = g.id AND existing.subject_id = s.id
);

INSERT INTO exams (title, instructions, grade_id, subject_id, duration_minutes, max_attempts, pass_percent, negative_marking, shuffle_questions, shuffle_options, result_mode, status)
SELECT sample.title, sample.instructions, g.id, s.id, sample.duration_minutes, sample.max_attempts, sample.pass_percent, sample.negative_marking, sample.shuffle_questions, sample.shuffle_options, 'IMMEDIATE', 'PUBLISHED'
FROM (
    SELECT 'Class 1 Sounds and Counting' AS title, 'Listen/read each question carefully. There is no rush.' AS instructions, 1 AS class_no, 'english' AS subject_slug, NULL AS duration_minutes, 5 AS max_attempts, 50 AS pass_percent, 0 AS negative_marking, 0 AS shuffle_questions, 0 AS shuffle_options
    UNION ALL SELECT 'Class 1 Number Fun', 'Count and choose. Answers are checked right after submission.', 1, 'mathematics', NULL, 5, 50, 0, 0, 0
    UNION ALL SELECT 'Class 5 Water Wise', 'Class 5 EVS check on water sources and daily habits.', 5, 'environmental-studies', 10, 2, 50, 0, 0, 0
    UNION ALL SELECT 'Class 8 Sound Check', 'Middle-school science sampler on sound.', 8, 'science', 10, 2, 40, 0, 1, 0
    UNION ALL SELECT 'Class 8 Civics Basics', 'Middle-school civics sampler on local government.', 8, 'social-science', 10, 2, 40, 0, 1, 0
    UNION ALL SELECT 'Class 11 Accountancy Starter', 'Senior-secondary commerce starter paper.', 11, 'accountancy', 15, 1, 40, 0, 0, 0
    UNION ALL SELECT 'Class 11 Business Basics', 'Senior-secondary business studies starter paper.', 11, 'business-studies', 15, 1, 40, 0, 0, 0
) sample
JOIN grades g ON g.class_no = sample.class_no
JOIN subjects s ON s.slug = sample.subject_slug
WHERE NOT EXISTS (SELECT 1 FROM exams e WHERE e.title = sample.title);

INSERT IGNORE INTO exam_questions (exam_id, question_id, position_no, marks)
SELECT e.id, q.id, ROW_NUMBER() OVER (PARTITION BY e.id ORDER BY q.id), q.marks
FROM exams e
JOIN questions q ON q.grade_id = e.grade_id AND q.subject_id = e.subject_id AND q.status = 'PUBLISHED'
WHERE e.title IN ('Class 1 Sounds and Counting','Class 1 Number Fun','Class 5 Water Wise','Class 8 Sound Check','Class 8 Civics Basics','Class 11 Accountancy Starter','Class 11 Business Basics');
