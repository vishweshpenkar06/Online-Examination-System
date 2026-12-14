package com.exam.model;

import java.sql.Timestamp;

public class ExamSession {

    private int id;
    private int studentId;
    private int examId;
    private String status = "IN_PROGRESS";
    private Timestamp startedAt;
    private Timestamp deadlineAt;
    private int currentIndex;
    private String snapshotText;
    private String answersText;
    private String flaggedText;

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }
    public int getStudentId() { return studentId; }
    public void setStudentId(int studentId) { this.studentId = studentId; }
    public int getExamId() { return examId; }
    public void setExamId(int examId) { this.examId = examId; }
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
    public Timestamp getStartedAt() { return startedAt; }
    public void setStartedAt(Timestamp startedAt) { this.startedAt = startedAt; }
    public Timestamp getDeadlineAt() { return deadlineAt; }
    public void setDeadlineAt(Timestamp deadlineAt) { this.deadlineAt = deadlineAt; }
    public int getCurrentIndex() { return currentIndex; }
    public void setCurrentIndex(int currentIndex) { this.currentIndex = currentIndex; }
    public String getSnapshotText() { return snapshotText; }
    public void setSnapshotText(String snapshotText) { this.snapshotText = snapshotText; }
    public String getAnswersText() { return answersText; }
    public void setAnswersText(String answersText) { this.answersText = answersText; }
    public String getFlaggedText() { return flaggedText; }
    public void setFlaggedText(String flaggedText) { this.flaggedText = flaggedText; }
    public boolean isExpired() {
        return deadlineAt != null && deadlineAt.getTime() < System.currentTimeMillis();
    }
}
