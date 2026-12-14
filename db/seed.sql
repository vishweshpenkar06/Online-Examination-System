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

-- Demo exam pack: at least three published papers per class (Classes 1-12).
-- Idempotent: safe to re-run alongside db/seed.sql on a populated database.

INSERT IGNORE INTO topics (grade_id, subject_id, name)
SELECT g.id, s.id, t.topic_name
FROM (
    SELECT 1 AS class_no, 'environmental-studies' AS slug, 'Nature Around Us' AS topic_name
    UNION ALL
    SELECT 1 AS class_no, 'hindi' AS slug, 'Varnamala' AS topic_name
    UNION ALL
    SELECT 2 AS class_no, 'english' AS slug, 'Words and Sentences' AS topic_name
    UNION ALL
    SELECT 2 AS class_no, 'mathematics' AS slug, 'Numbers and Shapes' AS topic_name
    UNION ALL
    SELECT 2 AS class_no, 'environmental-studies' AS slug, 'Living Things' AS topic_name
    UNION ALL
    SELECT 3 AS class_no, 'hindi' AS slug, 'Varnamala' AS topic_name
    UNION ALL
    SELECT 4 AS class_no, 'english' AS slug, 'Grammar and Vocabulary' AS topic_name
    UNION ALL
    SELECT 4 AS class_no, 'mathematics' AS slug, 'Number Operations' AS topic_name
    UNION ALL
    SELECT 4 AS class_no, 'environmental-studies' AS slug, 'Food and Health' AS topic_name
    UNION ALL
    SELECT 5 AS class_no, 'english' AS slug, 'Reading and Grammar' AS topic_name
    UNION ALL
    SELECT 5 AS class_no, 'mathematics' AS slug, 'Fractions Intro' AS topic_name
    UNION ALL
    SELECT 5 AS class_no, 'hindi' AS slug, 'Vyakaran' AS topic_name
    UNION ALL
    SELECT 6 AS class_no, 'mathematics' AS slug, 'Integers Intro' AS topic_name
    UNION ALL
    SELECT 6 AS class_no, 'science' AS slug, 'Getting to Know Plants' AS topic_name
    UNION ALL
    SELECT 6 AS class_no, 'english' AS slug, 'Grammar and Vocabulary' AS topic_name
    UNION ALL
    SELECT 7 AS class_no, 'english' AS slug, 'Vocabulary Skills' AS topic_name
    UNION ALL
    SELECT 7 AS class_no, 'science' AS slug, 'Photosynthesis' AS topic_name
    UNION ALL
    SELECT 8 AS class_no, 'mathematics' AS slug, 'Algebraic Expressions' AS topic_name
    UNION ALL
    SELECT 8 AS class_no, 'english' AS slug, 'Grammar Edge' AS topic_name
    UNION ALL
    SELECT 9 AS class_no, 'mathematics' AS slug, 'Number Systems' AS topic_name
    UNION ALL
    SELECT 9 AS class_no, 'science' AS slug, 'Matter Around Us' AS topic_name
    UNION ALL
    SELECT 9 AS class_no, 'english' AS slug, 'Grammar Pro' AS topic_name
    UNION ALL
    SELECT 10 AS class_no, 'mathematics' AS slug, 'Trigonometry Basics' AS topic_name
    UNION ALL
    SELECT 10 AS class_no, 'english' AS slug, 'Literature and Reading' AS topic_name
    UNION ALL
    SELECT 10 AS class_no, 'social-science' AS slug, 'Nationalism in India' AS topic_name
    UNION ALL
    SELECT 11 AS class_no, 'mathematics' AS slug, 'Sets and Functions' AS topic_name
    UNION ALL
    SELECT 11 AS class_no, 'chemistry' AS slug, 'Mole Concept' AS topic_name
    UNION ALL
    SELECT 12 AS class_no, 'chemistry' AS slug, 'Electrochemistry' AS topic_name
    UNION ALL
    SELECT 12 AS class_no, 'mathematics' AS slug, 'Determinants and Calculus' AS topic_name
) t
JOIN grades g ON g.class_no = t.class_no
JOIN subjects s ON s.slug = t.slug;

INSERT INTO questions (question_text, option_a, option_b, option_c, option_d, correct_option, grade_id, subject_id, topic_id, difficulty, marks, explanation, status)
SELECT q.question_text, q.option_a, q.option_b, q.option_c, q.option_d, q.correct_option,
       g.id, s.id, tp.id, q.difficulty, q.marks, q.explanation, 'PUBLISHED'
