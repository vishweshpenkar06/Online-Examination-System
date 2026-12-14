# Online Examination System - Project Documents

> Historical planning document. The shipped application has since expanded to grade-wise/subject-wise exams for Classes 1–12; see `README.md` for the current routes, schema, and setup.

Dec 14, 2026 · @Vishwesh

## Current shipped system (added after the original plan)

- **Product:** Classes 1–12 catalogue (Foundation 1–5, Middle 6–8, Secondary 9–10, Senior Secondary 11–12), admin-built subject papers, configurable rules (duration, attempts, pass %, negative marking, shuffling, result visibility, schedule windows).
- **Exam runtime:** start/instructions page, persistent DB-backed attempts with autosave/resume, question snapshot at start, server-side deadline/scoring, flag-for-review, and result reports with explanations/topic performance.
- **Admin:** dashboard, question bank (grade/subject/topic/difficulty/marks/explanation/status), exam builder, taxonomy (subjects/topics/grade mapping), users (class updates), results analytics + CSV export.
- **Data:** 11 tables in `db/schema.sql` — `grades`, `subjects`, `grade_subjects`, `topics`, `users`, `questions`, `exams`, `exam_questions`, `exam_sessions`, `results`, `result_answers`. Fresh installs use `db/schema.sql` + `db/seed.sql`; older databases use the one-time scripts in `db/migrate-*.sql` (in order, once each, after a backup).
- **Platform:** HikariCP pooling, paginated admin lists, transactional exam/attempt writes, login throttling + CSRF rotation on login, signed-in password change; still no email-based forgot-password delivery.
- **Ops:** `GET /health`, GitHub Actions CI with ephemeral MySQL, JaCoCo reporting, hardened `scripts/deploy.sh` (WAR backup, health check, rollback).
- **Seed content:** 12 grades, 14 subjects, 175 questions, 43 published exams (including the legacy Class 12 Java/OOP paper and a 29-paper demo pack giving every class at least three papers).

## 1. PRD: Product Requirements

ExamPortal is a web app where an admin manages grade-wise, subject-wise MCQ papers and students take an exam and see their score report immediately. It began as an Advanced Java mini project; the shipped system covers Classes 1–12 (see the current-system note above).

**Problem:** paper MCQ tests are slow to mark, and students wait for results.

**Users:** one admin (teacher) and many students.

### Core features

| # | Feature | Done when |
| --- | --- | --- |
| F1 | Admin login | Only a valid admin reaches admin pages |
| F2 | Manage questions | Admin adds, updates, deletes and lists questions |
| F3 | Student registration and login | A new student registers with a unique email and logs in |
| F4 | Take exam | Student answers MCQs with 4 options and submits once |
| F5 | Result calculation | The server calculates marks on submission |
| F6 | Result display | Student sees score and the correct answer for each question |
| F7 | Database | Students, questions and results persist in MySQL |
| F8 | Grade/subject catalogue | Students only see published papers for their class; admins manage grades, subjects, and topics |
| F9 | Exam builder | Admins compose papers with duration, attempts, pass mark, negative marking, shuffling, and result visibility |
| F10 | Attempts & reports | In-progress attempts autosave/resume; submitted snapshots drive score, explanations, and topic feedback |

### User stories

- As an admin, I want to fix a wrong question, so that later exams are correct.
- As a student, I want to register myself, so that my result is saved under my name.
- As a student, I want to review my answers, so that I learn from mistakes.

### Exam rules (current shipped behaviour)

- Exams are admin-built papers scoped to one grade + subject, composed from published questions for that pair.
- Marks, negative marking, duration, attempts, pass %, shuffling, result visibility, and schedule windows are configured per exam.
- An unanswered question scores 0; wrong answers deduct the exam's configured negative marking (overall score floored at 0).
- Attempt limits are enforced server-side; in-progress attempts persist in `exam_sessions` and can resume until their deadline.

### Nice to have at original planning time (now implemented)

Exam timer, random question order, subject-wise exams, and admin view of all results have since shipped. Still out of scope: subjective answers, media questions, payments, proctoring, and multi-school tenancy.

### Success measure

The full demo runs without errors: admin adds a question, a student registers, takes the exam and sees the correct score.

## 2. TRD: Technical Requirements

The app is a server-rendered Java web application in MVC style, packaged as one WAR file and run on Apache Tomcat.

