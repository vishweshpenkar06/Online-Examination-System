# Online Examination System

A Jakarta EE exam portal for Classes 1–12. Students register with a class, choose grade-wise subject papers, and review score reports with explanations and topic feedback. Administrators manage grades, subjects, topics, questions, exam papers, rules, publishing, and results analytics.

## Features

- Student registration with class selection and BCrypt password hashing
- Grade-wise catalogue for Classes 1–12: Foundation (1–5), Middle (6–8), Secondary (9–10), and Senior Secondary (11–12)
- Admin-managed subjects, grade-subject mapping, and topics
- Question bank with grade, subject, topic, difficulty, marks, explanation, and draft/published/archived status
- Admin exam builder for published papers with duration, attempts, pass mark, negative marking, shuffling, result visibility, and schedule windows
- One-question-at-a-time exam wizard with timer, progress, question map, flag/review flow, and submit confirmation
- Server-side scoring and transactional attempt/result snapshots
- Result reports with score, pass status, filters, explanations, topic performance, and print support
- Admin results analytics by grade, subject, and exam
- Responsive light/dark premium scholastic interface using self-hosted Inter and Fraunces fonts
- CSRF protection, security headers, session fixation protection, and role-based access control

## Screenshots

### Home

![Home page](docs/screenshots/home.png)

### Login

![Login page](docs/screenshots/login.png)

### Admin dashboard

![Admin dashboard](docs/screenshots/admin-dashboard.png)

### Question bank

![Question bank](docs/screenshots/admin-questions.png)

### Question editor

![Question editor](docs/screenshots/question-form.png)

### Student dashboard

![Student dashboard](docs/screenshots/student-dashboard.png)

### Exam

![Exam page](docs/screenshots/exam.png)

### Result and answer review

![Result page](docs/screenshots/result.png)

## Tech stack

- Java 17
- Jakarta Servlet 6.0, JSP 3.1, JSTL 3.0
- Apache Tomcat 10.1
- MySQL 8.4 with JDBC and prepared statements
- Maven WAR packaging
- Bootstrap 5.3 (WebJar)
- JUnit 5

## Project structure

```
src/main/java/com/exam/
  controller/   Servlet controllers
  dao/          JDBC data access
  filter/       Security headers, authentication, CSRF
  model/        User, Grade, Subject, Topic, Question, Exam, Result, ResultAnswer
  service/      Business logic and validation
  util/         Database, password, validation, startup helpers
src/main/webapp/
  WEB-INF/views/  JSP pages
  assets/         CSS and JavaScript
db/               Schema and seed data
docs/screenshots/ README images
scripts/          Local database and deployment helpers
```

## Local setup

### Prerequisites

- JDK 17 or newer
- Maven 3.9+
- Apache Tomcat 10.1
- MySQL 8.0+ (a container is recommended)
- Podman or Docker if using the container commands below

### 1. Start MySQL

```bash
podman run -d --name exam-mysql \
  -e MYSQL_ROOT_PASSWORD='change-me-root' \
  -e MYSQL_DATABASE=online_exam \
  -e MYSQL_USER=exam \
  -e MYSQL_PASSWORD='change-me' \
  -p 127.0.0.1:3308:3306 \
  mysql:8.4
```

Wait for MySQL to become ready, then load the schema and seed questions:

```bash
podman exec -i exam-mysql mysql -uroot -p'change-me-root' online_exam < db/schema.sql
podman exec -i exam-mysql mysql -uroot -p'change-me-root' online_exam < db/seed.sql
```

The seed file contains the Class 1–12 catalogue taxonomy, sample published papers for multiple stages/subjects, and the legacy Class 12 Java/OOP paper. It does not contain any user accounts.

For an existing pre-catalogue database, run the one-time migration once instead of reloading the schema:

```bash
podman exec -i exam-mysql mysql -uroot -p'change-me-root' online_exam < db/migrate-grade-subject-exams.sql
```

Then load the updated seed content if needed:

```bash
podman exec -i exam-mysql mysql -uroot -p'change-me-root' online_exam < db/seed.sql
```

### 2. Configure environment variables

Create an environment file outside the repository, for example `~/opt/exam/env.sh`:

