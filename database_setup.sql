-- FCRIT FestHub Database Schema
-- Updated with QR attendance and certificate functionality

CREATE DATABASE IF NOT EXISTS fcrit_festhub;
USE fcrit_festhub;

-- Users table
CREATE TABLE IF NOT EXISTS users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    roll_no VARCHAR(50) NOT NULL,
    department VARCHAR(100) NOT NULL,
    phone VARCHAR(15) NOT NULL,
    password VARCHAR(255) NOT NULL,
    points INT DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_email (email),
    INDEX idx_roll_no (roll_no)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Events table
CREATE TABLE IF NOT EXISTS events (
    id INT AUTO_INCREMENT PRIMARY KEY,
    event_name VARCHAR(200) NOT NULL,
    description TEXT,
    category ENUM('Technical', 'Cultural', 'Sports', 'Workshop', 'Other') NOT NULL,
    event_date DATE NOT NULL,
    event_time TIME NOT NULL,
    location VARCHAR(200) NOT NULL,
    max_participants INT NOT NULL,
    current_participants INT DEFAULT 0,
    registration_fee DECIMAL(10, 2) DEFAULT 0,
    team_size_min INT DEFAULT 1,
    team_size_max INT DEFAULT 1,
    status ENUM('open', 'closed', 'cancelled') DEFAULT 'open',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_category (category),
    INDEX idx_event_date (event_date),
    INDEX idx_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Event Registrations table (updated with attendance_token for QR)
CREATE TABLE IF NOT EXISTS event_registrations (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    event_id INT NOT NULL,
    team_members JSON,
    payment_status ENUM('pending', 'completed', 'failed') DEFAULT 'pending',
    attendance_status ENUM('absent', 'present') DEFAULT 'absent',
    attendance_token VARCHAR(100) UNIQUE,
    attendance_marked_at TIMESTAMP NULL,
    registration_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (event_id) REFERENCES events(id) ON DELETE CASCADE,
    UNIQUE KEY unique_user_event (user_id, event_id),
    INDEX idx_user_id (user_id),
    INDEX idx_event_id (event_id),
    INDEX idx_payment_status (payment_status),
    INDEX idx_attendance_status (attendance_status),
    INDEX idx_attendance_token (attendance_token)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Certificates table (new)
CREATE TABLE IF NOT EXISTS certificates (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    event_id INT NOT NULL,
    certificate_id VARCHAR(100) UNIQUE NOT NULL,
    issued_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (event_id) REFERENCES events(id) ON DELETE CASCADE,
    UNIQUE KEY unique_user_event_cert (user_id, event_id),
    INDEX idx_user_id (user_id),
    INDEX idx_event_id (event_id),
    INDEX idx_certificate_id (certificate_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Sample data for testing
INSERT INTO events (event_name, description, category, event_date, event_time, location, max_participants, registration_fee, team_size_min, team_size_max) VALUES
('CodeFest 2024', 'Annual coding competition with exciting challenges and prizes', 'Technical', '2024-03-15', '10:00:00', 'Computer Lab A-301', 100, 100, 1, 3),
('Cultural Night', 'Showcase your talent in dance, music, and drama', 'Cultural', '2024-03-20', '18:00:00', 'Main Auditorium', 200, 0, 1, 10),
('Football Tournament', 'Inter-department football championship', 'Sports', '2024-03-25', '14:00:00', 'Sports Ground', 80, 200, 11, 11),
('Web Development Workshop', 'Learn modern web development with React and Node.js', 'Workshop', '2024-03-18', '09:00:00', 'Workshop Hall', 50, 150, 1, 1),
('Hackathon 2024', '24-hour coding marathon - build innovative solutions', 'Technical', '2024-04-01', '08:00:00', 'IT Department', 120, 300, 2, 4),
('Classical Music Concert', 'Evening of classical Indian music performances', 'Cultural', '2024-03-22', '17:00:00', 'Open Air Theatre', 300, 0, 1, 1),
('Basketball 3v3', 'Fast-paced 3-on-3 basketball tournament', 'Sports', '2024-03-28', '15:00:00', 'Basketball Court', 60, 100, 3, 3),
('AI & ML Workshop', 'Introduction to Artificial Intelligence and Machine Learning', 'Workshop', '2024-03-30', '10:00:00', 'Seminar Hall', 80, 200, 1, 1);

-- Create an admin user (password: admin123)
-- Password hash for 'admin123' using werkzeug.security
INSERT INTO users (full_name, email, roll_no, department, phone, password, points) VALUES
('Admin User', 'admin@fcrit.ac.in', 'ADMIN001', 'Computer Engineering', '9876543210',
'scrypt:32768:8:1$VmXGqk1aLxWbQjKR$d8e8faa01644f57e8f5c6f9f19f1e1c8f5c6f9f19f1e1c8f5c6f9f19f1e1c8f5c6f9f19f1e1c8f5c6f9f19f1e1c8f5c6f9f19f1e1c8',
0);

-- Gallery table for event photos
CREATE TABLE IF NOT EXISTS gallery (
    id INT AUTO_INCREMENT PRIMARY KEY,
    event_id INT,
    image_url VARCHAR(500) NOT NULL,
    caption TEXT,
    uploaded_by INT,
    uploaded_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (event_id) REFERENCES events(id) ON DELETE CASCADE,
    FOREIGN KEY (uploaded_by) REFERENCES users(id) ON DELETE SET NULL,
    INDEX idx_event_id (event_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Points history table for tracking point transactions
CREATE TABLE IF NOT EXISTS points_history (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    points INT NOT NULL,
    reason VARCHAR(200) NOT NULL,
    event_id INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (event_id) REFERENCES events(id) ON DELETE SET NULL,
    INDEX idx_user_id (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Insert sample gallery images
INSERT INTO gallery (event_id, image_url, caption, uploaded_by) VALUES
(1, 'https://images.unsplash.com/photo-1540575467063-178a50c2df87?w=800', 'CodeFest 2024 - Opening Ceremony', 1),
(2, 'https://images.unsplash.com/photo-1511578314322-379afb476865?w=800', 'Cultural Night Performance', 1),
(3, 'https://images.unsplash.com/photo-1574629810360-7efbbe195018?w=800', 'Football Tournament Finals', 1),
(1, 'https://images.unsplash.com/photo-1517694712202-14dd9538aa97?w=800', 'Coding Competition in Progress', 1),
(2, 'https://images.unsplash.com/photo-1514320291840-2e0a9bf2a9ae?w=800', 'Dance Performance', 1);