| Layer | Choice |
| --- | --- |
| Language | Java 17 or newer |
| Web | Jakarta Servlets 6.0, JSP 3.1, JSTL 3.0 |
| Server | Apache Tomcat 10.1 |
| Database | MySQL 8.4 |
| Data access | JDBC with MySQL Connector/J + HikariCP pooling, no ORM |
| Frontend | HTML, custom CSS design system (base + pages), Bootstrap 5 (nav collapse), vanilla JS |
| Passwords | BCrypt (jBCrypt) |
| Build | Maven |

**Request path:** Browser → Filter (login, role, CSRF) → Servlet (controller) → Service → DAO → MySQL. The servlet then forwards to a JSP (view).

### Project structure

```text
online-exam/
  pom.xml
  db/schema.sql, seed.sql, migrate-*.sql (one-time, in order)
  src/main/java/com/exam/
    model/        User, Grade, Subject, Topic, Question, Exam, ExamSession, Result, ResultAnswer
    dao/          User, Taxonomy, Question, Exam, ExamSession, Result DAOs (pooled JDBC)
    service/      Auth, Taxonomy, Question, ExamAdmin, Exam, ExamSession services
    controller/   one servlet per route family (see README route table)
    filter/       SecurityHeadersFilter, AuthFilter, CsrfFilter
    util/         DBConnection (Hikari), PasswordUtil, ValidationUtil, SessionKeys, AppStartupListener
  src/main/webapp/
    assets/css/   base.css + pages.css (style.css kept as an import shim)
    assets/js/    theme-init, app, exam, question-editor, taxonomy, exam-builder
    assets/fonts/ self-hosted Inter/Fraunces (+ OFL licenses)
    WEB-INF/web.xml
    WEB-INF/views/   auth/, account/, admin/, student/, common/, error/
```

### Coding rules

- Use `jakarta.*` imports, never `javax.*`. Tomcat 10.1 will not run `javax` servlets.
- JSPs use JSTL and EL only, with no Java scriptlets and no SQL.
- Every query uses `PreparedStatement` inside try-with-resources.
- Read `DB_URL`, `DB_USER`, `DB_PASSWORD`, `ADMIN_EMAIL` and `ADMIN_PASSWORD` from environment variables.
- JSPs stay under `WEB-INF` so they cannot be opened directly.

## 3. App Flow: Pages and Navigation

One login page serves both roles and sends each user to their own dashboard.

&#91;embedded content: app flow\]

| URL | Method | Access | Purpose |
| --- | --- | --- | --- |
| `/` | GET | Public | Home with Login and Register |
| `/health` | GET | Public | Liveness/DB health check (`ok`) |
| `/register` | GET, POST | Public | Student sign-up (includes class) |
| `/login` | GET, POST | Public | Login for both roles |
| `/logout` | POST | Logged in | End the session |
| `/account/password` | GET, POST | Logged in | Change password |
| `/admin/dashboard` | GET | Admin | Question, student, and exam counts |
| `/admin/questions` | GET | Admin | Question list (grade/subject/status filters, paginated) |
| `/admin/questions/new` | GET, POST | Admin | Add a question |
| `/admin/questions/edit?id=` | GET, POST | Admin | Update a question |
| `/admin/questions/delete` | POST | Admin | Archive after confirmation |
| `/admin/exams` | GET | Admin | Exam paper list (paginated) |
| `/admin/exams/new` | GET, POST | Admin | Build an exam paper |
| `/admin/exams/edit?id=` | GET, POST | Admin | Edit rules/questions |
| `/admin/exams/delete` | POST | Admin | Archive after confirmation |
| `/admin/taxonomy` | GET, POST | Admin | Subjects, grade mapping, topics |
| `/admin/taxonomy-data` | GET | Admin | JSON for cascading selects |
| `/admin/results` | GET | Admin | Results analytics (+ `?export=csv`) |
| `/admin/users` | GET, POST | Admin | User list and student class updates |
| `/student/dashboard` | GET | Student | Class catalogue, resume, latest results |
| `/student/exam/start?examId=` | GET, POST | Student | Instructions page / start-or-resume attempt |
| `/student/exam` | GET | Student | Resume in-progress attempt or redirect to catalogue |
| `/student/exam/save` | POST | Student | Autosave answers/flags/current index |
| `/student/exam/submit` | POST | Student | Score and save attempt |
| `/student/result` | GET | Student | Own score report and answer review (per result mode) |

### Errors and edge cases

