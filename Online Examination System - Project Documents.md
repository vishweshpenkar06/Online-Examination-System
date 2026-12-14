# Online Examination System - Project Documents

> Historical planning document. The shipped application has since expanded to grade-wise/subject-wise exams for Classes 1–12; see `README.md` for the current routes, schema, and setup.

Dec 14, 2026 · @Vishwesh

## 1. PRD: Product Requirements

ExamPortal is a web app where an admin manages multiple-choice questions and students take an exam and see their score immediately. It is an Advanced Java mini project. The name is a placeholder.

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

### User stories

- As an admin, I want to fix a wrong question, so that later exams are correct.
- As a student, I want to register myself, so that my result is saved under my name.
- As a student, I want to review my answers, so that I learn from mistakes.

### Exam rules (assumed, confirm with your teacher)

- There is one exam made of all questions in the bank.
- Each question carries 1 mark, with no negative marking.
- An unanswered question scores 0.
- Each student gets one attempt.

### Nice to have, only after F1 to F7 work

Exam timer, random question order, subject-wise exams, admin view of all results.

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
| Data access | JDBC with MySQL Connector/J, no ORM |
| Frontend | HTML, CSS, Bootstrap 5 |
| Passwords | BCrypt (jBCrypt) |
| Build | Maven |

**Request path:** Browser → Filter (login, role, CSRF) → Servlet (controller) → Service → DAO → MySQL. The servlet then forwards to a JSP (view).

### Project structure

```text
online-exam/
  pom.xml
  db/schema.sql
  src/main/java/com/exam/
    model/        User, Question, Result, ResultAnswer
    dao/          UserDAO, QuestionDAO, ResultDAO
    service/      AuthService, ExamService
    controller/   one servlet per feature
    filter/       AuthFilter, CsrfFilter
    util/         DBConnection, PasswordUtil, AppStartupListener
  src/main/webapp/
    assets/css/style.css
    WEB-INF/web.xml
    WEB-INF/views/   auth/, admin/, student/, common/, error/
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
| `/register` | GET, POST | Public | Student sign-up |
| `/login` | GET, POST | Public | Login for both roles |
| `/logout` | POST | Logged in | End the session |
| `/admin/dashboard` | GET | Admin | Question and student counts |
| `/admin/questions` | GET | Admin | Question list |
| `/admin/questions/new` | GET, POST | Admin | Add a question |
| `/admin/questions/edit?id=` | GET, POST | Admin | Update a question |
| `/admin/questions/delete` | POST | Admin | Delete after confirmation |
| `/student/dashboard` | GET | Student | Start exam or view result |
| `/student/exam` | GET | Student | Question paper |
| `/student/exam/submit` | POST | Student | Score and save |
| `/student/result` | GET | Student | Own score and answer review |

### Errors and edge cases

| Case | Behaviour |
| --- | --- |
| Wrong email or password | Show "Invalid email or password" |
| Email already registered | Show the error on the form, keep name and email |
| Page opened without login | Redirect to `/login` |
| Student opens an admin page | 403 page |
| Question bank is empty | Disable Start Exam and explain why |
| Exam already attempted | Redirect to `/student/result` |
| Double submit | Save only the first submission |
| Session expired during exam | Redirect to `/login`; nothing is saved |
| Unknown page or server error | Friendly 404 or 500 page, no stack trace |

## 4. UI/UX Design Brief

The look is clean, light and academic, built mostly from standard Bootstrap 5 components so it stays consistent with little CSS.

| Element | Choice |
| --- | --- |
| Theme | Light, page background `#F8FAFC`, cards white |
| Primary colour | `#1D4ED8` |
| Correct / wrong | `#15803D` / `#B91C1C`, always with a text label |
| Text | `#0F172A`, muted `#64748B` |
| Font | Inter, falling back to system sans-serif |
| Radius and spacing | 8 px corners, 8 px spacing steps |
| Layout | Top navbar, centred container, mobile friendly |

### Screen layouts

- **Home, login, register:** one centred card, labels above fields.
- **Admin dashboard:** two count cards and a Manage Questions button.
- **Question list:** table with number, question, correct option, Edit and Delete.
- **Question form:** question text, four option fields, a radio for the correct one.
- **Student dashboard:** greeting and one main button, Start Exam or View Result.
- **Exam:** one card per question with radio options, Submit at the end with a confirm box.
- **Result:** large score and percentage, then each question with the chosen and correct answers.

## 5. Backend Schema

Four tables cover the system. A result keeps its own copy of each question, so editing or deleting a question never changes an old result.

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

- Store only BCrypt hashes. `AppStartupListener` creates the admin from the environment variables if none exists.
- Registration always creates a `STUDENT`; ignore any role sent by the browser.
- On login, call `request.changeSessionId()` and store the user id and role in the session.
- `AuthFilter` checks the role for every `/admin/*` and `/student/*` request.
- Every POST form carries a CSRF token checked by `CsrfFilter`.
- Print user text with `<c:out>` to prevent script injection.
- Set the session timeout to 60 minutes.

### Exam scoring

1. On start, save the list of questions in the session. Send no correct answers to the browser.
2. On submit, compare each choice with that saved list.
3. Insert the result and its answers in one JDBC transaction.
4. The unique `student_id` blocks a second attempt.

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

### Setup on Nobara Linux

```bash
sudo dnf install java-25-openjdk-devel maven podman
podman run -d --name exam-mysql -p 127.0.0.1:3306:3306 \
  -e MYSQL_ROOT_PASSWORD=change_me docker.io/library/mysql:8.4
# wait about 30 seconds for MySQL to start
podman exec -i exam-mysql mysql -uroot -pchange_me < db/schema.sql
```

Download Tomcat 10.1 from [tomcat.apache.org](https://tomcat.apache.org/download-10.cgi). Set the variables in `bin/setenv.sh`, run `mvn clean package`, copy the WAR to `webapps/`, then run `bin/startup.sh`.

### Final checklist

- [ ] All 7 functional requirements work
- [ ] No plain-text passwords in the database or code
- [ ] No scriptlets in JSPs
- [ ] README with setup steps and screenshots

### Prompt for your AI coding agent

```text
Build the Online Examination System described in the attached document.
Follow the TRD stack and Backend Schema exactly. Build one phase of the
Implementation Plan at a time. After each phase, list how to test it and
wait for my confirmation. Do not add features outside the Core features.
```
