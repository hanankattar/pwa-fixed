-- ══════════════════════════════════════════
--   GuardianNet — MySQL Database Setup
--   Run this in phpMyAdmin or MySQL terminal
-- ══════════════════════════════════════════

-- Step 1: Create the database
CREATE DATABASE IF NOT EXISTS guardiannet
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE guardiannet;

-- ══════════════════════════════════════════
--   TABLE: reports
--   Stores all crime reports and SOS events
-- ══════════════════════════════════════════
CREATE TABLE IF NOT EXISTS reports (
    id             INT AUTO_INCREMENT PRIMARY KEY,
    type           VARCHAR(50)  NOT NULL,                          -- e.g. "Vehicle Theft", "Assault", "SOS"
    severity       ENUM('low','medium','high') NOT NULL DEFAULT 'medium',
    description    TEXT         NOT NULL,
    location       VARCHAR(255) NOT NULL,
    evidence_path  VARCHAR(500) DEFAULT NULL,                      -- path to uploaded photo/video
    status         ENUM('active','resolved','pending') DEFAULT 'active',
    reported_by    INT          DEFAULT NULL,                      -- future: link to users table
    created_at     DATETIME     DEFAULT CURRENT_TIMESTAMP,
    updated_at     DATETIME     DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- ══════════════════════════════════════════
--   TABLE: sos_events
--   Tracks Guardian Mode SOS triggers
-- ══════════════════════════════════════════
CREATE TABLE IF NOT EXISTS sos_events (
    id             INT AUTO_INCREMENT PRIMARY KEY,
    user_id        INT          DEFAULT NULL,
    trigger_type   ENUM('manual','auto') DEFAULT 'manual',         -- manual tap or auto from accelerometer
    location       VARCHAR(255) DEFAULT 'Unknown',
    stage_reached  INT          DEFAULT 1,                         -- which escalation stage was reached
    resolved       TINYINT(1)   DEFAULT 0,
    created_at     DATETIME     DEFAULT CURRENT_TIMESTAMP
);

-- ══════════════════════════════════════════
--   TABLE: users
--   App users (for future auth)
-- ══════════════════════════════════════════
CREATE TABLE IF NOT EXISTS users (
    id             INT AUTO_INCREMENT PRIMARY KEY,
    name           VARCHAR(100) NOT NULL,
    phone          VARCHAR(20)  DEFAULT NULL,
    email          VARCHAR(150) DEFAULT NULL,
    emergency_contact_name  VARCHAR(100) DEFAULT NULL,
    emergency_contact_phone VARCHAR(20)  DEFAULT NULL,
    push_token     VARCHAR(255) DEFAULT NULL,                      -- for push notifications
    created_at     DATETIME     DEFAULT CURRENT_TIMESTAMP
);

-- ══════════════════════════════════════════
--   TABLE: offline_queue
--   Reports submitted while offline
-- ══════════════════════════════════════════
CREATE TABLE IF NOT EXISTS offline_queue (
    id             INT AUTO_INCREMENT PRIMARY KEY,
    payload        JSON         NOT NULL,                          -- full report data as JSON
    synced         TINYINT(1)   DEFAULT 0,
    created_at     DATETIME     DEFAULT CURRENT_TIMESTAMP
);

-- ══════════════════════════════════════════
--   SAMPLE DATA — for testing
-- ══════════════════════════════════════════
INSERT INTO reports (type, severity, description, location, status, created_at) VALUES
('Vehicle Theft',   'high',   'Silver sedan broken into on Hamra Street. Suspect fled on foot.', 'Hamra Street, Beirut',       'active',   NOW() - INTERVAL 8  MINUTE),
('Assault',         'high',   'Physical altercation near university entrance. Police contacted.', 'AUB Gate, Beirut',           'active',   NOW() - INTERVAL 24 MINUTE),
('Suspicious',      'medium', 'Unknown individual watching parked cars for extended period.',     'Verdun, Beirut',             'active',   NOW() - INTERVAL 1  HOUR),
('Drug Activity',   'medium', 'Suspected drug exchange observed near the park.',                  'Sanayeh Garden, Beirut',     'resolved', NOW() - INTERVAL 3  HOUR),
('Break-In',        'high',   'Apartment break-in reported. Door forced open.',                   'Achrafieh, Beirut',          'active',   NOW() - INTERVAL 2  HOUR),
('Suspicious',      'low',    'Abandoned bag left near entrance for over an hour.',               'Downtown Beirut',            'resolved', NOW() - INTERVAL 5  HOUR);

INSERT INTO sos_events (trigger_type, location, stage_reached) VALUES
('auto',   '33.8886, 35.4955', 3),
('manual', 'Hamra, Beirut',    1);

-- ══════════════════════════════════════════
--   USEFUL QUERIES (for understanding)
-- ══════════════════════════════════════════

-- Get all active reports:
-- SELECT * FROM reports WHERE status = 'active' ORDER BY created_at DESC;

-- Count reports by severity:
-- SELECT severity, COUNT(*) as total FROM reports GROUP BY severity;

-- Get today's stats:
-- SELECT
--   (SELECT COUNT(*) FROM reports WHERE status='active') AS active_alerts,
--   (SELECT COUNT(*) FROM reports WHERE DATE(created_at)=CURDATE()) AS reports_today,
--   (SELECT COUNT(*) FROM reports WHERE status='resolved' AND DATE(created_at)=CURDATE()) AS resolved_today;
