# Online Examination System

A Jakarta EE exam portal for Classes 1–12. Students register with a class, choose grade-wise subject papers, and review score reports with explanations and topic feedback. Administrators manage grades, subjects, topics, questions, exam papers, rules, publishing, and results analytics.

## Features

- Student registration with class selection and BCrypt password hashing, plus signed-in password change
- Grade-wise catalogue for Classes 1–12: Foundation (1–5), Middle (6–8), Secondary (9–10), and Senior Secondary (11–12)
- Admin-managed subjects, grade-subject mapping, and topics (create/edit/deactivate)
- Question bank with grade, subject, topic, difficulty, marks, explanation, and draft/published/archived status; server-filtered and paginated
- Admin exam builder for published papers with duration, attempts, pass mark, negative marking, question/option shuffling, result visibility, and schedule windows
- Exam start page plus one-question-at-a-time wizard with server deadline, DB autosave/resume, progress, question map, flag-for-review, clear answer, and submit confirmation
- Server-side scoring and transactional attempt/result snapshots (later question edits do not rewrite history)
- Result reports with score, pass status, filters, explanations, topic performance, and print support; visibility follows each exam's result mode
- Admin results analytics by grade, subject, and exam, including paginated views and CSV export
- Admin user list with student class updates
- Responsive light/dark premium scholastic interface using self-hosted Inter and Fraunces fonts
- CSRF protection (rotated on login), login throttling, security headers, Secure/HttpOnly/SameSite session cookies, session fixation protection, and role-based access control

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
- MySQL 8.4 with JDBC, prepared statements, and HikariCP pooling
- Maven WAR packaging (Maven wrapper included)
- Bootstrap 5.3 (WebJar) for nav collapse; custom CSS design system on top
- JUnit 5 + JaCoCo; GitHub Actions CI with an ephemeral MySQL service

## Project structure

```
src/main/java/com/exam/
  controller/   Servlet controllers (one route family per class)
  dao/          JDBC data access (User, Taxonomy, Question, Exam, ExamSession, Result)
  filter/       Security headers, authentication, CSRF
  model/        User, Grade, Subject, Topic, Question, Exam, ExamSession, Result, ResultAnswer
  service/      Auth, taxonomy, question, exam admin/catalogue, sessions, scoring
  util/         Pooled DBConnection, password, validation, session keys, startup helpers
src/main/webapp/
  WEB-INF/views/  JSP pages (public/auth/admin/student/account/common/error)
  assets/         CSS (base + pages), JavaScript, fonts, icons, favicon
db/               schema.sql, seed.sql, versioned one-time migration scripts
docs/screenshots/ README images
scripts/          Database init and deployment helpers (backup + health rollback)
.github/          CI workflow (MySQL service, Maven verify, JaCoCo report)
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

Wait for MySQL to become ready, then load the current schema and seed data (fresh database):

```bash
podman exec -i exam-mysql mysql -uroot -p'change-me-root' online_exam < db/schema.sql
podman exec -i exam-mysql mysql -uroot -p'change-me-root' online_exam < db/seed.sql
```

The seed file contains the Class 1–12 catalogue taxonomy (12 grades, 14 subjects), sample published papers across Foundation/Middle/Secondary/Senior Secondary stages, and the legacy Class 12 Java/OOP paper. It does not contain any user accounts. The demo exam pack at the end of `db/seed.sql` adds 29 published demo papers (5 questions each, 145 questions) so every class has at least three papers across subjects; the pack is idempotent (`NOT EXISTS`/`INSERT IGNORE`), so `db/seed.sql` can be re-run on an existing database to pick it up.

For an existing database created before the catalogue upgrade, run the one-time migrations **in order, once each**, then reload seed content:

```bash
podman exec -i exam-mysql mysql -uroot -p'change-me-root' online_exam < db/migrate-grade-subject-exams.sql
podman exec -i exam-mysql mysql -uroot -p'change-me-root' online_exam < db/migrate-phase2-integrity.sql
podman exec -i exam-mysql mysql -uroot -p'change-me-root' online_exam < db/migrate-phase4-exam-sessions.sql
podman exec -i exam-mysql mysql -uroot -p'change-me-root' online_exam < db/seed.sql
```

> The migration scripts are one-time `ALTER` scripts (not safely re-runnable). Fresh installs should use `db/schema.sql` + `db/seed.sql` only. Back up the database before migrating.

### 2. Configure environment variables

Create an environment file outside the repository, for example `~/opt/exam/env.sh`:

```bash
export DB_URL='jdbc:mysql://127.0.0.1:3308/online_exam?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC'
export DB_USER='exam'
export DB_PASSWORD='change-me'
export MYSQL_ROOT_PASSWORD='change-me-root'
export ADMIN_EMAIL='admin@exam.local'
export ADMIN_PASSWORD='change-me-strong-password'
# Optional pool tuning (defaults shown):
# export DB_POOL_MAX=10
# export DB_POOL_MIN_IDLE=1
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