| Case | Behaviour |
| --- | --- |
| Wrong email or password | Show "Invalid email or password" |
| Email already registered | Show the error on the form, keep name and email |
| Page opened without login | Redirect to `/login` |
| Student opens an admin page | 403 page |
| Question bank is empty for a grade/subject | Show an empty catalogue state; admin must publish questions/papers first |
| Exam already attempted (limit reached) | Catalogue shows “View latest result”; start redirects to that result |
| Double submit | Attempt allocation happens inside the save transaction; unique `(exam_id, student_id, attempt_no)` plus max-attempt checks reject duplicates |
| Session expired during exam | In-progress attempt persists in `exam_sessions`; re-login and resume from the catalogue/start page (deadline still enforced) |
| Exam expired / out of window / wrong grade | Start and submit both re-validate server-side and redirect with a notice (`expired`, `noExam`, `wrongGrade`) |
| Hidden/score-only result mode | Result page shows only what the exam allows (no answer review) |
| Unknown page or server error | Friendly 404 or 500 page, no stack trace |

## 4. UI/UX Design Brief

The shipped look is a premium scholastic system: deep-green/ink surfaces, paper background, brass accent, serif display type, report-card hierarchy (title → lede → content), and quiet app screens. Bootstrap remains only for the responsive nav collapse; components are custom CSS.

| Element | Choice |
| --- | --- |
| Theme | Light paper `#EEF3EF` with white surfaces; dark theme via `[data-theme="dark"]` (deep green-black) |
| Primary colour | Deep green `#166534` (brass `#E7C36A` only on dark panels) |
| Correct / wrong | Teal/green vs danger red, always with text labels and icons |
| Text | Ink `#10201A`, muted `#4F6459` (AA-oriented on paper) |
| Font | Self-hosted Inter (UI) + Fraunces (display), OFL-licensed |
| Layout | Sticky header, admin sidebar shell, centred page-width container, mobile-first catalogues/tables |

### Screen layouts

- **Home:** hero with live sample question, subject chips, expectations, CTA panel.
- **Login/register:** split brand panel + form panel; register includes class select, password strength, per-field errors.
- **Admin dashboard:** stat cards (questions/students/exam papers), recently added questions, readiness checklist.
- **Question list/form:** filterable paginated table; editor with grade/subject/topic cascade and live student preview.
- **Exam builder:** rules form + searchable, reorderable question pool with selected count/total marks.
- **Student dashboard:** latest attempt hero, history, grade catalogue cards with attempts-left and Resume/Start.
- **Exam:** start/instructions page, then one-question wizard with progress, map, flag/clear, autosave, timer, review step, and confirm dialog.
- **Result:** score panel (marks + %), topic performance, filterable answer review with explanations, print stylesheet.

## 5. Backend Schema

Originally four tables covered the system. The current schema (`db/schema.sql`) has 11 tables: `grades`, `subjects`, `grade_subjects`, `topics`, `users`, `questions`, `exams`, `exam_questions`, `exam_sessions`, `results`, and `result_answers`. A submitted result keeps its own copy of each question (text, options, correct answer, explanation, marks), so later edits never change an old result. The original four-table SQL below is retained for history; use `db/schema.sql` for installs.

```sql
CREATE DATABASE IF NOT EXISTS online_exam CHARACTER SET utf8mb4;
USE online_exam;

CREATE TABLE users (
  id            INT AUTO_INCREMENT PRIMARY KEY,
  name          VARCHAR(100) NOT NULL,
  email         VARCHAR(150) NOT NULL UNIQUE,
  password_hash VARCHAR(72)  NOT NULL,
  role          ENUM('ADMIN','STUDENT') NOT NULL DEFAULT 'STUDENT',
  created_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE questions (
  id             INT AUTO_INCREMENT PRIMARY KEY,
  question_text  VARCHAR(1000) NOT NULL,
  option_a       VARCHAR(255) NOT NULL,
  option_b       VARCHAR(255) NOT NULL,
  option_c       VARCHAR(255) NOT NULL,
  option_d       VARCHAR(255) NOT NULL,
  correct_option CHAR(1) NOT NULL CHECK (correct_option IN ('A','B','C','D')),
  created_at     TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE results (
  id           INT AUTO_INCREMENT PRIMARY KEY,
  student_id   INT NOT NULL UNIQUE,
  score        INT NOT NULL,
  total        INT NOT NULL,
  submitted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (student_id) REFERENCES users(id) ON DELETE CASCADE
);

CREATE TABLE result_answers (
  id              INT AUTO_INCREMENT PRIMARY KEY,
  result_id       INT NOT NULL,
  question_no     INT NOT NULL,
  question_text   VARCHAR(1000) NOT NULL,
  option_a        VARCHAR(255) NOT NULL,
  option_b        VARCHAR(255) NOT NULL,
  option_c        VARCHAR(255) NOT NULL,
  option_d        VARCHAR(255) NOT NULL,
  correct_option  CHAR(1) NOT NULL,
  selected_option CHAR(1) NULL,
  FOREIGN KEY (result_id) REFERENCES results(id) ON DELETE CASCADE
);
```

