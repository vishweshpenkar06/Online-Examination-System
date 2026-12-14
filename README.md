# Online Examination System

A Jakarta EE exam portal for Java and object-oriented programming. Students register, take a ten-question multiple-choice exam once, and review their score with per-question feedback. Administrators manage the question bank.

## Features

- Student registration and login with BCrypt password hashing
- Admin login with a dedicated dashboard
- Create, edit, and delete exam questions
- Ten-question exam with one attempt per student
- One-question-at-a-time exam wizard with progress, question map, and review step
- Server-side scoring and transactional result storage
- Answer review showing the selected answer and the correct answer, with filters and print support
- Responsive light/dark interface using self-hosted Inter and Fraunces fonts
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
  model/        User, Question, Result, ResultAnswer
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

The seed file contains ten Java/OOP questions. It does not contain any user accounts.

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
| GET/POST | `/register` | Public |
| GET/POST | `/login` | Public |
| POST | `/logout` | Signed-in users |
| GET | `/admin/dashboard` | Admin |
| GET | `/admin/questions` | Admin |
| GET/POST | `/admin/questions/new` | Admin |
| GET/POST | `/admin/questions/edit` | Admin |
| POST | `/admin/questions/delete` | Admin |
| GET | `/student/dashboard` | Student |
| GET | `/student/exam` | Student |
| POST | `/student/exam/submit` | Student |
| GET | `/student/result` | Student |

All state-changing requests require a CSRF token. Students can attempt the exam only once; the database enforces the uniqueness constraint.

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

- Exactly one attempt per student
- No time limit or timer
- No question randomization
- No subject/category management
- No administrator view of all student results

These are intentional scope limits for the project.