FROM (
    SELECT 1 AS class_no, 'environmental-studies' AS subject_slug, 'Nature Around Us' AS topic_name, 'EASY' AS difficulty, 1 AS marks, 'Which of these is a fruit we can eat?' AS question_text, 'Leaf' AS option_a, 'Mango' AS option_b, 'Root' AS option_c, 'Flower' AS option_d, 'B' AS correct_option, 'Mango is a sweet fruit.' AS explanation
    UNION ALL
    SELECT 1 AS class_no, 'environmental-studies' AS subject_slug, 'Nature Around Us' AS topic_name, 'EASY' AS difficulty, 1 AS marks, 'Which animal says ''moo''?' AS question_text, 'Lion' AS option_a, 'Dog' AS option_b, 'Cow' AS option_c, 'Cat' AS option_d, 'C' AS correct_option, 'A cow says moo.' AS explanation
    UNION ALL
    SELECT 1 AS class_no, 'environmental-studies' AS subject_slug, 'Nature Around Us' AS topic_name, 'EASY' AS difficulty, 1 AS marks, 'Which part of a plant grows underground?' AS question_text, 'Flower' AS option_a, 'Leaf' AS option_b, 'Stem' AS option_c, 'Root' AS option_d, 'D' AS correct_option, 'Roots grow under the soil.' AS explanation
    UNION ALL
    SELECT 1 AS class_no, 'environmental-studies' AS subject_slug, 'Nature Around Us' AS topic_name, 'EASY' AS difficulty, 1 AS marks, 'Which bird cannot fly?' AS question_text, 'Sparrow' AS option_a, 'Pigeon' AS option_b, 'Penguin' AS option_c, 'Parrot' AS option_d, 'C' AS correct_option, 'Penguins swim but cannot fly.' AS explanation
    UNION ALL
    SELECT 1 AS class_no, 'environmental-studies' AS subject_slug, 'Nature Around Us' AS topic_name, 'EASY' AS difficulty, 1 AS marks, 'Which sense helps us smell flowers?' AS question_text, 'Eyes' AS option_a, 'Nose' AS option_b, 'Ear' AS option_c, 'Tongue' AS option_d, 'B' AS correct_option, 'We smell with our nose.' AS explanation
    UNION ALL
    SELECT 1 AS class_no, 'hindi' AS subject_slug, 'Varnamala' AS topic_name, 'EASY' AS difficulty, 1 AS marks, '''अ'' से कौन सा शब्द शुरू होता है?' AS question_text, 'आम' AS option_a, 'किताब' AS option_b, 'मछली' AS option_c, 'घर' AS option_d, 'A' AS correct_option, 'अ से आम।' AS explanation
    UNION ALL
    SELECT 1 AS class_no, 'hindi' AS subject_slug, 'Varnamala' AS topic_name, 'EASY' AS difficulty, 1 AS marks, '''क'' से कौन सा शब्द बनता है?' AS question_text, 'मछली' AS option_a, 'चिड़िया' AS option_b, 'किताब' AS option_c, 'सेब' AS option_d, 'C' AS correct_option, 'क से किताब।' AS explanation
    UNION ALL
    SELECT 1 AS class_no, 'hindi' AS subject_slug, 'Varnamala' AS topic_name, 'EASY' AS difficulty, 1 AS marks, 'सूरज को और किस नाम से कहते हैं?' AS question_text, 'चाँद' AS option_a, 'सूरज' AS option_b, 'तारा' AS option_c, 'बादल' AS option_d, 'B' AS correct_option, 'सूरज ही सूर्य है।' AS explanation
    UNION ALL
    SELECT 1 AS class_no, 'hindi' AS subject_slug, 'Varnamala' AS topic_name, 'EASY' AS difficulty, 1 AS marks, 'मछली कहाँ रहती है?' AS question_text, 'पेड़ पर' AS option_a, 'आसमान में' AS option_b, 'पानी में' AS option_c, 'कुएँ में' AS option_d, 'C' AS correct_option, 'मछली पानी में रहती है।' AS explanation
    UNION ALL
    SELECT 1 AS class_no, 'hindi' AS subject_slug, 'Varnamala' AS topic_name, 'EASY' AS difficulty, 1 AS marks, '''ब'' से शुरू होने वाला शब्द कौन सा है?' AS question_text, 'स्कूल' AS option_a, 'गेंद' AS option_b, 'नदी' AS option_c, 'बत्तख' AS option_d, 'D' AS correct_option, 'ब से बत्तख।' AS explanation
    UNION ALL
    SELECT 2 AS class_no, 'english' AS subject_slug, 'Words and Sentences' AS topic_name, 'EASY' AS difficulty, 1 AS marks, 'Which word means the opposite of ''big''?' AS question_text, 'Large' AS option_a, 'Small' AS option_b, 'Tall' AS option_c, 'Round' AS option_d, 'B' AS correct_option, 'Small is opposite to big.' AS explanation
    UNION ALL
    SELECT 2 AS class_no, 'english' AS subject_slug, 'Words and Sentences' AS topic_name, 'EASY' AS difficulty, 1 AS marks, 'Choose the plural of ''box''.' AS question_text, 'Boxs' AS option_a, 'Boxes' AS option_b, 'Boxies' AS option_c, 'Boxen' AS option_d, 'B' AS correct_option, 'Box becomes boxes.' AS explanation
    UNION ALL
    SELECT 2 AS class_no, 'english' AS subject_slug, 'Words and Sentences' AS topic_name, 'EASY' AS difficulty, 1 AS marks, 'Which word rhymes with ''cat''?' AS question_text, 'Dog' AS option_a, 'Hat' AS option_b, 'Sun' AS option_c, 'Fish' AS option_d, 'B' AS correct_option, 'Cat and hat rhyme.' AS explanation
    UNION ALL
    SELECT 2 AS class_no, 'english' AS subject_slug, 'Words and Sentences' AS topic_name, 'EASY' AS difficulty, 1 AS marks, 'Pick the correct sentence.' AS question_text, 'She go to school.' AS option_a, 'She goes to school.' AS option_b, 'She going to school.' AS option_c, 'She gone school.' AS option_d, 'B' AS correct_option, 'With ''she'' we use ''goes''.' AS explanation
    UNION ALL
    SELECT 2 AS class_no, 'english' AS subject_slug, 'Words and Sentences' AS topic_name, 'EASY' AS difficulty, 1 AS marks, 'Which is a naming word (noun)?' AS question_text, 'Run' AS option_a, 'Quickly' AS option_b, 'Teacher' AS option_c, 'Sing' AS option_d, 'C' AS correct_option, 'Teacher is a person, a noun.' AS explanation
    UNION ALL
    SELECT 2 AS class_no, 'mathematics' AS subject_slug, 'Numbers and Shapes' AS topic_name, 'EASY' AS difficulty, 1 AS marks, 'What is 45 + 30?' AS question_text, '65' AS option_a, '75' AS option_b, '85' AS option_c, '70' AS option_d, 'B' AS correct_option, '45 + 30 = 75.' AS explanation
    UNION ALL
    SELECT 2 AS class_no, 'mathematics' AS subject_slug, 'Numbers and Shapes' AS topic_name, 'EASY' AS difficulty, 1 AS marks, 'Which number comes just before 100?' AS question_text, '101' AS option_a, '99' AS option_b, '90' AS option_c, '109' AS option_d, 'B' AS correct_option, '99 comes before 100.' AS explanation
    UNION ALL
    SELECT 2 AS class_no, 'mathematics' AS subject_slug, 'Numbers and Shapes' AS topic_name, 'EASY' AS difficulty, 1 AS marks, 'How many sides does a triangle have?' AS question_text, '2' AS option_a, '3' AS option_b, '4' AS option_c, '5' AS option_d, 'B' AS correct_option, 'A triangle has 3 sides.' AS explanation
    UNION ALL
    SELECT 2 AS class_no, 'mathematics' AS subject_slug, 'Numbers and Shapes' AS topic_name, 'EASY' AS difficulty, 1 AS marks, 'What is 8 - 3?' AS question_text, '4' AS option_a, '5' AS option_b, '6' AS option_c, '3' AS option_d, 'B' AS correct_option, '8 - 3 = 5.' AS explanation
    UNION ALL
    SELECT 2 AS class_no, 'mathematics' AS subject_slug, 'Numbers and Shapes' AS topic_name, 'EASY' AS difficulty, 1 AS marks, 'Which shape is round like a ball?' AS question_text, 'Square' AS option_a, 'Triangle' AS option_b, 'Circle' AS option_c, 'Rectangle' AS option_d, 'C' AS correct_option, 'A circle is round.' AS explanation
    UNION ALL
    SELECT 2 AS class_no, 'environmental-studies' AS subject_slug, 'Living Things' AS topic_name, 'EASY' AS difficulty, 1 AS marks, 'Which of these is a living thing?' AS question_text, 'Stone' AS option_a, 'Chair' AS option_b, 'Plant' AS option_c, 'Toy car' AS option_d, 'C' AS correct_option, 'A plant is alive and grows.' AS explanation
    UNION ALL
    SELECT 2 AS class_no, 'environmental-studies' AS subject_slug, 'Living Things' AS topic_name, 'EASY' AS difficulty, 1 AS marks, 'Which animal gives us milk?' AS question_text, 'Lion' AS option_a, 'Hen' AS option_b, 'Cow' AS option_c, 'Frog' AS option_d, 'C' AS correct_option, 'Cows give milk.' AS explanation
    UNION ALL
    SELECT 2 AS class_no, 'environmental-studies' AS subject_slug, 'Living Things' AS topic_name, 'EASY' AS difficulty, 1 AS marks, 'What do plants need to grow?' AS question_text, 'Darkness only' AS option_a, 'Sunlight and water' AS option_b, 'Plastic bags' AS option_c, 'Loud music' AS option_d, 'B' AS correct_option, 'Plants need sunlight and water.' AS explanation
    UNION ALL
    SELECT 2 AS class_no, 'environmental-studies' AS subject_slug, 'Living Things' AS topic_name, 'EASY' AS difficulty, 1 AS marks, 'Which helps keep our surroundings clean?' AS question_text, 'Throwing garbage anywhere' AS option_a, 'Throwing garbage in a dustbin' AS option_b, 'Burning leaves daily' AS option_c, 'Spitting on roads' AS option_d, 'B' AS correct_option, 'Garbage belongs in a dustbin.' AS explanation
    UNION ALL
    SELECT 2 AS class_no, 'environmental-studies' AS subject_slug, 'Living Things' AS topic_name, 'EASY' AS difficulty, 1 AS marks, 'Which part helps a bird to fly?' AS question_text, 'Beak' AS option_a, 'Wing' AS option_b, 'Tail feather only' AS option_c, 'Leg' AS option_d, 'B' AS correct_option, 'Wings help birds fly.' AS explanation
    UNION ALL
    SELECT 3 AS class_no, 'hindi' AS subject_slug, 'Varnamala' AS topic_name, 'EASY' AS difficulty, 1 AS marks, '''विद्यालय'' का अर्थ है?' AS question_text, 'पुस्तक' AS option_a, 'स्कूल' AS option_b, 'परीक्षा' AS option_c, 'पाठ' AS option_d, 'B' AS correct_option, 'विद्यालय मतलब स्कूल।' AS explanation
    UNION ALL
    SELECT 3 AS class_no, 'hindi' AS subject_slug, 'Varnamala' AS topic_name, 'EASY' AS difficulty, 1 AS marks, '''बड़ा'' का विलोम शब्द है?' AS question_text, 'लंबा' AS option_a, 'छोटा' AS option_b, 'मोटा' AS option_c, 'ऊँचा' AS option_d, 'B' AS correct_option, 'बड़े का उल्टा छोटा।' AS explanation
    UNION ALL
    SELECT 3 AS class_no, 'hindi' AS subject_slug, 'Varnamala' AS topic_name, 'EASY' AS difficulty, 1 AS marks, 'कौन सा शब्द संज्ञा है?' AS question_text, 'तेज़' AS option_a, 'दौड़ना' AS option_b, 'किताब' AS option_c, 'धीरे' AS option_d, 'C' AS correct_option, 'किताब एक वस्तु का नाम है।' AS explanation
    UNION ALL
    SELECT 3 AS class_no, 'hindi' AS subject_slug, 'Varnamala' AS topic_name, 'EASY' AS difficulty, 1 AS marks, '''सूरज'' का पर्यायवाची है?' AS question_text, 'चंद्रमा' AS option_a, 'रवि' AS option_b, 'बादल' AS option_c, 'तारा' AS option_d, 'B' AS correct_option, 'रवि सूर्य का नाम है।' AS explanation
    UNION ALL
    SELECT 3 AS class_no, 'hindi' AS subject_slug, 'Varnamala' AS topic_name, 'EASY' AS difficulty, 1 AS marks, 'सही वर्तनी कौन सी है?' AS question_text, 'विद्यालय' AS option_a, 'विदालय' AS option_b, 'वध्यालय' AS option_c, 'विधालय' AS option_d, 'A' AS correct_option, 'विद्यालय सही लिखा जाता है।' AS explanation
    UNION ALL
    SELECT 4 AS class_no, 'english' AS subject_slug, 'Grammar and Vocabulary' AS topic_name, 'EASY' AS difficulty, 1 AS marks, 'Which word is the synonym of ''happy''?' AS question_text, 'Sad' AS option_a, 'Glad' AS option_b, 'Angry' AS option_c, 'Tired' AS option_d, 'B' AS correct_option, 'Glad means happy.' AS explanation
    UNION ALL
    SELECT 4 AS class_no, 'english' AS subject_slug, 'Grammar and Vocabulary' AS topic_name, 'EASY' AS difficulty, 1 AS marks, 'Choose the correct sentence.' AS question_text, 'They was playing.' AS option_a, 'They were playing.' AS option_b, 'They play yesterday.' AS option_c, 'They playing now.' AS option_d, 'B' AS correct_option, 'With ''they'' we use ''were'' for past.' AS explanation
    UNION ALL
    SELECT 4 AS class_no, 'english' AS subject_slug, 'Grammar and Vocabulary' AS topic_name, 'EASY' AS difficulty, 1 AS marks, 'Which article fits: ''___ apple''?' AS question_text, 'A' AS option_a, 'An' AS option_b, 'The of' AS option_c, 'Some' AS option_d, 'B' AS correct_option, 'Apple starts with a vowel sound, so ''an''.' AS explanation
    UNION ALL
    SELECT 4 AS class_no, 'english' AS subject_slug, 'Grammar and Vocabulary' AS topic_name, 'EASY' AS difficulty, 1 AS marks, 'What is the past tense of ''go''?' AS question_text, 'Goes' AS option_a, 'Went' AS option_b, 'Going' AS option_c, 'Gone to' AS option_d, 'B' AS correct_option, 'Past of go is went.' AS explanation
    UNION ALL
    SELECT 4 AS class_no, 'english' AS subject_slug, 'Grammar and Vocabulary' AS topic_name, 'EASY' AS difficulty, 1 AS marks, 'Which word is a pronoun?' AS question_text, 'Ravi' AS option_a, 'Quickly' AS option_b, 'She' AS option_c, 'Jump' AS option_d, 'C' AS correct_option, 'She is a pronoun used for a girl.' AS explanation
    UNION ALL
    SELECT 4 AS class_no, 'mathematics' AS subject_slug, 'Number Operations' AS topic_name, 'EASY' AS difficulty, 1 AS marks, 'What is 236 + 145?' AS question_text, '371' AS option_a, '381' AS option_b, '391' AS option_c, '361' AS option_d, 'B' AS correct_option, '236 + 145 = 381.' AS explanation
    UNION ALL
    SELECT 4 AS class_no, 'mathematics' AS subject_slug, 'Number Operations' AS topic_name, 'EASY' AS difficulty, 1 AS marks, 'What is 9 × 7?' AS question_text, '56' AS option_a, '63' AS option_b, '72' AS option_c, '54' AS option_d, 'B' AS correct_option, '9 × 7 = 63.' AS explanation
    UNION ALL
    SELECT 4 AS class_no, 'mathematics' AS subject_slug, 'Number Operations' AS topic_name, 'EASY' AS difficulty, 1 AS marks, 'Half of 60 is?' AS question_text, '20' AS option_a, '30' AS option_b, '40' AS option_c, '15' AS option_d, 'B' AS correct_option, 'Half of 60 is 30.' AS explanation
    UNION ALL
    SELECT 4 AS class_no, 'mathematics' AS subject_slug, 'Number Operations' AS topic_name, 'EASY' AS difficulty, 1 AS marks, 'Which is the largest 3-digit number?' AS question_text, '900' AS option_a, '999' AS option_b, '909' AS option_c, '990' AS option_d, 'B' AS correct_option, '999 is the greatest 3-digit number.' AS explanation
    UNION ALL
    SELECT 4 AS class_no, 'mathematics' AS subject_slug, 'Number Operations' AS topic_name, 'EASY' AS difficulty, 1 AS marks, 'What is 1000 - 250?' AS question_text, '650' AS option_a, '700' AS option_b, '750' AS option_c, '800' AS option_d, 'C' AS correct_option, '1000 - 250 = 750.' AS explanation
    UNION ALL
    SELECT 4 AS class_no, 'environmental-studies' AS subject_slug, 'Food and Health' AS topic_name, 'EASY' AS difficulty, 1 AS marks, 'Which food gives us instant energy?' AS question_text, 'Candy' AS option_a, 'Banana' AS option_b, 'Water' AS option_c, 'Salt' AS option_d, 'B' AS correct_option, 'Banana gives quick energy.' AS explanation
    UNION ALL
    SELECT 4 AS class_no, 'environmental-studies' AS subject_slug, 'Food and Health' AS topic_name, 'EASY' AS difficulty, 1 AS marks, 'Which vitamin do we get from sunlight?' AS question_text, 'Vitamin A' AS option_a, 'Vitamin B' AS option_b, 'Vitamin C' AS option_c, 'Vitamin D' AS option_d, 'D' AS correct_option, 'Sunlight helps our body make vitamin D.' AS explanation
    UNION ALL
    SELECT 4 AS class_no, 'environmental-studies' AS subject_slug, 'Food and Health' AS topic_name, 'EASY' AS difficulty, 1 AS marks, 'Which meal is the most important of the day?' AS question_text, 'Dinner' AS option_a, 'Breakfast' AS option_b, 'Lunch' AS option_c, 'Midnight snack' AS option_d, 'B' AS correct_option, 'Breakfast starts our day with fuel.' AS explanation
    UNION ALL
    SELECT 4 AS class_no, 'environmental-studies' AS subject_slug, 'Food and Health' AS topic_name, 'EASY' AS difficulty, 1 AS marks, 'How many hours of sleep should a child take?' AS question_text, '4 hours' AS option_a, '6 hours' AS option_b, '8-10 hours' AS option_c, '12 hours only' AS option_d, 'C' AS correct_option, 'Children need about 8-10 hours of sleep.' AS explanation
    UNION ALL
    SELECT 4 AS class_no, 'environmental-studies' AS subject_slug, 'Food and Health' AS topic_name, 'EASY' AS difficulty, 1 AS marks, 'Which habit keeps teeth strong?' AS question_text, 'Eating only sweets' AS option_a, 'Brushing twice a day' AS option_b, 'Skipping brushing' AS option_c, 'Drinking only soda' AS option_d, 'B' AS correct_option, 'Brushing twice daily keeps teeth strong.' AS explanation
    UNION ALL
    SELECT 5 AS class_no, 'english' AS subject_slug, 'Reading and Grammar' AS topic_name, 'MEDIUM' AS difficulty, 1 AS marks, 'Which word is an antonym of ''ancient''?' AS question_text, 'Old' AS option_a, 'Modern' AS option_b, 'Antique' AS option_c, 'Early' AS option_d, 'B' AS correct_option, 'Modern is opposite to ancient.' AS explanation
    UNION ALL
    SELECT 5 AS class_no, 'english' AS subject_slug, 'Reading and Grammar' AS topic_name, 'MEDIUM' AS difficulty, 1 AS marks, 'Choose the passive-friendly correct form: ''The letter ___ written by her.''' AS question_text, 'is' AS option_a, 'are' AS option_b, 'were be' AS option_c, 'be' AS option_d, 'A' AS correct_option, 'Singular letter takes ''is''.' AS explanation
    UNION ALL
    SELECT 5 AS class_no, 'english' AS subject_slug, 'Reading and Grammar' AS topic_name, 'MEDIUM' AS difficulty, 1 AS marks, 'Which sentence uses the future tense?' AS question_text, 'She writes a poem.' AS option_a, 'She wrote a poem.' AS option_b, 'She will write a poem.' AS option_c, 'She is writing a poem.' AS option_d, 'C' AS correct_option, '''Will write'' shows future action.' AS explanation
    UNION ALL
    SELECT 5 AS class_no, 'english' AS subject_slug, 'Reading and Grammar' AS topic_name, 'MEDIUM' AS difficulty, 1 AS marks, 'What does the idiom ''break the ice'' mean?' AS question_text, 'Break frozen water' AS option_a, 'Start a conversation socially' AS option_b, 'Fight loudly' AS option_c, 'Make cold drinks' AS option_d, 'B' AS correct_option, 'To break the ice is to ease social awkwardness.' AS explanation
    UNION ALL
    SELECT 5 AS class_no, 'english' AS subject_slug, 'Reading and Grammar' AS topic_name, 'MEDIUM' AS difficulty, 1 AS marks, 'Which is a collective noun?' AS question_text, 'Teacher' AS option_a, 'Happiness' AS option_b, 'Team' AS option_c, 'Quickly' AS option_d, 'C' AS correct_option, 'Team is a group, a collective noun.' AS explanation
    UNION ALL
    SELECT 5 AS class_no, 'mathematics' AS subject_slug, 'Fractions Intro' AS topic_name, 'MEDIUM' AS difficulty, 1 AS marks, 'What is 2/3 + 1/3?' AS question_text, '3/3 = 1' AS option_a, '1/6' AS option_b, '3/6' AS option_c, '2/6' AS option_d, 'A' AS correct_option, 'Same denominators: 3/3 which equals 1.' AS explanation
    UNION ALL
    SELECT 5 AS class_no, 'mathematics' AS subject_slug, 'Fractions Intro' AS topic_name, 'MEDIUM' AS difficulty, 1 AS marks, 'Which fraction is the largest?' AS question_text, '1/4' AS option_a, '1/2' AS option_b, '1/8' AS option_c, '1/3' AS option_d, 'B' AS correct_option, 'Half is bigger than other unit fractions here.' AS explanation
    UNION ALL
    SELECT 5 AS class_no, 'mathematics' AS subject_slug, 'Fractions Intro' AS topic_name, 'MEDIUM' AS difficulty, 1 AS marks, 'What is 3/4 of 24?' AS question_text, '12' AS option_a, '16' AS option_b, '18' AS option_c, '20' AS option_d, 'C' AS correct_option, '3/4 of 24 = 18.' AS explanation
    UNION ALL
    SELECT 5 AS class_no, 'mathematics' AS subject_slug, 'Fractions Intro' AS topic_name, 'MEDIUM' AS difficulty, 1 AS marks, 'Convert 7/10 into a percentage.' AS question_text, '7%' AS option_a, '17%' AS option_b, '70%' AS option_c, '700%' AS option_d, 'C' AS correct_option, '7/10 = 70/100 = 70%.' AS explanation
    UNION ALL
    SELECT 5 AS class_no, 'mathematics' AS subject_slug, 'Fractions Intro' AS topic_name, 'MEDIUM' AS difficulty, 1 AS marks, 'Which of these is an improper fraction?' AS question_text, '3/4' AS option_a, '5/4' AS option_b, '1/2' AS option_c, '7/9' AS option_d, 'B' AS correct_option, 'In 5/4 numerator is bigger than denominator.' AS explanation
    UNION ALL
    SELECT 5 AS class_no, 'hindi' AS subject_slug, 'Vyakaran' AS topic_name, 'MEDIUM' AS difficulty, 1 AS marks, '''खिलाड़ी'' शब्द में कौन सी संज्ञा है?' AS question_text, 'भाववाचक' AS option_a, 'जातिवाचक' AS option_b, 'व्यक्तिवाचक' AS option_c, 'समूहवाचक' AS option_d, 'B' AS correct_option, 'खिलाड़ी किसी भी खिलाड़ी-वर्ग का नाम है।' AS explanation
    UNION ALL
    SELECT 5 AS class_no, 'hindi' AS subject_slug, 'Vyakaran' AS topic_name, 'MEDIUM' AS difficulty, 1 AS marks, '''वह बहुत अच्छा खेलता है'' — ''बहुत'' क्या है?' AS question_text, 'संज्ञा' AS option_a, 'सर्वनाम' AS option_b, 'विशेषण' AS option_c, 'क्रिया विशेषण' AS option_d, 'D' AS correct_option, 'बहुत खेलने की विशेषता बताता है।' AS explanation
    UNION ALL
    SELECT 5 AS class_no, 'hindi' AS subject_slug, 'Vyakaran' AS topic_name, 'MEDIUM' AS difficulty, 1 AS marks, '''राम ने खाना खाया'' में क्रिया है?' AS question_text, 'राम' AS option_a, 'ने' AS option_b, 'खाना' AS option_c, 'खाया' AS option_d, 'D' AS correct_option, 'खाया क्रिया है।' AS explanation
    UNION ALL
    SELECT 5 AS class_no, 'hindi' AS subject_slug, 'Vyakaran' AS topic_name, 'MEDIUM' AS difficulty, 1 AS marks, '''उजाला'' का विलोम है?' AS question_text, 'प्रकाश' AS option_a, 'अँधेरा' AS option_b, 'दिन' AS option_c, 'सुबह' AS option_d, 'B' AS correct_option, 'उजाले का उल्टा अँधेरा।' AS explanation
    UNION ALL
    SELECT 5 AS class_no, 'hindi' AS subject_slug, 'Vyakaran' AS topic_name, 'MEDIUM' AS difficulty, 1 AS marks, '''मेरा विद्यालय बहुत बड़ा है'' — ''मेरा'' कौन सा सर्वनाम है?' AS question_text, 'निजवाचक' AS option_a, 'पुरुषवाचक' AS option_b, 'प्रश्नवाचक' AS option_c, 'संबंधवाचक' AS option_d, 'B' AS correct_option, 'मेरा पुरुषवाचक सर्वनाम का रूप है।' AS explanation
    UNION ALL
    SELECT 6 AS class_no, 'mathematics' AS subject_slug, 'Integers Intro' AS topic_name, 'MEDIUM' AS difficulty, 1 AS marks, 'Which integer is greater: -3 or -7?' AS question_text, '-3' AS option_a, '-7' AS option_b, 'Both equal' AS option_c, 'Cannot say' AS option_d, 'A' AS correct_option, '-3 is closer to zero, so it is greater.' AS explanation
    UNION ALL
    SELECT 6 AS class_no, 'mathematics' AS subject_slug, 'Integers Intro' AS topic_name, 'MEDIUM' AS difficulty, 1 AS marks, 'What is (-5) + 8?' AS question_text, '13' AS option_a, '3' AS option_b, '-3' AS option_c, '-13' AS option_d, 'B' AS correct_option, '-5 + 8 = 3.' AS explanation
    UNION ALL
    SELECT 6 AS class_no, 'mathematics' AS subject_slug, 'Integers Intro' AS topic_name, 'MEDIUM' AS difficulty, 1 AS marks, 'The sum of two negative integers is always?' AS question_text, 'Positive' AS option_a, 'Negative' AS option_b, 'Zero' AS option_c, 'Same numbers' AS option_d, 'B' AS correct_option, 'Adding negatives gives a negative.' AS explanation
    UNION ALL
    SELECT 6 AS class_no, 'mathematics' AS subject_slug, 'Integers Intro' AS topic_name, 'MEDIUM' AS difficulty, 1 AS marks, 'Which number is neither positive nor negative?' AS question_text, '1' AS option_a, '-1' AS option_b, '0' AS option_c, '10' AS option_d, 'C' AS correct_option, 'Zero is neither.' AS explanation
    UNION ALL
    SELECT 6 AS class_no, 'mathematics' AS subject_slug, 'Integers Intro' AS topic_name, 'MEDIUM' AS difficulty, 1 AS marks, 'What is 12 - (-4)?' AS question_text, '8' AS option_a, '16' AS option_b, '-16' AS option_c, '4' AS option_d, 'B' AS correct_option, 'Subtracting a negative adds: 12 + 4 = 16.' AS explanation
    UNION ALL
    SELECT 6 AS class_no, 'science' AS subject_slug, 'Getting to Know Plants' AS topic_name, 'MEDIUM' AS difficulty, 1 AS marks, 'Which pigment traps sunlight in leaves?' AS question_text, 'Melanin' AS option_a, 'Chlorophyll' AS option_b, 'Haemoglobin' AS option_c, 'Keratin' AS option_d, 'B' AS correct_option, 'Chlorophyll traps light for photosynthesis.' AS explanation
    UNION ALL
    SELECT 6 AS class_no, 'science' AS subject_slug, 'Getting to Know Plants' AS topic_name, 'MEDIUM' AS difficulty, 1 AS marks, 'The process by which plants make food is called?' AS question_text, 'Respiration' AS option_a, 'Transpiration' AS option_b, 'Photosynthesis' AS option_c, 'Digestion' AS option_d, 'C' AS correct_option, 'Plants make food by photosynthesis.' AS explanation
    UNION ALL
    SELECT 6 AS class_no, 'science' AS subject_slug, 'Getting to Know Plants' AS topic_name, 'MEDIUM' AS difficulty, 1 AS marks, 'Which plant part absorbs water and minerals?' AS question_text, 'Leaf' AS option_a, 'Flower' AS option_b, 'Root' AS option_c, 'Fruit' AS option_d, 'C' AS correct_option, 'Roots absorb water and minerals.' AS explanation
    UNION ALL
    SELECT 6 AS class_no, 'science' AS subject_slug, 'Getting to Know Plants' AS topic_name, 'MEDIUM' AS difficulty, 1 AS marks, 'Stomata are tiny pores mainly found on?' AS question_text, 'Roots' AS option_a, 'Stem only' AS option_b, 'Leaves' AS option_c, 'Seeds' AS option_d, 'C' AS correct_option, 'Stomata on leaves exchange gases.' AS explanation
    UNION ALL
    SELECT 6 AS class_no, 'science' AS subject_slug, 'Getting to Know Plants' AS topic_name, 'MEDIUM' AS difficulty, 1 AS marks, 'Which of these is a non-flowering plant?' AS question_text, 'Rose' AS option_a, 'Mango' AS option_b, 'Fern' AS option_c, 'Tulip' AS option_d, 'C' AS correct_option, 'Ferns reproduce by spores, not flowers.' AS explanation
    UNION ALL
    SELECT 6 AS class_no, 'english' AS subject_slug, 'Grammar and Vocabulary' AS topic_name, 'MEDIUM' AS difficulty, 1 AS marks, 'Which sentence is in the present perfect tense?' AS question_text, 'She has finished her work.' AS option_a, 'She finishes her work daily.' AS option_b, 'She finished her work yesterday.' AS option_c, 'She will finish her work.' AS option_d, 'A' AS correct_option, '''Has finished'' is present perfect.' AS explanation
    UNION ALL
    SELECT 6 AS class_no, 'english' AS subject_slug, 'Grammar and Vocabulary' AS topic_name, 'MEDIUM' AS difficulty, 1 AS marks, 'Choose the superlative degree of ''good''.' AS question_text, 'Better' AS option_a, 'Best' AS option_b, 'Goodest' AS option_c, 'More good' AS option_d, 'B' AS correct_option, 'Superlative of good is best.' AS explanation
    UNION ALL
    SELECT 6 AS class_no, 'english' AS subject_slug, 'Grammar and Vocabulary' AS topic_name, 'MEDIUM' AS difficulty, 1 AS marks, 'Which word means ''very large''?' AS question_text, 'Tiny' AS option_a, 'Huge' AS option_b, 'Narrow' AS option_c, 'Silent' AS option_d, 'B' AS correct_option, 'Huge means very large.' AS explanation
    UNION ALL
    SELECT 6 AS class_no, 'english' AS subject_slug, 'Grammar and Vocabulary' AS topic_name, 'MEDIUM' AS difficulty, 1 AS marks, 'Pick the correct question tag: ''He can swim, ___?''' AS question_text, 'can''t he?' AS option_a, 'can he?' AS option_b, 'can''t he tag?' AS option_c, 'doesn''t he?' AS option_d, 'A' AS correct_option, 'Positive statement takes negative tag: can''t he?' AS explanation
    UNION ALL
    SELECT 6 AS class_no, 'english' AS subject_slug, 'Grammar and Vocabulary' AS topic_name, 'MEDIUM' AS difficulty, 1 AS marks, 'Which is a compound sentence?' AS question_text, 'She ran home.' AS option_a, 'She ran home and cooked dinner.' AS option_b, 'Running home, she cooked.' AS option_c, 'She cooked at home.' AS option_d, 'B' AS correct_option, 'Two clauses joined by ''and'' make it compound.' AS explanation
    UNION ALL
    SELECT 7 AS class_no, 'english' AS subject_slug, 'Vocabulary Skills' AS topic_name, 'MEDIUM' AS difficulty, 1 AS marks, 'The word ''transparent'' most nearly means?' AS question_text, 'Opaque' AS option_a, 'Clear' AS option_b, 'Fragile' AS option_c, 'Noisy' AS option_d, 'B' AS correct_option, 'Transparent means clear enough to see through.' AS explanation
    UNION ALL
    SELECT 7 AS class_no, 'english' AS subject_slug, 'Vocabulary Skills' AS topic_name, 'MEDIUM' AS difficulty, 1 AS marks, 'Which sentence has the correct adverb?' AS question_text, 'He speaks loud.' AS option_a, 'He speaks loudly.' AS option_b, 'He loud speaks.' AS option_c, 'He is loud speak.' AS option_d, 'B' AS correct_option, 'Loudly is the adverb modifying speaks.' AS explanation
    UNION ALL
    SELECT 7 AS class_no, 'english' AS subject_slug, 'Vocabulary Skills' AS topic_name, 'MEDIUM' AS difficulty, 1 AS marks, 'Choose the synonym of ''scarce''.' AS question_text, 'Plentiful' AS option_a, 'Rare' AS option_b, 'Common' AS option_c, 'Cheap' AS option_d, 'B' AS correct_option, 'Scarce means rare or in short supply.' AS explanation
    UNION ALL
    SELECT 7 AS class_no, 'english' AS subject_slug, 'Vocabulary Skills' AS topic_name, 'MEDIUM' AS difficulty, 1 AS marks, 'Which is the reported form of: He said, ''I am busy.''' AS question_text, 'He said that he is busy.' AS option_a, 'He said that he was busy.' AS option_b, 'He said that I am busy.' AS option_c, 'He says he busy.' AS option_d, 'B' AS correct_option, 'Reporting changes ''am'' to ''was''.' AS explanation
    UNION ALL
    SELECT 7 AS class_no, 'english' AS subject_slug, 'Vocabulary Skills' AS topic_name, 'MEDIUM' AS difficulty, 1 AS marks, 'Identify the adjective: ''The brave soldier marched.''' AS question_text, 'Soldier' AS option_a, 'Marched' AS option_b, 'Brave' AS option_c, 'The' AS option_d, 'C' AS correct_option, 'Brave describes the soldier.' AS explanation
    UNION ALL
    SELECT 7 AS class_no, 'science' AS subject_slug, 'Photosynthesis' AS topic_name, 'MEDIUM' AS difficulty, 1 AS marks, 'The raw materials for photosynthesis are?' AS question_text, 'Oxygen and glucose' AS option_a, 'Carbon dioxide and water' AS option_b, 'Nitrogen and oxygen' AS option_c, 'Soil and minerals only' AS option_d, 'B' AS correct_option, 'CO2 and water are the raw materials.' AS explanation
    UNION ALL
    SELECT 7 AS class_no, 'science' AS subject_slug, 'Photosynthesis' AS topic_name, 'MEDIUM' AS difficulty, 1 AS marks, 'Photosynthesis releases which gas?' AS question_text, 'Carbon dioxide' AS option_a, 'Nitrogen' AS option_b, 'Oxygen' AS option_c, 'Hydrogen' AS option_d, 'C' AS correct_option, 'Oxygen is released as a by-product.' AS explanation
    UNION ALL
    SELECT 7 AS class_no, 'science' AS subject_slug, 'Photosynthesis' AS topic_name, 'MEDIUM' AS difficulty, 1 AS marks, 'Which cell organelle does photosynthesis?' AS question_text, 'Nucleus' AS option_a, 'Chloroplast' AS option_b, 'Mitochondria' AS option_c, 'Vacuole' AS option_d, 'B' AS correct_option, 'Chloroplasts contain chlorophyll.' AS explanation
    UNION ALL
    SELECT 7 AS class_no, 'science' AS subject_slug, 'Photosynthesis' AS topic_name, 'MEDIUM' AS difficulty, 1 AS marks, 'Leaf veins carry the prepared food in the form of?' AS question_text, 'Starch' AS option_a, 'Glucose' AS option_b, 'Protein' AS option_c, 'Fat' AS option_d, 'B' AS correct_option, 'Glucose is made and moved as food.' AS explanation
    UNION ALL
    SELECT 7 AS class_no, 'science' AS subject_slug, 'Photosynthesis' AS topic_name, 'MEDIUM' AS difficulty, 1 AS marks, 'The green pigment in leaves is?' AS question_text, 'Carotene' AS option_a, 'Chlorophyll' AS option_b, 'Xanthophyll' AS option_c, 'Melanin' AS option_d, 'B' AS correct_option, 'Chlorophyll gives leaves their green colour.' AS explanation
    UNION ALL
    SELECT 8 AS class_no, 'mathematics' AS subject_slug, 'Algebraic Expressions' AS topic_name, 'MEDIUM' AS difficulty, 1 AS marks, 'Simplify: 5x + 3x - 2x' AS question_text, '6x' AS option_a, '10x' AS option_b, '8x' AS option_c, '5x' AS option_d, 'A' AS correct_option, '5x + 3x - 2x = 6x.' AS explanation
    UNION ALL
    SELECT 8 AS class_no, 'mathematics' AS subject_slug, 'Algebraic Expressions' AS topic_name, 'MEDIUM' AS difficulty, 1 AS marks, 'The coefficient of x in 7xy is?' AS question_text, '7' AS option_a, '7y' AS option_b, 'x' AS option_c, 'y' AS option_d, 'B' AS correct_option, 'Coefficient is 7y multiplying x.' AS explanation
    UNION ALL
    SELECT 8 AS class_no, 'mathematics' AS subject_slug, 'Algebraic Expressions' AS topic_name, 'MEDIUM' AS difficulty, 1 AS marks, 'Factorise: x² - 9' AS question_text, '(x-3)(x+3)' AS option_a, '(x-9)(x+1)' AS option_b, '(x-3)²' AS option_c, '(x+3)²' AS option_d, 'A' AS correct_option, 'Difference of squares: (x-3)(x+3).' AS explanation
    UNION ALL
    SELECT 8 AS class_no, 'mathematics' AS subject_slug, 'Algebraic Expressions' AS topic_name, 'MEDIUM' AS difficulty, 1 AS marks, 'If a = 3, value of 2a² + 1 is?' AS question_text, '19' AS option_a, '13' AS option_b, '10' AS option_c, '37' AS option_d, 'A' AS correct_option, '2(9) + 1 = 19.' AS explanation
    UNION ALL
    SELECT 8 AS class_no, 'mathematics' AS subject_slug, 'Algebraic Expressions' AS topic_name, 'MEDIUM' AS difficulty, 1 AS marks, 'Which is a monomial?' AS question_text, 'x + y' AS option_a, '3x²' AS option_b, 'x - 2' AS option_c, '2x + 3y' AS option_d, 'B' AS correct_option, '3x² has a single term.' AS explanation
    UNION ALL
    SELECT 8 AS class_no, 'english' AS subject_slug, 'Grammar Edge' AS topic_name, 'MEDIUM' AS difficulty, 1 AS marks, 'Choose the correct sentence.' AS question_text, 'Neither the teacher nor the students was present.' AS option_a, 'Neither the teacher nor the students were present.' AS option_b, 'Neither the students nor teacher were present.' AS option_c, 'Neither the teacher nor students is present.' AS option_d, 'B' AS correct_option, 'With ''neither...nor'', verb agrees with nearer subject ''students'' (plural).' AS explanation
    UNION ALL
    SELECT 8 AS class_no, 'english' AS subject_slug, 'Grammar Edge' AS topic_name, 'MEDIUM' AS difficulty, 1 AS marks, 'Which is the comparative form of ''far''?' AS question_text, 'Farther' AS option_a, 'Farest' AS option_b, 'More farer' AS option_c, 'Farthest' AS option_d, 'A' AS correct_option, 'Comparative of far is farther (distance).' AS explanation
    UNION ALL
    SELECT 8 AS class_no, 'english' AS subject_slug, 'Grammar Edge' AS topic_name, 'MEDIUM' AS difficulty, 1 AS marks, 'Pick the word spelled correctly.' AS question_text, 'Occassion' AS option_a, 'Occasion' AS option_b, 'Ocassion' AS option_c, 'Occason' AS option_d, 'B' AS correct_option, 'Occasion has double c and single s.' AS explanation
    UNION ALL
    SELECT 8 AS class_no, 'english' AS subject_slug, 'Grammar Edge' AS topic_name, 'MEDIUM' AS difficulty, 1 AS marks, '''Unless you hurry, you will miss the bus'' — ''unless'' introduces a?' AS question_text, 'Noun clause' AS option_a, 'Adverb clause' AS option_b, 'Adjective clause' AS option_c, 'Phrase' AS option_d, 'B' AS correct_option, 'Unless clause tells when, an adverb clause.' AS explanation
    UNION ALL
    SELECT 8 AS class_no, 'english' AS subject_slug, 'Grammar Edge' AS topic_name, 'MEDIUM' AS difficulty, 1 AS marks, 'Which voice is correct? ''The work was completed by the team.''' AS question_text, 'Active voice' AS option_a, 'Passive voice' AS option_b, 'Interrogative' AS option_c, 'Imperative' AS option_d, 'B' AS correct_option, '''Was completed by'' shows passive voice.' AS explanation
    UNION ALL
    SELECT 9 AS class_no, 'mathematics' AS subject_slug, 'Number Systems' AS topic_name, 'MEDIUM' AS difficulty, 2 AS marks, 'Which of these is an irrational number?' AS question_text, '22/7' AS option_a, '√2' AS option_b, '0.75' AS option_c, '√4' AS option_d, 'B' AS correct_option, '√2 cannot be written as a simple fraction.' AS explanation
    UNION ALL
    SELECT 9 AS class_no, 'mathematics' AS subject_slug, 'Number Systems' AS topic_name, 'MEDIUM' AS difficulty, 2 AS marks, 'The decimal expansion of 1/3 is?' AS question_text, 'Terminating' AS option_a, 'Non-terminating repeating' AS option_b, 'Non-terminating non-repeating' AS option_c, 'Integer' AS option_d, 'B' AS correct_option, '1/3 = 0.333... repeating.' AS explanation
    UNION ALL
    SELECT 9 AS class_no, 'mathematics' AS subject_slug, 'Number Systems' AS topic_name, 'MEDIUM' AS difficulty, 2 AS marks, '√3 × √3 equals?' AS question_text, '3' AS option_a, '9' AS option_b, '√9 only as 3?' AS option_c, '1.5' AS option_d, 'A' AS correct_option, '√3 × √3 = 3.' AS explanation
    UNION ALL
    SELECT 9 AS class_no, 'mathematics' AS subject_slug, 'Number Systems' AS topic_name, 'MEDIUM' AS difficulty, 2 AS marks, 'Which lies between 2 and 3?' AS question_text, '√5' AS option_a, '√11' AS option_b, '√7' AS option_c, '√12' AS option_d, 'C' AS correct_option, '√7 ≈ 2.65.' AS explanation
    UNION ALL
    SELECT 9 AS class_no, 'mathematics' AS subject_slug, 'Number Systems' AS topic_name, 'MEDIUM' AS difficulty, 2 AS marks, 'Rationalising factor of 1/√5 is?' AS question_text, '√5' AS option_a, '5' AS option_b, '1/5' AS option_c, '√5/5 only' AS option_d, 'A' AS correct_option, 'Multiply top and bottom by √5 to rationalise.' AS explanation
    UNION ALL
    SELECT 9 AS class_no, 'science' AS subject_slug, 'Matter Around Us' AS topic_name, 'MEDIUM' AS difficulty, 1 AS marks, 'Which condition increases the rate of diffusion?' AS question_text, 'Lower temperature' AS option_a, 'Higher temperature' AS option_b, 'No movement' AS option_c, 'Sealed solid only' AS option_d, 'B' AS correct_option, 'Warmer particles move faster, so diffusion speeds up.' AS explanation
    UNION ALL
    SELECT 9 AS class_no, 'science' AS subject_slug, 'Matter Around Us' AS topic_name, 'MEDIUM' AS difficulty, 1 AS marks, 'Latent heat of vaporisation is the heat needed to?' AS question_text, 'Change solid to liquid' AS option_a, 'Change liquid to gas without temperature change' AS option_b, 'Cool a gas' AS option_c, 'Melt ice only' AS option_d, 'B' AS correct_option, 'It converts liquid to vapour at constant temperature.' AS explanation
    UNION ALL
    SELECT 9 AS class_no, 'science' AS subject_slug, 'Matter Around Us' AS topic_name, 'MEDIUM' AS difficulty, 1 AS marks, 'Which has maximum intermolecular space?' AS question_text, 'Solid' AS option_a, 'Liquid' AS option_b, 'Gas' AS option_c, 'Crystal' AS option_d, 'C' AS correct_option, 'Gases have the most space between particles.' AS explanation
    UNION ALL
    SELECT 9 AS class_no, 'science' AS subject_slug, 'Matter Around Us' AS topic_name, 'MEDIUM' AS difficulty, 1 AS marks, 'On converting 25°C to Kelvin, we get?' AS question_text, '273 K' AS option_a, '298 K' AS option_b, '173 K' AS option_c, '25 K' AS option_d, 'B' AS correct_option, '25 + 273 = 298 K.' AS explanation
    UNION ALL
    SELECT 9 AS class_no, 'science' AS subject_slug, 'Matter Around Us' AS topic_name, 'MEDIUM' AS difficulty, 1 AS marks, 'Evaporation causes cooling because?' AS question_text, 'It adds heat' AS option_a, 'Fast molecules escape, lowering average energy' AS option_b, 'It creates cold air' AS option_c, 'Water becomes ice' AS option_d, 'B' AS correct_option, 'High-energy molecules escape, so liquid cools.' AS explanation
    UNION ALL
    SELECT 9 AS class_no, 'english' AS subject_slug, 'Grammar Pro' AS topic_name, 'MEDIUM' AS difficulty, 1 AS marks, 'Choose the correct sentence.' AS question_text, 'The data is reliable.' AS option_a, 'The data are reliable.' AS option_b, 'Datas are reliable.' AS option_c, 'The data were being reliable.' AS option_d, 'A' AS correct_option, 'Data (as a mass) takes singular ''is''.' AS explanation
    UNION ALL
    SELECT 9 AS class_no, 'english' AS subject_slug, 'Grammar Pro' AS topic_name, 'MEDIUM' AS difficulty, 1 AS marks, 'Which phrasal verb means ''tolerate''?' AS question_text, 'Put up with' AS option_a, 'Put off' AS option_b, 'Put down' AS option_c, 'Put aside' AS option_d, 'A' AS correct_option, 'Put up with means tolerate.' AS explanation
    UNION ALL
    SELECT 9 AS class_no, 'english' AS subject_slug, 'Grammar Pro' AS topic_name, 'MEDIUM' AS difficulty, 1 AS marks, 'Identify the verb form: ''Having finished, he left.''' AS question_text, 'Participle phrase' AS option_a, 'Gerund' AS option_b, 'Infinitive' AS option_c, 'Finite main verb' AS option_d, 'A' AS correct_option, '''Having finished'' is a participial phrase.' AS explanation
    UNION ALL
    SELECT 9 AS class_no, 'english' AS subject_slug, 'Grammar Pro' AS topic_name, 'MEDIUM' AS difficulty, 1 AS marks, 'Which sentence is interrogative in form but a request?' AS question_text, 'Where is the station?' AS option_a, 'Could you please open the window?' AS option_b, 'Open the window.' AS option_c, 'He asked where the station was.' AS option_d, 'B' AS correct_option, 'Could you please... is a polite request.' AS explanation
    UNION ALL
    SELECT 9 AS class_no, 'english' AS subject_slug, 'Grammar Pro' AS topic_name, 'MEDIUM' AS difficulty, 1 AS marks, 'Choose the word closest in meaning to ''candid''.' AS question_text, 'Frank' AS option_a, 'Secretive' AS option_b, 'Proud' AS option_c, 'Clever' AS option_d, 'A' AS correct_option, 'Candid means frank and honest.' AS explanation
    UNION ALL
    SELECT 10 AS class_no, 'mathematics' AS subject_slug, 'Trigonometry Basics' AS topic_name, 'MEDIUM' AS difficulty, 2 AS marks, 'In a right triangle, sin θ = ?' AS question_text, 'Adjacent/Hypotenuse' AS option_a, 'Opposite/Hypotenuse' AS option_b, 'Opposite/Adjacent' AS option_c, 'Hypotenuse/Opposite' AS option_d, 'B' AS correct_option, 'Sine is opposite over hypotenuse.' AS explanation
    UNION ALL
    SELECT 10 AS class_no, 'mathematics' AS subject_slug, 'Trigonometry Basics' AS topic_name, 'MEDIUM' AS difficulty, 2 AS marks, 'The value of sin 30° is?' AS question_text, '1/2' AS option_a, '√3/2' AS option_b, '1' AS option_c, '1/√2' AS option_d, 'A' AS correct_option, 'sin 30° = 1/2.' AS explanation
    UNION ALL
    SELECT 10 AS class_no, 'mathematics' AS subject_slug, 'Trigonometry Basics' AS topic_name, 'MEDIUM' AS difficulty, 2 AS marks, 'If tan θ = 3/4, then sin θ is?' AS question_text, '3/5' AS option_a, '4/5' AS option_b, '3/4' AS option_c, '5/3' AS option_d, 'A' AS correct_option, '3-4-5 triangle: sin = 3/5.' AS explanation
    UNION ALL
    SELECT 10 AS class_no, 'mathematics' AS subject_slug, 'Trigonometry Basics' AS topic_name, 'MEDIUM' AS difficulty, 2 AS marks, '√(1 - cos²θ) simplifies to?' AS question_text, 'cos θ' AS option_a, 'sin θ' AS option_b, '1' AS option_c, 'tan θ' AS option_d, 'B' AS correct_option, 'sin²θ + cos²θ = 1, so root is sin θ.' AS explanation
    UNION ALL
    SELECT 10 AS class_no, 'mathematics' AS subject_slug, 'Trigonometry Basics' AS topic_name, 'MEDIUM' AS difficulty, 2 AS marks, 'The value of cos 60° is?' AS question_text, '1/2' AS option_a, '√3/2' AS option_b, '0' AS option_c, '1' AS option_d, 'A' AS correct_option, 'cos 60° = 1/2.' AS explanation
    UNION ALL
    SELECT 10 AS class_no, 'english' AS subject_slug, 'Literature and Reading' AS topic_name, 'MEDIUM' AS difficulty, 1 AS marks, 'Who wrote the play ''Julius Caesar''?' AS question_text, 'Charles Dickens' AS option_a, 'William Shakespeare' AS option_b, 'Jane Austen' AS option_c, 'Mark Twain' AS option_d, 'B' AS correct_option, 'Shakespeare wrote Julius Caesar.' AS explanation
    UNION ALL
    SELECT 10 AS class_no, 'english' AS subject_slug, 'Literature and Reading' AS topic_name, 'MEDIUM' AS difficulty, 1 AS marks, 'In poetry, a comparison using ''like'' or ''as'' is a?' AS question_text, 'Metaphor' AS option_a, 'Simile' AS option_b, 'Alliteration' AS option_c, 'Personification' AS option_d, 'B' AS correct_option, 'Simile compares with like/as.' AS explanation
    UNION ALL
    SELECT 10 AS class_no, 'english' AS subject_slug, 'Literature and Reading' AS topic_name, 'MEDIUM' AS difficulty, 1 AS marks, 'Which is the theme of a story?' AS question_text, 'Its title' AS option_a, 'Its central message' AS option_b, 'Its page count' AS option_c, 'Its author' AS option_d, 'B' AS correct_option, 'Theme is the central message.' AS explanation
    UNION ALL
    SELECT 10 AS class_no, 'english' AS subject_slug, 'Literature and Reading' AS topic_name, 'MEDIUM' AS difficulty, 1 AS marks, 'A word that sounds the same but differs in meaning is a?' AS question_text, 'Synonym' AS option_a, 'Homonym' AS option_b, 'Antonym' AS option_c, 'Prefix' AS option_d, 'B' AS correct_option, 'Homonyms sound alike with different meanings.' AS explanation
    UNION ALL
    SELECT 10 AS class_no, 'english' AS subject_slug, 'Literature and Reading' AS topic_name, 'MEDIUM' AS difficulty, 1 AS marks, 'Choose the correct indirect speech: She said, ''I will come tomorrow.''' AS question_text, 'She said that she will come tomorrow.' AS option_a, 'She said that she would come the next day.' AS option_b, 'She says she will come tomorrow.' AS option_c, 'She said I will come tomorrow.' AS option_d, 'B' AS correct_option, 'Two changes: will→would, tomorrow→next day.' AS explanation
    UNION ALL
    SELECT 10 AS class_no, 'social-science' AS subject_slug, 'Nationalism in India' AS topic_name, 'MEDIUM' AS difficulty, 1 AS marks, 'The Non-Cooperation Movement was launched in?' AS question_text, '1919' AS option_a, '1920' AS option_b, '1930' AS option_c, '1942' AS option_d, 'B' AS correct_option, 'Gandhiji launched it in 1920.' AS explanation
    UNION ALL
    SELECT 10 AS class_no, 'social-science' AS subject_slug, 'Nationalism in India' AS topic_name, 'MEDIUM' AS difficulty, 1 AS marks, 'Who wrote ''Hind Swaraj''?' AS question_text, 'Jawaharlal Nehru' AS option_a, 'Mahatma Gandhi' AS option_b, 'Bal Gangadhar Tilak' AS option_c, 'Subhas Chandra Bose' AS option_d, 'B' AS correct_option, 'Gandhiji wrote Hind Swaraj in 1909.' AS explanation
    UNION ALL
    SELECT 10 AS class_no, 'social-science' AS subject_slug, 'Nationalism in India' AS topic_name, 'MEDIUM' AS difficulty, 1 AS marks, 'The Jallianwala Bagh incident took place in?' AS question_text, 'Amritsar' AS option_a, 'Delhi' AS option_b, 'Kanpur' AS option_c, 'Lahore' AS option_d, 'A' AS correct_option, 'It happened in Amritsar in 1919.' AS explanation
    UNION ALL
    SELECT 10 AS class_no, 'social-science' AS subject_slug, 'Nationalism in India' AS topic_name, 'MEDIUM' AS difficulty, 1 AS marks, 'Which Act was passed in 1935 giving provincial autonomy?' AS question_text, 'Government of India Act' AS option_a, 'Rowlatt Act' AS option_b, 'Charter Act' AS option_c, 'Regulating Act' AS option_d, 'A' AS correct_option, 'Government of India Act, 1935.' AS explanation
    UNION ALL
    SELECT 10 AS class_no, 'social-science' AS subject_slug, 'Nationalism in India' AS topic_name, 'MEDIUM' AS difficulty, 1 AS marks, 'The Simon Commission was boycotted because?' AS question_text, 'It had Indian members' AS option_a, 'It had no Indian member' AS option_b, 'It visited villages' AS option_c, 'It praised Indians' AS option_d, 'B' AS correct_option, 'All members were British, so Indians boycotted it.' AS explanation
    UNION ALL
    SELECT 11 AS class_no, 'mathematics' AS subject_slug, 'Sets and Functions' AS topic_name, 'HARD' AS difficulty, 2 AS marks, 'If A = {1,2,3} and B = {3,4}, A ∩ B is?' AS question_text, '{1,2,3,4}' AS option_a, '{3}' AS option_b, '{1,2}' AS option_c, '{4}' AS option_d, 'B' AS correct_option, 'Common element is 3.' AS explanation
    UNION ALL
    SELECT 11 AS class_no, 'mathematics' AS subject_slug, 'Sets and Functions' AS topic_name, 'HARD' AS difficulty, 2 AS marks, 'The domain of f(x) = 1/(x-2) excludes?' AS question_text, '2' AS option_a, '0' AS option_b, '-2' AS option_c, 'All reals' AS option_d, 'A' AS correct_option, 'Division by zero at x = 2 is excluded.' AS explanation
    UNION ALL
    SELECT 11 AS class_no, 'mathematics' AS subject_slug, 'Sets and Functions' AS topic_name, 'HARD' AS difficulty, 2 AS marks, 'f(x) = x² is an?' AS question_text, 'Odd function' AS option_a, 'Even function' AS option_b, 'Neither' AS option_c, 'Periodic only' AS option_d, 'B' AS correct_option, 'f(-x) = f(x), so it is even.' AS explanation
    UNION ALL
    SELECT 11 AS class_no, 'mathematics' AS subject_slug, 'Sets and Functions' AS topic_name, 'HARD' AS difficulty, 2 AS marks, 'Number of subsets of a 4-element set is?' AS question_text, '8' AS option_a, '12' AS option_b, '16' AS option_c, '4' AS option_d, 'C' AS correct_option, '2^4 = 16 subsets.' AS explanation
    UNION ALL
    SELECT 11 AS class_no, 'mathematics' AS subject_slug, 'Sets and Functions' AS topic_name, 'HARD' AS difficulty, 2 AS marks, 'If f(x) = 2x + 1, f(f(2)) is?' AS question_text, '9' AS option_a, '11' AS option_b, '13' AS option_c, '7' AS option_d, 'B' AS correct_option, 'f(2)=5, f(5)=11.' AS explanation
    UNION ALL
    SELECT 11 AS class_no, 'chemistry' AS subject_slug, 'Mole Concept' AS topic_name, 'HARD' AS difficulty, 2 AS marks, 'One mole of any substance contains how many particles?' AS question_text, '6.022 × 10²²' AS option_a, '6.022 × 10²³' AS option_b, '3.011 × 10²³' AS option_c, '1 × 10²³' AS option_d, 'B' AS correct_option, 'Avogadro constant is 6.022 × 10²³.' AS explanation
    UNION ALL
    SELECT 11 AS class_no, 'chemistry' AS subject_slug, 'Mole Concept' AS topic_name, 'HARD' AS difficulty, 2 AS marks, 'Molar mass of CO₂ is?' AS question_text, '28 g/mol' AS option_a, '44 g/mol' AS option_b, '12 g/mol' AS option_c, '32 g/mol' AS option_d, 'B' AS correct_option, '12 + 2(16) = 44 g/mol.' AS explanation
    UNION ALL
    SELECT 11 AS class_no, 'chemistry' AS subject_slug, 'Mole Concept' AS topic_name, 'HARD' AS difficulty, 2 AS marks, 'How many moles are in 18 g of water?' AS question_text, '2' AS option_a, '1' AS option_b, '0.5' AS option_c, '18' AS option_d, 'B' AS correct_option, '18 g / 18 g/mol = 1 mole.' AS explanation
    UNION ALL
    SELECT 11 AS class_no, 'chemistry' AS subject_slug, 'Mole Concept' AS topic_name, 'HARD' AS difficulty, 2 AS marks, 'Empirical formula of glucose (C₆H₁₂O₆) is?' AS question_text, 'C₆H₁₂O₆' AS option_a, 'CH₂O' AS option_b, 'CHO' AS option_c, 'C₃H₆O₃' AS option_d, 'B' AS correct_option, 'Divide by 6: CH₂O.' AS explanation
    UNION ALL
    SELECT 11 AS class_no, 'chemistry' AS subject_slug, 'Mole Concept' AS topic_name, 'HARD' AS difficulty, 2 AS marks, 'At STP, one mole of an ideal gas occupies?' AS question_text, '22.4 L' AS option_a, '24 L' AS option_b, '1 L' AS option_c, '44.8 L' AS option_d, 'A' AS correct_option, 'Molar volume at STP is 22.4 litres.' AS explanation
    UNION ALL
    SELECT 12 AS class_no, 'chemistry' AS subject_slug, 'Electrochemistry' AS topic_name, 'HARD' AS difficulty, 2 AS marks, 'The standard hydrogen electrode (SHE) potential is taken as?' AS question_text, '1.00 V' AS option_a, '0.00 V' AS option_b, '-0.44 V' AS option_c, '0.34 V' AS option_d, 'B' AS correct_option, 'SHE is defined as 0.00 V.' AS explanation
    UNION ALL
    SELECT 12 AS class_no, 'chemistry' AS subject_slug, 'Electrochemistry' AS topic_name, 'HARD' AS difficulty, 2 AS marks, 'In a galvanic cell, oxidation occurs at?' AS question_text, 'Cathode' AS option_a, 'Anode' AS option_b, 'Salt bridge' AS option_c, 'External wire' AS option_d, 'B' AS correct_option, 'Oxidation happens at the anode.' AS explanation
    UNION ALL
    SELECT 12 AS class_no, 'chemistry' AS subject_slug, 'Electrochemistry' AS topic_name, 'HARD' AS difficulty, 2 AS marks, 'Faraday''s first law relates deposited mass to?' AS question_text, 'Charge passed' AS option_a, 'Temperature' AS option_b, 'Pressure' AS option_c, 'Time only' AS option_d, 'A' AS correct_option, 'Mass deposited is proportional to charge.' AS explanation
    UNION ALL
    SELECT 12 AS class_no, 'chemistry' AS subject_slug, 'Electrochemistry' AS topic_name, 'HARD' AS difficulty, 2 AS marks, 'Kohlrausch''s law helps find molar conductivity at?' AS question_text, 'High concentration' AS option_a, 'Infinite dilution' AS option_b, 'Zero current' AS option_c, 'Only gases' AS option_d, 'B' AS correct_option, 'Infinite dilution values can be summed.' AS explanation
    UNION ALL
    SELECT 12 AS class_no, 'chemistry' AS subject_slug, 'Electrochemistry' AS topic_name, 'HARD' AS difficulty, 2 AS marks, 'The cell reaction is spontaneous when E°cell is?' AS question_text, 'Negative' AS option_a, 'Zero' AS option_b, 'Positive' AS option_c, 'Infinite' AS option_d, 'C' AS correct_option, 'Positive E°cell means spontaneous.' AS explanation
    UNION ALL
    SELECT 12 AS class_no, 'mathematics' AS subject_slug, 'Determinants and Calculus' AS topic_name, 'HARD' AS difficulty, 2 AS marks, 'If |A| = 0, the matrix A is?' AS question_text, 'Invertible' AS option_a, 'Singular' AS option_b, 'Identity' AS option_c, 'Orthogonal' AS option_d, 'B' AS correct_option, 'Zero determinant means singular.' AS explanation
    UNION ALL
    SELECT 12 AS class_no, 'mathematics' AS subject_slug, 'Determinants and Calculus' AS topic_name, 'HARD' AS difficulty, 2 AS marks, 'Derivative of sin(x²) is?' AS question_text, '2x cos(x²)' AS option_a, 'cos(x²)' AS option_b, '2x sin(x²)' AS option_c, '-cos(x²)' AS option_d, 'A' AS correct_option, 'Chain rule gives 2x cos(x²).' AS explanation
    UNION ALL
    SELECT 12 AS class_no, 'mathematics' AS subject_slug, 'Determinants and Calculus' AS topic_name, 'HARD' AS difficulty, 2 AS marks, '∫₀¹ x dx equals?' AS question_text, '1' AS option_a, '1/2' AS option_b, '0' AS option_c, '2' AS option_d, 'B' AS correct_option, '∫x dx = x²/2, evaluated 0 to 1 gives 1/2.' AS explanation
    UNION ALL
    SELECT 12 AS class_no, 'mathematics' AS subject_slug, 'Determinants and Calculus' AS topic_name, 'HARD' AS difficulty, 2 AS marks, 'A function continuous at x = a must satisfy?' AS question_text, 'f(a) defined, limit exists, both equal' AS option_a, 'Only f(a) defined' AS option_b, 'Only limit exists' AS option_c, 'Derivative exists' AS option_d, 'A' AS correct_option, 'All three conditions are needed.' AS explanation
    UNION ALL
    SELECT 12 AS class_no, 'mathematics' AS subject_slug, 'Determinants and Calculus' AS topic_name, 'HARD' AS difficulty, 2 AS marks, 'Order of matrix [[1,2],[3,4]] times determinant value is?' AS question_text, '-2' AS option_a, '2' AS option_b, '10' AS option_c, '-10' AS option_d, 'A' AS correct_option, '(1)(4) - (2)(3) = -2.' AS explanation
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
    SELECT 'Class 1 My Green World' AS title, 'Look around you and choose the best answer.' AS instructions, 1 AS class_no, 'environmental-studies' AS subject_slug, NULL AS duration_minutes, 5 AS max_attempts, 50 AS pass_percent, 0 AS negative_marking, 0 AS shuffle_questions, 0 AS shuffle_options
    UNION ALL
    SELECT 'Class 1 Hindi Akshar' AS title, 'सही विकल्प चुनो।' AS instructions, 1 AS class_no, 'hindi' AS subject_slug, NULL AS duration_minutes, 5 AS max_attempts, 50 AS pass_percent, 0 AS negative_marking, 0 AS shuffle_questions, 0 AS shuffle_options
    UNION ALL
    SELECT 'Class 2 English Words' AS title, 'Read each word carefully and choose the best answer.' AS instructions, 2 AS class_no, 'english' AS subject_slug, NULL AS duration_minutes, 3 AS max_attempts, 50 AS pass_percent, 0 AS negative_marking, 0 AS shuffle_questions, 0 AS shuffle_options
    UNION ALL
    SELECT 'Class 2 Maths Basics' AS title, 'Count, add and choose the right number.' AS instructions, 2 AS class_no, 'mathematics' AS subject_slug, NULL AS duration_minutes, 3 AS max_attempts, 50 AS pass_percent, 0 AS negative_marking, 0 AS shuffle_questions, 0 AS shuffle_options
    UNION ALL
    SELECT 'Class 2 Plants and Animals' AS title, 'Think about the living things around you.' AS instructions, 2 AS class_no, 'environmental-studies' AS subject_slug, NULL AS duration_minutes, 3 AS max_attempts, 50 AS pass_percent, 0 AS negative_marking, 0 AS shuffle_questions, 0 AS shuffle_options
    UNION ALL
    SELECT 'Class 3 Hindi Path' AS title, 'सही उत्तर चुनो। शब्दों को ध्यान से पढ़ो।' AS instructions, 3 AS class_no, 'hindi' AS subject_slug, NULL AS duration_minutes, 3 AS max_attempts, 50 AS pass_percent, 0 AS negative_marking, 0 AS shuffle_questions, 0 AS shuffle_options
    UNION ALL
    SELECT 'Class 4 English Grammar Fun' AS title, 'Choose the best word or sentence.' AS instructions, 4 AS class_no, 'english' AS subject_slug, 10 AS duration_minutes, 3 AS max_attempts, 50 AS pass_percent, 0 AS negative_marking, 0 AS shuffle_questions, 0 AS shuffle_options
    UNION ALL
    SELECT 'Class 4 Maths Masters' AS title, 'Solve each sum, then choose your answer.' AS instructions, 4 AS class_no, 'mathematics' AS subject_slug, 15 AS duration_minutes, 3 AS max_attempts, 50 AS pass_percent, 0 AS negative_marking, 0 AS shuffle_questions, 0 AS shuffle_options
    UNION ALL
    SELECT 'Class 4 Food and Health' AS title, 'Healthy habits make strong bodies.' AS instructions, 4 AS class_no, 'environmental-studies' AS subject_slug, 10 AS duration_minutes, 3 AS max_attempts, 50 AS pass_percent, 0 AS negative_marking, 0 AS shuffle_questions, 0 AS shuffle_options
    UNION ALL
    SELECT 'Class 5 English Reader' AS title, 'Read carefully and answer.' AS instructions, 5 AS class_no, 'english' AS subject_slug, 15 AS duration_minutes, 2 AS max_attempts, 50 AS pass_percent, 0 AS negative_marking, 0 AS shuffle_questions, 0 AS shuffle_options
    UNION ALL
    SELECT 'Class 5 Fraction Explorer' AS title, 'Think in parts and wholes.' AS instructions, 5 AS class_no, 'mathematics' AS subject_slug, 15 AS duration_minutes, 2 AS max_attempts, 50 AS pass_percent, 0 AS negative_marking, 0 AS shuffle_questions, 0 AS shuffle_options
    UNION ALL
    SELECT 'Class 5 Hindi Vyakaran' AS title, 'व्याकरण के नियम याद करो और उत्तर दो।' AS instructions, 5 AS class_no, 'hindi' AS subject_slug, 15 AS duration_minutes, 2 AS max_attempts, 50 AS pass_percent, 0 AS negative_marking, 0 AS shuffle_questions, 0 AS shuffle_options
    UNION ALL
    SELECT 'Class 6 Integers Intro' AS title, 'Below zero and above zero — meet the integers.' AS instructions, 6 AS class_no, 'mathematics' AS subject_slug, 20 AS duration_minutes, 2 AS max_attempts, 40 AS pass_percent, 0 AS negative_marking, 1 AS shuffle_questions, 0 AS shuffle_options
    UNION ALL
    SELECT 'Class 6 Plant Basics' AS title, 'Plants feed the world — check what you know.' AS instructions, 6 AS class_no, 'science' AS subject_slug, 15 AS duration_minutes, 2 AS max_attempts, 40 AS pass_percent, 0 AS negative_marking, 1 AS shuffle_questions, 0 AS shuffle_options
    UNION ALL
    SELECT 'Class 6 English Voyage' AS title, 'Grammar, vocabulary and careful reading.' AS instructions, 6 AS class_no, 'english' AS subject_slug, 20 AS duration_minutes, 2 AS max_attempts, 40 AS pass_percent, 0 AS negative_marking, 1 AS shuffle_questions, 0 AS shuffle_options
    UNION ALL
    SELECT 'Class 7 English Skills' AS title, 'Words in context and sentence sense.' AS instructions, 7 AS class_no, 'english' AS subject_slug, 15 AS duration_minutes, 2 AS max_attempts, 40 AS pass_percent, 0 AS negative_marking, 1 AS shuffle_questions, 0 AS shuffle_options
    UNION ALL
    SELECT 'Class 7 Plant Nutrition' AS title, 'How plants cook their own food.' AS instructions, 7 AS class_no, 'science' AS subject_slug, 15 AS duration_minutes, 2 AS max_attempts, 40 AS pass_percent, 0 AS negative_marking, 1 AS shuffle_questions, 0 AS shuffle_options
    UNION ALL
    SELECT 'Class 8 Algebra Expressions' AS title, 'Letters, brackets and neat simplification.' AS instructions, 8 AS class_no, 'mathematics' AS subject_slug, 20 AS duration_minutes, 2 AS max_attempts, 40 AS pass_percent, 0 AS negative_marking, 1 AS shuffle_questions, 0 AS shuffle_options
    UNION ALL
    SELECT 'Class 8 English Edge' AS title, 'Tricky grammar, neat answers.' AS instructions, 8 AS class_no, 'english' AS subject_slug, 20 AS duration_minutes, 2 AS max_attempts, 40 AS pass_percent, 0 AS negative_marking, 1 AS shuffle_questions, 0 AS shuffle_options
    UNION ALL
    SELECT 'Class 9 Number Systems' AS title, 'Reals, rationals and roots.' AS instructions, 9 AS class_no, 'mathematics' AS subject_slug, 25 AS duration_minutes, 2 AS max_attempts, 40 AS pass_percent, 0 AS negative_marking, 1 AS shuffle_questions, 1 AS shuffle_options
    UNION ALL
    SELECT 'Class 9 Matter Around Us' AS title, 'States of matter and particles.' AS instructions, 9 AS class_no, 'science' AS subject_slug, 20 AS duration_minutes, 2 AS max_attempts, 40 AS pass_percent, 0 AS negative_marking, 1 AS shuffle_questions, 1 AS shuffle_options
    UNION ALL
    SELECT 'Class 9 English Grammar Pro' AS title, 'Board-pattern grammar and usage.' AS instructions, 9 AS class_no, 'english' AS subject_slug, 25 AS duration_minutes, 2 AS max_attempts, 40 AS pass_percent, 0 AS negative_marking, 1 AS shuffle_questions, 1 AS shuffle_options
    UNION ALL
    SELECT 'Class 10 Trigonometry Basics' AS title, 'Sides, ratios and standard angles.' AS instructions, 10 AS class_no, 'mathematics' AS subject_slug, 25 AS duration_minutes, 2 AS max_attempts, 40 AS pass_percent, 0 AS negative_marking, 1 AS shuffle_questions, 1 AS shuffle_options
    UNION ALL
    SELECT 'Class 10 English Literature' AS title, 'Texts, authors and comprehension habits.' AS instructions, 10 AS class_no, 'english' AS subject_slug, 25 AS duration_minutes, 2 AS max_attempts, 40 AS pass_percent, 0 AS negative_marking, 1 AS shuffle_questions, 1 AS shuffle_options
    UNION ALL
    SELECT 'Class 10 Nationalism and Freedom' AS title, 'India before independence — key events.' AS instructions, 10 AS class_no, 'social-science' AS subject_slug, 20 AS duration_minutes, 2 AS max_attempts, 40 AS pass_percent, 0 AS negative_marking, 1 AS shuffle_questions, 0 AS shuffle_options
    UNION ALL
    SELECT 'Class 11 Sets and Functions' AS title, 'Foundations of higher mathematics.' AS instructions, 11 AS class_no, 'mathematics' AS subject_slug, 30 AS duration_minutes, 1 AS max_attempts, 40 AS pass_percent, 0 AS negative_marking, 1 AS shuffle_questions, 1 AS shuffle_options
    UNION ALL
    SELECT 'Class 11 Mole Concept' AS title, 'Counting particles by the mole.' AS instructions, 11 AS class_no, 'chemistry' AS subject_slug, 25 AS duration_minutes, 1 AS max_attempts, 40 AS pass_percent, 0 AS negative_marking, 1 AS shuffle_questions, 1 AS shuffle_options
    UNION ALL
    SELECT 'Class 12 Electrochemistry' AS title, 'Cells, potentials and electrolysis.' AS instructions, 12 AS class_no, 'chemistry' AS subject_slug, 25 AS duration_minutes, 1 AS max_attempts, 40 AS pass_percent, 0 AS negative_marking, 1 AS shuffle_questions, 1 AS shuffle_options
    UNION ALL
    SELECT 'Class 12 Calculus Check' AS title, 'Determinants, continuity and integrals.' AS instructions, 12 AS class_no, 'mathematics' AS subject_slug, 30 AS duration_minutes, 1 AS max_attempts, 40 AS pass_percent, 0 AS negative_marking, 1 AS shuffle_questions, 1 AS shuffle_options
) sample
JOIN grades g ON g.class_no = sample.class_no
JOIN subjects s ON s.slug = sample.subject_slug
WHERE NOT EXISTS (SELECT 1 FROM exams e WHERE e.title = sample.title);

