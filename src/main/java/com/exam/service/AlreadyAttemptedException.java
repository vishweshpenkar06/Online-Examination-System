package com.exam.service;

public class AlreadyAttemptedException extends RuntimeException {

    public AlreadyAttemptedException() {
        super("Exam already attempted");
    }
}
