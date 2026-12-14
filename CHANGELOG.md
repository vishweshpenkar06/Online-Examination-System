# Changelog

All notable changes to this project are documented here.

## Unreleased

- Animated UI layer (scroll reveals, 3D tilt cards, animated counters, button ripples), a playable hero demo quiz, confetti celebrations on passing results, and vibrant self-hosted SVG illustrations (hero scene, auth scene, trophy, six subject tiles).
- Demo exam pack in `db/seed.sql`: 29 new published papers with 145 questions so every class (1–12) has at least three demo exams across subjects (43 published exams, 175 questions total). Idempotent — safe to re-run on an existing database.

## 2026-12-14 — Grade/subject catalogue, exam integrity, and polish

### Added

- Classes 1–12 catalogue: grades, subjects, grade-subject mapping, and topics.
- Admin question bank metadata (difficulty, marks, explanations, status) and exam builder with duration, attempts, pass mark, negative marking, shuffling, result visibility, and schedule windows.
- Persistent exam attempts (`exam_sessions`) with start page, autosave/resume, flag-for-review, clear answer, server deadlines, and result reports with topic performance.
- Admin taxonomy CRUD, cascading selects, exam-pool search/order/totals, results analytics with CSV export, and user class management.
- Signed-in password change, login throttling, CSRF rotation on login, Secure/HSTS session hardening, and `/health` endpoint.
- HikariCP connection pooling, transactional exam/attempt writes, paginated admin lists, and archive-instead-of-delete semantics.
- CI (GitHub Actions with ephemeral MySQL), JaCoCo reporting, Maven wrapper, hardened deploy script with WAR backup/health rollback, and seeded sample papers across stages (30 questions, 14 published exams).

### Changed

- Premium scholastic light/dark redesign (deep green/brass, self-hosted Inter/Fraunces), responsive admin/student flows, and refreshed screenshots.
- Result snapshots now preserve subject/topic/explanation/marks awarded at submission time.

### Notes

- Fresh installs: `db/schema.sql` + `db/seed.sql`. Existing databases: run `db/migrate-grade-subject-exams.sql`, then `db/migrate-phase2-integrity.sql`, then `db/migrate-phase4-exam-sessions.sql` (once each, after a backup), then `db/seed.sql`.
- Forgot-password email delivery is not implemented yet; password changes for signed-in users are available at `/account/password`.