```bash
export DB_URL='jdbc:mysql://127.0.0.1:3308/online_exam?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC'
export DB_USER='exam'
export DB_PASSWORD='change-me'
export ADMIN_EMAIL='admin@exam.local'
export ADMIN_PASSWORD='change-me-strong-password'
```

Protect the file:

```bash
chmod 600 ~/opt/exam/env.sh
```

Tomcat's `bin/setenv.sh` can load it:

```bash
set -a
. "$HOME/opt/exam/env.sh"
set +a
export CATALINA_OPTS="$CATALINA_OPTS --enable-native-access=ALL-UNNAMED"
```

The admin account is created on the first successful application startup from `ADMIN_EMAIL` and `ADMIN_PASSWORD`. Change the password before using the application outside a local environment. Never commit `setenv.sh` or the environment file.

### 3. Build and test

```bash
mvn clean test
mvn clean package
```

`DaoIntegrationTest` runs only when `DB_URL` is set. Without database environment variables, the unit tests still run and the integration test is skipped.

### 4. Deploy to Tomcat

```bash
"$CATALINA_HOME/bin/shutdown.sh"
rm -rf "$CATALINA_HOME/webapps/ROOT" "$CATALINA_HOME/webapps/ROOT.war"
cp target/online-exam.war "$CATALINA_HOME/webapps/ROOT.war"
"$CATALINA_HOME/bin/startup.sh"
```

Or use the helper:

```bash
./scripts/deploy.sh
```

The deploy helper backs up the previous `ROOT.war`, waits for `/health`, and rolls back if the health check fails. GitHub Actions (`.github/workflows/ci.yml`) runs the test suite against an ephemeral MySQL 8.4 service and uploads the JaCoCo report.

Open <http://localhost:8080/>.

### Database helper

```bash
./scripts/init-db.sh
```

The helper reads `EXAM_ENV_FILE` (default: `~/opt/exam/env.sh`) and loads `db/schema.sql` plus `db/seed.sql` into the configured container.

## Routes

| Method | Path | Access |
| --- | --- | --- |
| GET | `/` | Public |
| GET | `/health` | Public |
| GET/POST | `/register` | Public |
| GET/POST | `/login` | Public |
| POST | `/logout` | Signed-in users |
| GET | `/admin/dashboard` | Admin |
| GET | `/admin/questions` | Admin |
| GET/POST | `/admin/questions/new` | Admin |
| GET/POST | `/admin/questions/edit` | Admin |
| POST | `/admin/questions/delete` | Admin |
| GET | `/admin/exams` | Admin |
| GET/POST | `/admin/exams/new` | Admin |
| GET/POST | `/admin/exams/edit` | Admin |
| POST | `/admin/exams/delete` | Admin |
| GET/POST | `/admin/taxonomy` | Admin |
| GET | `/admin/results` | Admin |
| GET | `/student/dashboard` | Student |
| GET | `/student/exam/start?examId={id}` | Student |
| GET | `/student/exam` | Student |
| POST | `/student/exam/submit` | Student |
| GET | `/student/result` | Student |

All state-changing requests require a CSRF token. Attempt limits, timing windows, pass marks, and negative marking are configured per exam and enforced server-side; the database enforces one row per exam/student/attempt number.

## Security notes

- Passwords are hashed with BCrypt (cost 12).
- Prepared statements are used for every database query.
- Session cookies are HttpOnly and SameSite=Lax; sessions are regenerated at login.
- Responses include a Content Security Policy, frame protection, MIME sniffing protection, and restrictive referrer/permissions policies.
- Dynamic responses use `Cache-Control: no-store`.
- Correct answers are not sent to the browser during the exam.
- Login rate limiting is not implemented. Add rate limiting at a reverse proxy or application gateway before exposing the application publicly.
- Serve the application over HTTPS in production and enable the Secure session-cookie flag (HSTS is emitted automatically for secure requests).

## Limitations

- Multiple-choice questions only; no subjective answers, media questions, payments, or proctoring
- One school deployment per database; no multi-school tenancy
- Timer is enforced by server-side attempt limits and submission time calculation, but the browser countdown is the visible timer
- Board/state syllabus taxonomy is seeded generically and should be adjusted by administrators for local requirements