### Authentication and security rules

- Store only BCrypt hashes. `AppStartupListener` creates the admin from the environment variables only if that email does not already exist (later env changes do not rotate the password).
- Registration always creates a `STUDENT` with a chosen grade; ignore any role sent by the browser.
- On login, call `request.changeSessionId()`, store user id/role/grade in the session, and rotate the CSRF token. Failed logins are throttled per IP+email (5 failures → 15-minute lockout, in-memory).
- `AuthFilter` checks the role for every `/admin/*`, `/student/*`, `/account/*`, and `/logout` request.
- Every POST form carries a CSRF token checked by `CsrfFilter` (constant-time compare). Autosave posts send the same token as form data.
- Print user text with `<c:out>` to prevent script injection. Session cookies are HttpOnly, Secure, and SameSite=Lax; timeout is 60 minutes.
- Signed-in users can change passwords at `/account/password`; there is no email-based forgot-password flow yet.

### Exam scoring

1. On start, create/resume a DB-backed `exam_sessions` row containing an encoded question snapshot (order/options as shown to that student). Send no correct answers to the browser.
2. Autosave writes selections/flags/current index to that row; the server deadline comes from the row, not the browser clock.
3. On submit, re-validate published/window/grade/deadline, score from the snapshot (marks + configured negative marking, floored at 0), and insert result + answers in one JDBC transaction. Attempt numbers are allocated inside that transaction under an exam-row lock.
4. The unique `(exam_id, student_id, attempt_no)` constraint plus per-exam `max_attempts` enforces attempt limits.

## 6. Implementation Plan

Build in six phases and test each one before starting the next.

| Phase | Build | Test before moving on |
| --- | --- | --- |
| 1. Setup | Maven WAR, Tomcat, MySQL, `DBConnection` | Home page loads and a test query runs |
| 2. Database | `schema.sql`, models, DAOs, 10 sample questions | DAOs read and write rows |
| 3. Authentication | Register, login, logout, filters, admin seed | Wrong role and logged-out access are blocked |
| 4. Admin | Dashboard and question add, edit, delete | Changes appear in MySQL |
| 5. Exam | Question paper, scoring, result review | Scores match for all right, all wrong and blank |
| 6. Polish | Bootstrap styling, validation, error pages, README | Full demo from an empty database |
| 7. Catalogue expansion | Grades/subjects/topics, exam builder, attempts, autosave/resume, analytics, CI/health | Grade-wise demo: register per class → catalogue → timed exam → report |

### Setup on Nobara Linux

```bash
sudo dnf install java-17-openjdk-devel maven podman
podman run -d --name exam-mysql -p 127.0.0.1:3308:3306 \
  -e MYSQL_ROOT_PASSWORD=change-me-root -e MYSQL_DATABASE=online_exam \
  -e MYSQL_USER=exam -e MYSQL_PASSWORD=change-me docker.io/library/mysql:8.4
# wait about 30 seconds for MySQL to start
podman exec -i exam-mysql mysql -uroot -pchange-me-root online_exam < db/schema.sql
podman exec -i exam-mysql mysql -uroot -pchange-me-root online_exam < db/seed.sql
```

Download Tomcat 10.1 from [tomcat.apache.org](https://tomcat.apache.org/download-10.cgi). Set the variables in `bin/setenv.sh` (see README Local setup, including `MYSQL_ROOT_PASSWORD`), run `./mvnw -B verify`, then deploy with `./scripts/deploy.sh` (backs up the WAR, waits for `/health`, rolls back on failure) or copy the WAR manually and verify `GET /health` returns `ok`.

### Final checklist

- [x] Core functional requirements work (plus grade/subject catalogue, exam builder, autosave/resume, analytics)
- [x] No plain-text passwords in the database or code
- [x] No scriptlets in JSPs
- [x] README with setup steps, routes, migrations, and screenshots

### Prompt for your AI coding agent

```text
Build the Online Examination System described in the attached document.
Follow the TRD stack and Backend Schema exactly. Build one phase of the
Implementation Plan at a time. After each phase, list how to test it and
wait for my confirmation. Do not add features outside the Core features.
```
