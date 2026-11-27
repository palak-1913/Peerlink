-- =============================================================================
-- Senior–Junior Connect Platform (CampusMentor)
-- DBMS PBL Schema Definition (DDL)
-- Compatible with MySQL 8.0+ and SQLite3
-- =============================================================================

-- Drop tables in reverse order of foreign key dependencies if re-executing
DROP TABLE IF EXISTS roadmap_steps;
DROP TABLE IF EXISTS roadmaps;
DROP TABLE IF EXISTS feedback;
DROP TABLE IF EXISTS faculty_reviews;
DROP TABLE IF EXISTS faculty;
DROP TABLE IF EXISTS resources;
DROP TABLE IF EXISTS connections;
DROP TABLE IF EXISTS requests;
DROP TABLE IF EXISTS senior_expertise;
DROP TABLE IF EXISTS topics;
DROP TABLE IF EXISTS subjects;
DROP TABLE IF EXISTS students;
DROP TABLE IF EXISTS users;

-- -----------------------------------------------------------------------------
-- 1. USERS TABLE: Core authentication & role-based identity
-- -----------------------------------------------------------------------------
CREATE TABLE users (
    user_id INTEGER PRIMARY KEY AUTOINCREMENT,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    role VARCHAR(20) NOT NULL CHECK (role IN ('junior', 'senior', 'admin')),
    avatar_url VARCHAR(255) DEFAULT 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=150',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- -----------------------------------------------------------------------------
-- 2. STUDENTS TABLE: Academic profile and mentoring statistics
-- -----------------------------------------------------------------------------
CREATE TABLE students (
    student_id INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id INTEGER UNIQUE NOT NULL,
    branch VARCHAR(50) NOT NULL,
    semester INTEGER NOT NULL CHECK (semester BETWEEN 1 AND 8),
    year_of_study INTEGER NOT NULL CHECK (year_of_study BETWEEN 1 AND 4),
    bio TEXT,
    cgpa DECIMAL(3, 2) CHECK (cgpa >= 0.0 AND cgpa <= 10.0),
    is_available BOOLEAN DEFAULT 1 CHECK (is_available IN (0, 1)),
    is_verified BOOLEAN DEFAULT 0 CHECK (is_verified IN (0, 1)),
    avg_rating DECIMAL(3, 2) DEFAULT 0.00 CHECK (avg_rating >= 0.0 AND avg_rating <= 5.0),
    total_reviews INTEGER DEFAULT 0 CHECK (total_reviews >= 0),
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

-- -----------------------------------------------------------------------------
-- 3. SUBJECTS TABLE: Departmental subjects curriculum
-- -----------------------------------------------------------------------------
CREATE TABLE subjects (
    subject_id INTEGER PRIMARY KEY AUTOINCREMENT,
    subject_code VARCHAR(20) UNIQUE NOT NULL,
    name VARCHAR(100) NOT NULL,
    semester INTEGER NOT NULL CHECK (semester BETWEEN 1 AND 8),
    branch VARCHAR(50) NOT NULL,
    description TEXT
);

-- -----------------------------------------------------------------------------
-- 4. TOPICS TABLE: Granular topics within each subject (1:N from Subjects)
-- -----------------------------------------------------------------------------
CREATE TABLE topics (
    topic_id INTEGER PRIMARY KEY AUTOINCREMENT,
    subject_id INTEGER NOT NULL,
    topic_name VARCHAR(150) NOT NULL,
    description TEXT,
    FOREIGN KEY (subject_id) REFERENCES subjects(subject_id) ON DELETE CASCADE
);

-- -----------------------------------------------------------------------------
-- 5. SENIOR_EXPERTISE TABLE: M:N Junction table for Senior Mentorship domains
-- -----------------------------------------------------------------------------
CREATE TABLE senior_expertise (
    expertise_id INTEGER PRIMARY KEY AUTOINCREMENT,
    senior_id INTEGER NOT NULL,
    subject_id INTEGER NOT NULL,
    topic_id INTEGER,
    proficiency_level VARCHAR(20) DEFAULT 'Intermediate' 
        CHECK (proficiency_level IN ('Beginner', 'Intermediate', 'Advanced', 'Expert')),
    years_of_experience INTEGER DEFAULT 1 CHECK (years_of_experience >= 0),
    FOREIGN KEY (senior_id) REFERENCES students(student_id) ON DELETE CASCADE,
    FOREIGN KEY (subject_id) REFERENCES subjects(subject_id) ON DELETE CASCADE,
    FOREIGN KEY (topic_id) REFERENCES topics(topic_id) ON DELETE SET NULL,
    UNIQUE (senior_id, subject_id, topic_id)
);

-- -----------------------------------------------------------------------------
-- 6. REQUESTS TABLE: Junior assistance requests
-- -----------------------------------------------------------------------------
CREATE TABLE requests (
    request_id INTEGER PRIMARY KEY AUTOINCREMENT,
    junior_id INTEGER NOT NULL,
    category VARCHAR(50) NOT NULL 
        CHECK (category IN ('Academic Help', 'Exam Strategy', 'Notes/Resources', 'Faculty Guidance', 'Placement/Career')),
    subject_id INTEGER NOT NULL,
    topic_id INTEGER,
    title VARCHAR(200) NOT NULL,
    description TEXT NOT NULL,
    status VARCHAR(20) DEFAULT 'OPEN' 
        CHECK (status IN ('OPEN', 'MATCHED', 'IN_PROGRESS', 'RESOLVED', 'CLOSED')),
    preferred_time VARCHAR(100) DEFAULT 'Flexible',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (junior_id) REFERENCES students(student_id) ON DELETE CASCADE,
    FOREIGN KEY (subject_id) REFERENCES subjects(subject_id) ON DELETE CASCADE,
    FOREIGN KEY (topic_id) REFERENCES topics(topic_id) ON DELETE SET NULL
);

-- -----------------------------------------------------------------------------
-- 7. CONNECTIONS TABLE: Mentor-Mentee pairings & communication status
-- -----------------------------------------------------------------------------
CREATE TABLE connections (
    connection_id INTEGER PRIMARY KEY AUTOINCREMENT,
    request_id INTEGER NOT NULL,
    senior_id INTEGER NOT NULL,
    status VARCHAR(20) DEFAULT 'PENDING' 
        CHECK (status IN ('PENDING', 'ACCEPTED', 'REJECTED', 'COMPLETED')),
    request_message TEXT,
    senior_reply TEXT,
    meeting_link_or_venue VARCHAR(255),
    accepted_at TIMESTAMP,
    completed_at TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (request_id) REFERENCES requests(request_id) ON DELETE CASCADE,
    FOREIGN KEY (senior_id) REFERENCES students(student_id) ON DELETE CASCADE,
    UNIQUE (request_id, senior_id)
);

-- -----------------------------------------------------------------------------
-- 8. RESOURCES TABLE: Academic notes, cheat sheets, PYQs, and repositories
-- -----------------------------------------------------------------------------
CREATE TABLE resources (
    resource_id INTEGER PRIMARY KEY AUTOINCREMENT,
    uploaded_by INTEGER NOT NULL,
    subject_id INTEGER NOT NULL,
    topic_id INTEGER,
    title VARCHAR(200) NOT NULL,
    type VARCHAR(50) NOT NULL 
        CHECK (type IN ('Notes PDF', 'Handwritten Notes', 'Formula Sheet', 'Cheat Sheet', 'Question Bank', 'Code Repository', 'Video Lecture')),
    link VARCHAR(500) NOT NULL,
    downloads_count INTEGER DEFAULT 0 CHECK (downloads_count >= 0),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (uploaded_by) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (subject_id) REFERENCES subjects(subject_id) ON DELETE CASCADE,
    FOREIGN KEY (topic_id) REFERENCES topics(topic_id) ON DELETE SET NULL
);

-- -----------------------------------------------------------------------------
-- 9. FACULTY TABLE: College professors and instructional staff
-- -----------------------------------------------------------------------------
CREATE TABLE faculty (
    faculty_id INTEGER PRIMARY KEY AUTOINCREMENT,
    name VARCHAR(100) NOT NULL,
    department VARCHAR(50) NOT NULL,
    designation VARCHAR(50) NOT NULL,
    email VARCHAR(100),
    cabin_location VARCHAR(100)
);

-- -----------------------------------------------------------------------------
-- 10. FACULTY_REVIEWS TABLE: Senior advice & crowd-sourced ratings on faculty
-- -----------------------------------------------------------------------------
CREATE TABLE faculty_reviews (
    review_id INTEGER PRIMARY KEY AUTOINCREMENT,
    faculty_id INTEGER NOT NULL,
    student_id INTEGER NOT NULL,
    subject_id INTEGER NOT NULL,
    rating INTEGER NOT NULL CHECK (rating BETWEEN 1 AND 5),
    teaching_style VARCHAR(100),
    exam_strictness VARCHAR(50),
    comment TEXT NOT NULL,
    is_anonymous BOOLEAN DEFAULT 1 CHECK (is_anonymous IN (0, 1)),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (faculty_id) REFERENCES faculty(faculty_id) ON DELETE CASCADE,
    FOREIGN KEY (student_id) REFERENCES students(student_id) ON DELETE CASCADE,
    FOREIGN KEY (subject_id) REFERENCES subjects(subject_id) ON DELETE CASCADE
);

-- -----------------------------------------------------------------------------
-- 11. FEEDBACK TABLE: Post-mentorship 1-to-1 ratings & reviews
-- -----------------------------------------------------------------------------
CREATE TABLE feedback (
    feedback_id INTEGER PRIMARY KEY AUTOINCREMENT,
    connection_id INTEGER UNIQUE NOT NULL,
    rating INTEGER NOT NULL CHECK (rating BETWEEN 1 AND 5),
    clarity_rating INTEGER CHECK (clarity_rating BETWEEN 1 AND 5),
    behavior_rating INTEGER CHECK (behavior_rating BETWEEN 1 AND 5),
    comment TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (connection_id) REFERENCES connections(connection_id) ON DELETE CASCADE
);

-- -----------------------------------------------------------------------------
-- 12. ROADMAPS & ROADMAP_STEPS TABLES: Curated career and academic trajectories
-- -----------------------------------------------------------------------------
CREATE TABLE roadmaps (
    roadmap_id INTEGER PRIMARY KEY AUTOINCREMENT,
    title VARCHAR(150) NOT NULL,
    category VARCHAR(50) NOT NULL,
    description TEXT NOT NULL,
    created_by INTEGER NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (created_by) REFERENCES users(user_id) ON DELETE CASCADE
);

CREATE TABLE roadmap_steps (
    step_id INTEGER PRIMARY KEY AUTOINCREMENT,
    roadmap_id INTEGER NOT NULL,
    step_order INTEGER NOT NULL,
    title VARCHAR(150) NOT NULL,
    description TEXT NOT NULL,
    recommended_duration VARCHAR(50),
    resource_link VARCHAR(500),
    FOREIGN KEY (roadmap_id) REFERENCES roadmaps(roadmap_id) ON DELETE CASCADE
);

-- -----------------------------------------------------------------------------
-- PERFORMANCE OPTIMIZATION: B-Tree Indexes
-- -----------------------------------------------------------------------------
CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_students_user_id ON students(user_id);
CREATE INDEX idx_topics_subject_id ON topics(subject_id);
CREATE INDEX idx_senior_expertise_lookup ON senior_expertise(subject_id, topic_id, senior_id);
CREATE INDEX idx_requests_status_subject ON requests(status, subject_id, topic_id);
CREATE INDEX idx_connections_request_senior ON connections(request_id, senior_id, status);
CREATE INDEX idx_resources_subject_topic ON resources(subject_id, topic_id);
CREATE INDEX idx_faculty_reviews_faculty ON faculty_reviews(faculty_id);
CREATE INDEX idx_feedback_connection ON feedback(connection_id);