The admin account is created on the first successful application startup from `ADMIN_EMAIL` and `ADMIN_PASSWORD` (only if that email does not already exist). Changing the env vars later does **not** rotate an existing admin password — sign in and use **Change password**, or update the hash in the database. Change the password before using the application outside a local environment. Never commit `setenv.sh` or the environment file.

### 3. Build and test

```bash
./mvnw -B verify
# or, with a system Maven:
mvn -B verify
```

This compiles, runs the 24 unit/integration tests, packages the WAR, and writes the JaCoCo report to `target/site/jacoco/`. `DaoIntegrationTest` runs only when `DB_URL` is set and expects the seeded schema (including the Class 12 Java exam); without database environment variables it is skipped. CI (`.github/workflows/ci.yml`) provisions an ephemeral MySQL 8.4 service, loads `db/schema.sql` + `db/seed.sql`, then runs `mvn -B verify`.

### 4. Deploy to Tomcat

Use the helper (validates `TOMCAT_HOME`, builds, backs up the previous WAR, deploys, health-checks, and rolls back on failure):

```bash
APP_URL='http://localhost:8080/' ./scripts/deploy.sh
# Local installs on a non-default port, e.g.:
APP_URL='http://127.0.0.1:8081/' ./scripts/deploy.sh
```

Manual equivalent: stop Tomcat, replace `webapps/ROOT.war` with `target/online-exam.war`, restart, then verify `GET /health` returns `ok`.

Open the configured app URL (the `APP_URL` above, e.g. <http://localhost:8080/> or <http://127.0.0.1:8081/>).

### Database helper

```bash
./scripts/init-db.sh
```

The helper reads `EXAM_ENV_FILE` (default: `~/opt/exam/env.sh`) and loads `db/schema.sql` plus `db/seed.sql` into the configured container. It refuses to run against a database that already has tables.

### Health, backup, and restore

- Health check: `GET /health` returns `ok` only when the database answers a validation query.
- Back up before migrations/deploys, e.g.:

```bash
podman exec exam-mysql mysqldump -uroot -p"$MYSQL_ROOT_PASSWORD" online_exam > backup-$(date +%F).sql
```

- Restore by loading the dump into a fresh database, then run any pending one-time migrations in order (see Local setup).

## Routes

| Method | Path | Access |
| --- | --- | --- |
| GET | `/` | Public |
| GET | `/health` | Public |
| GET/POST | `/register` | Public |
| GET/POST | `/login` | Public |
| POST | `/logout` | Signed-in users |
| GET/POST | `/account/password` | Signed-in users |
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
| GET | `/admin/taxonomy-data` | Admin |
| GET | `/admin/results` | Admin |
| GET | `/admin/results?export=csv` | Admin |
| GET/POST | `/admin/users` | Admin |
| GET | `/student/dashboard` | Student |
| GET | `/student/exam/start?examId={id}` | Student |
| POST | `/student/exam/start` | Student |
| GET | `/student/exam` | Student |
| POST | `/student/exam/save` | Student |
| POST | `/student/exam/submit` | Student |
| GET | `/student/result` | Student |

All state-changing requests require a CSRF token. Attempt limits, timing windows, pass marks, and negative marking are configured per exam and enforced server-side; the database enforces one row per exam/student/attempt number.

## Security notes

- Passwords are hashed with BCrypt (cost 12); signed-in users can change their password at `/account/password`.
- Prepared statements are used for every database query, with HikariCP pooling.
- Session cookies are HttpOnly, Secure, and SameSite=Lax; session IDs and CSRF tokens are regenerated at login/rotation points.
- Responses include a Content Security Policy, frame protection, MIME sniffing protection, HSTS, and restrictive referrer/permissions policies.
- Dynamic responses use `Cache-Control: no-store`; static assets revalidate (`max-age=0`) and CSS/JS are versioned with `?v=` queries.
- Correct answers are never rendered into exam HTML; scoring snapshots stay server-side until submission.
- Login attempts are throttled in-memory per IP+email (5 failures lock for 15 minutes). Add reverse-proxy rate limiting as well before public exposure.
- Serve the application over HTTPS in production. Forgot-password email delivery is not implemented (no mail provider configured); reset passwords via an administrator/database procedure until mail is wired up.

## Limitations

- Multiple-choice questions only; no subjective answers, media questions, payments, or proctoring
- One school deployment per database; no multi-school tenancy
- Exam deadlines are stored server-side (`exam_sessions.deadline_at`) and checked on submit, with DB autosave/resume; the browser countdown is display-only
- Board/state syllabus taxonomy is seeded generically and should be adjusted by administrators for local requirements
- Deleting/archiving in the admin UI archives exams/questions (status `ARCHIVED`) rather than rewriting history; result snapshots preserve past attempts
