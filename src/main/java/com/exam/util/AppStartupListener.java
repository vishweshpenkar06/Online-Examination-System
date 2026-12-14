package com.exam.util;

import com.exam.service.AuthService;
import jakarta.servlet.ServletContextEvent;
import jakarta.servlet.ServletContextListener;
import jakarta.servlet.annotation.WebListener;

import java.sql.Connection;
import java.sql.SQLException;
import java.util.logging.Logger;

@WebListener
public class AppStartupListener implements ServletContextListener {

    private static final Logger LOG = Logger.getLogger(AppStartupListener.class.getName());

    @Override
    public void contextInitialized(ServletContextEvent event) {
        String adminEmail = System.getenv("ADMIN_EMAIL");
        String adminPassword = System.getenv("ADMIN_PASSWORD");

        try (Connection connection = DBConnection.getConnection()) {
            LOG.info("Database connection verified");
        } catch (SQLException e) {
            throw new IllegalStateException("Could not connect to the database. Check the DB_* environment variables.", e);
        }

        if (adminEmail == null || adminEmail.isBlank() || adminPassword == null || adminPassword.isBlank()) {
            throw new IllegalStateException("ADMIN_EMAIL and ADMIN_PASSWORD must be set");
        }

        new AuthService().ensureAdmin(adminEmail, adminPassword);
        LOG.info("Application started");
    }
}