INSERT IGNORE INTO exam_questions (exam_id, question_id, position_no, marks)
SELECT e.id, q.id, ROW_NUMBER() OVER (PARTITION BY e.id ORDER BY q.id), q.marks
FROM exams e
JOIN questions q ON q.grade_id = e.grade_id AND q.subject_id = e.subject_id AND q.status = 'PUBLISHED'
WHERE e.title IN ('Class 1 My Green World','Class 1 Hindi Akshar','Class 2 English Words','Class 2 Maths Basics','Class 2 Plants and Animals','Class 3 Hindi Path','Class 4 English Grammar Fun','Class 4 Maths Masters','Class 4 Food and Health','Class 5 English Reader','Class 5 Fraction Explorer','Class 5 Hindi Vyakaran','Class 6 Integers Intro','Class 6 Plant Basics','Class 6 English Voyage','Class 7 English Skills','Class 7 Plant Nutrition','Class 8 Algebra Expressions','Class 8 English Edge','Class 9 Number Systems','Class 9 Matter Around Us','Class 9 English Grammar Pro','Class 10 Trigonometry Basics','Class 10 English Literature','Class 10 Nationalism and Freedom','Class 11 Sets and Functions','Class 11 Mole Concept','Class 12 Electrochemistry','Class 12 Calculus Check')
  AND q.question_text IN ('Which of these is a fruit we can eat?','Which animal says ''moo''?','Which part of a plant grows underground?','Which bird cannot fly?','Which sense helps us smell flowers?','''अ'' से कौन सा शब्द शुरू होता है?','''क'' से कौन सा शब्द बनता है?','सूरज को और किस नाम से कहते हैं?','मछली कहाँ रहती है?','''ब'' से शुरू होने वाला शब्द कौन सा है?','Which word means the opposite of ''big''?','Choose the plural of ''box''.','Which word rhymes with ''cat''?','Pick the correct sentence.','Which is a naming word (noun)?','What is 45 + 30?','Which number comes just before 100?','How many sides does a triangle have?','What is 8 - 3?','Which shape is round like a ball?','Which of these is a living thing?','Which animal gives us milk?','What do plants need to grow?','Which helps keep our surroundings clean?','Which part helps a bird to fly?','''विद्यालय'' का अर्थ है?','''बड़ा'' का विलोम शब्द है?','कौन सा शब्द संज्ञा है?','''सूरज'' का पर्यायवाची है?','सही वर्तनी कौन सी है?','Which word is the synonym of ''happy''?','Choose the correct sentence.','Which article fits: ''___ apple''?','What is the past tense of ''go''?','Which word is a pronoun?','What is 236 + 145?','What is 9 × 7?','Half of 60 is?','Which is the largest 3-digit number?','What is 1000 - 250?','Which food gives us instant energy?','Which vitamin do we get from sunlight?','Which meal is the most important of the day?','How many hours of sleep should a child take?','Which habit keeps teeth strong?','Which word is an antonym of ''ancient''?','Choose the passive-friendly correct form: ''The letter ___ written by her.''','Which sentence uses the future tense?','What does the idiom ''break the ice'' mean?','Which is a collective noun?','What is 2/3 + 1/3?','Which fraction is the largest?','What is 3/4 of 24?','Convert 7/10 into a percentage.','Which of these is an improper fraction?','''खिलाड़ी'' शब्द में कौन सी संज्ञा है?','''वह बहुत अच्छा खेलता है'' — ''बहुत'' क्या है?','''राम ने खाना खाया'' में क्रिया है?','''उजाला'' का विलोम है?','''मेरा विद्यालय बहुत बड़ा है'' — ''मेरा'' कौन सा सर्वनाम है?','Which integer is greater: -3 or -7?','What is (-5) + 8?','The sum of two negative integers is always?','Which number is neither positive nor negative?','What is 12 - (-4)?','Which pigment traps sunlight in leaves?','The process by which plants make food is called?','Which plant part absorbs water and minerals?','Stomata are tiny pores mainly found on?','Which of these is a non-flowering plant?','Which sentence is in the present perfect tense?','Choose the superlative degree of ''good''.','Which word means ''very large''?','Pick the correct question tag: ''He can swim, ___?''','Which is a compound sentence?','The word ''transparent'' most nearly means?','Which sentence has the correct adverb?','Choose the synonym of ''scarce''.','Which is the reported form of: He said, ''I am busy.''','Identify the adjective: ''The brave soldier marched.''','The raw materials for photosynthesis are?','Photosynthesis releases which gas?','Which cell organelle does photosynthesis?','Leaf veins carry the prepared food in the form of?','The green pigment in leaves is?','Simplify: 5x + 3x - 2x','The coefficient of x in 7xy is?','Factorise: x² - 9','If a = 3, value of 2a² + 1 is?','Which is a monomial?','Choose the correct sentence.','Which is the comparative form of ''far''?','Pick the word spelled correctly.','''Unless you hurry, you will miss the bus'' — ''unless'' introduces a?','Which voice is correct? ''The work was completed by the team.''','Which of these is an irrational number?','The decimal expansion of 1/3 is?','√3 × √3 equals?','Which lies between 2 and 3?','Rationalising factor of 1/√5 is?','Which condition increases the rate of diffusion?','Latent heat of vaporisation is the heat needed to?','Which has maximum intermolecular space?','On converting 25°C to Kelvin, we get?','Evaporation causes cooling because?','Choose the correct sentence.','Which phrasal verb means ''tolerate''?','Identify the verb form: ''Having finished, he left.''','Which sentence is interrogative in form but a request?','Choose the word closest in meaning to ''candid''.','In a right triangle, sin θ = ?','The value of sin 30° is?','If tan θ = 3/4, then sin θ is?','√(1 - cos²θ) simplifies to?','The value of cos 60° is?','Who wrote the play ''Julius Caesar''?','In poetry, a comparison using ''like'' or ''as'' is a?','Which is the theme of a story?','A word that sounds the same but differs in meaning is a?','Choose the correct indirect speech: She said, ''I will come tomorrow.''','The Non-Cooperation Movement was launched in?','Who wrote ''Hind Swaraj''?','The Jallianwala Bagh incident took place in?','Which Act was passed in 1935 giving provincial autonomy?','The Simon Commission was boycotted because?','If A = {1,2,3} and B = {3,4}, A ∩ B is?','The domain of f(x) = 1/(x-2) excludes?','f(x) = x² is an?','Number of subsets of a 4-element set is?','If f(x) = 2x + 1, f(f(2)) is?','One mole of any substance contains how many particles?','Molar mass of CO₂ is?','How many moles are in 18 g of water?','Empirical formula of glucose (C₆H₁₂O₆) is?','At STP, one mole of an ideal gas occupies?','The standard hydrogen electrode (SHE) potential is taken as?','In a galvanic cell, oxidation occurs at?','Faraday''s first law relates deposited mass to?','Kohlrausch''s law helps find molar conductivity at?','The cell reaction is spontaneous when E°cell is?','If |A| = 0, the matrix A is?','Derivative of sin(x²) is?','∫₀¹ x dx equals?','A function continuous at x = a must satisfy?','Order of matrix [[1,2],[3,4]] times determinant value is?');
