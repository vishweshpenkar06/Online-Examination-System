package com.exam.util;

import com.zaxxer.hikari.HikariConfig;
import com.zaxxer.hikari.HikariDataSource;

import java.sql.Connection;
import java.sql.SQLException;

public final class DBConnection {

    private static volatile HikariDataSource dataSource;

    static {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            throw new ExceptionInInitializerError("MySQL JDBC driver is not available");
        }
    }

    private DBConnection() {
    }

    public static Connection getConnection() throws SQLException {
        HikariDataSource source = dataSource;
        if (source == null) {
            synchronized (DBConnection.class) {
                source = dataSource;
                if (source == null) {
                    source = createDataSource();
                    dataSource = source;
                }
            }
        }
        return source.getConnection();
    }

    private static HikariDataSource createDataSource() {
        HikariConfig config = new HikariConfig();
        config.setJdbcUrl(requireEnv("DB_URL"));
        config.setUsername(requireEnv("DB_USER"));
        config.setPassword(requireEnv("DB_PASSWORD"));
        config.setMaximumPoolSize(intEnv("DB_POOL_MAX", 10));
        config.setMinimumIdle(intEnv("DB_POOL_MIN_IDLE", 1));
        config.setConnectionTimeout(10_000);
        config.setPoolName("examportal-pool");
        return new HikariDataSource(config);
    }

    private static int intEnv(String name, int fallback) {
        String value = System.getenv(name);
        if (value == null || value.isBlank()) {
            return fallback;
        }
        try {
            return Integer.parseInt(value);
        } catch (NumberFormatException e) {
            return fallback;
        }
    }

    private static String requireEnv(String name) {
        String value = System.getenv(name);
        if (value == null || value.isBlank()) {
            throw new IllegalStateException("Missing required environment variable: " + name);
        }
        return value;
    }
}
