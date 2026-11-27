-- =============================================================================
-- Senior–Junior Connect Platform (CampusMentor)
-- DBMS PBL Database Views (Virtual Tables)
-- =============================================================================

DROP VIEW IF EXISTS vw_top_rated_seniors;
DROP VIEW IF EXISTS vw_active_requests_detail;
DROP VIEW IF EXISTS vw_senior_workload_and_ratings;
DROP VIEW IF EXISTS vw_faculty_leaderboard;
DROP VIEW IF EXISTS vw_subject_resource_stats;

-- -----------------------------------------------------------------------------
-- VIEW 1: vw_top_rated_seniors
-- Purpose: Quickly retrieve verified senior mentors ranked by rating & expertise count
-- Concepts: JOIN, GROUP BY, Aggregate functions (COUNT), ORDER BY
-- -----------------------------------------------------------------------------
CREATE VIEW vw_top_rated_seniors AS
SELECT 
    s.student_id AS senior_id,
    u.user_id,
    u.name AS senior_name,
    u.email,
    s.branch,
    s.semester,
    s.cgpa,
    s.avg_rating,
    s.total_reviews,
    s.is_available,
    s.is_verified,
    COUNT(DISTINCT se.subject_id) AS total_subjects_offered,
    COUNT(DISTINCT se.topic_id) AS total_topics_mastered
FROM students s
INNER JOIN users u ON s.user_id = u.user_id
LEFT JOIN senior_expertise se ON s.student_id = se.senior_id
WHERE u.role = 'senior' AND s.is_verified = 1
GROUP BY s.student_id, u.user_id, u.name, u.email, s.branch, s.semester, s.cgpa, s.avg_rating, s.total_reviews, s.is_available, s.is_verified;

-- -----------------------------------------------------------------------------
-- VIEW 2: vw_active_requests_detail
-- Purpose: Unified view for Juniors and Admins to inspect requests with resolved names
-- Concepts: Multi-table LEFT/INNER JOINs, COALESCE for optional topic names
-- -----------------------------------------------------------------------------
CREATE VIEW vw_active_requests_detail AS
SELECT 
    r.request_id,
    r.category,
    r.title,
    r.description,
    r.status,
    r.preferred_time,
    r.created_at,
    j_stu.student_id AS junior_student_id,
    j_usr.name AS junior_name,
    j_usr.email AS junior_email,
    j_stu.branch AS junior_branch,
    j_stu.semester AS junior_semester,
    sub.subject_id,
    sub.name AS subject_name,
    sub.subject_code,
    t.topic_id,
    COALESCE(t.topic_name, 'Entire Subject Overview') AS topic_name,
    COUNT(c.connection_id) AS total_connections_initiated
FROM requests r
INNER JOIN students j_stu ON r.junior_id = j_stu.student_id
INNER JOIN users j_usr ON j_stu.user_id = j_usr.user_id
INNER JOIN subjects sub ON r.subject_id = sub.subject_id
LEFT JOIN topics t ON r.topic_id = t.topic_id
LEFT JOIN connections c ON r.request_id = c.request_id
GROUP BY 
    r.request_id, r.category, r.title, r.description, r.status, r.preferred_time, r.created_at,
    j_stu.student_id, j_usr.name, j_usr.email, j_stu.branch, j_stu.semester,
    sub.subject_id, sub.name, sub.subject_code, t.topic_id, t.topic_name;

-- -----------------------------------------------------------------------------
-- VIEW 3: vw_senior_workload_and_ratings
-- Purpose: Monitor mentor workload, pending requests, and session completions
-- Concepts: Conditional aggregation using SUM(CASE ...), AVG calculation
-- -----------------------------------------------------------------------------
CREATE VIEW vw_senior_workload_and_ratings AS
SELECT 
    s.student_id AS senior_id,
    u.name AS senior_name,
    s.branch,
    s.is_available,
    COUNT(c.connection_id) AS total_engagements,
    SUM(CASE WHEN c.status = 'PENDING' THEN 1 ELSE 0 END) AS pending_requests_count,
    SUM(CASE WHEN c.status = 'ACCEPTED' THEN 1 ELSE 0 END) AS active_sessions_count,
    SUM(CASE WHEN c.status = 'COMPLETED' THEN 1 ELSE 0 END) AS completed_sessions_count,
    ROUND(AVG(fb.rating), 2) AS calculated_feedback_average
FROM students s
INNER JOIN users u ON s.user_id = u.user_id
LEFT JOIN connections c ON s.student_id = c.senior_id
LEFT JOIN feedback fb ON c.connection_id = fb.connection_id
WHERE u.role = 'senior'
GROUP BY s.student_id, u.name, s.branch, s.is_available;

-- -----------------------------------------------------------------------------
-- VIEW 4: vw_faculty_leaderboard
-- Purpose: Provide students with aggregated faculty teaching ratings & review counts
-- Concepts: Aggregate functions (AVG, COUNT), ROUND, HAVING
-- -----------------------------------------------------------------------------
CREATE VIEW vw_faculty_leaderboard AS
SELECT 
    f.faculty_id,
    f.name AS faculty_name,
    f.department,
    f.designation,
    COUNT(fr.review_id) AS review_count,
    ROUND(AVG(fr.rating), 2) AS average_rating,
    MAX(fr.created_at) AS last_reviewed_at
FROM faculty f
LEFT JOIN faculty_reviews fr ON f.faculty_id = fr.faculty_id
GROUP BY f.faculty_id, f.name, f.department, f.designation;

-- -----------------------------------------------------------------------------
-- VIEW 5: vw_subject_resource_stats
-- Purpose: Academic inventory analysis for library and PBL evaluation
-- Concepts: Multi-table JOINs, SUM, COUNT
-- -----------------------------------------------------------------------------
CREATE VIEW vw_subject_resource_stats AS
SELECT 
    s.subject_id,
    s.subject_code,
    s.name AS subject_name,
    s.semester,
    s.branch,
    COUNT(r.resource_id) AS total_resources,
    COALESCE(SUM(r.downloads_count), 0) AS total_downloads,
    COUNT(DISTINCT r.uploaded_by) AS unique_contributors
FROM subjects s
LEFT JOIN resources r ON s.subject_id = r.subject_id
GROUP BY s.subject_id, s.subject_code, s.name, s.semester, s.branch;

