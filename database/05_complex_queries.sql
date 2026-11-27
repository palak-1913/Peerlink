-- =============================================================================
-- Senior–Junior Connect Platform (CampusMentor)
-- DBMS PBL Complex Queries Showcase (for Viva & Project Demonstration)
-- Demonstrates: Joins, Subqueries, Aggregations, Window Functions, Set Operations
-- =============================================================================

-- -----------------------------------------------------------------------------
-- QUERY 1: Multi-Table Ranked Senior Matching Query (Core Project Query)
-- Joins: Students, Users, Senior_Expertise, Subjects, Topics
-- Features: Computed ranking score, GROUP BY, ORDER BY, LIMIT
-- -----------------------------------------------------------------------------
SELECT 
    s.student_id,
    u.name AS senior_name,
    s.branch,
    s.semester,
    s.cgpa,
    s.avg_rating,
    s.total_reviews,
    s.is_available,
    se.proficiency_level,
    (
        (CASE WHEN se.topic_id = 2 THEN 5.0 ELSE 0.0 END) +
        (CASE WHEN se.subject_id = 1 THEN 3.0 ELSE 0.0 END) +
        (s.avg_rating * 2.0) +
        (CASE WHEN s.is_available = 1 THEN 2.0 ELSE 0.0 END) +
        (s.cgpa / 5.0)
    ) AS calculated_match_score
FROM students s
INNER JOIN users u ON s.user_id = u.user_id
INNER JOIN senior_expertise se ON s.student_id = se.senior_id
WHERE se.subject_id = 1 
  AND (se.topic_id = 2 OR se.topic_id IS NULL)
  AND s.is_verified = 1
ORDER BY calculated_match_score DESC, s.avg_rating DESC;

-- -----------------------------------------------------------------------------
-- QUERY 2: Window Function - Senior Rank per Branch (RANK() & DENSE_RANK())
-- Features: PARTITION BY branch ORDER BY avg_rating DESC
-- -----------------------------------------------------------------------------
SELECT 
    s.student_id,
    u.name AS senior_name,
    s.branch,
    s.cgpa,
    s.avg_rating,
    s.total_reviews,
    RANK() OVER (PARTITION BY s.branch ORDER BY s.avg_rating DESC, s.cgpa DESC) AS branch_rank,
    DENSE_RANK() OVER (ORDER BY s.avg_rating DESC) AS overall_institute_rank
FROM students s
INNER JOIN users u ON s.user_id = u.user_id
WHERE u.role = 'senior' AND s.is_verified = 1;

-- -----------------------------------------------------------------------------
-- QUERY 3: Aggregation with HAVING - High Demand Subjects
-- Features: INNER JOIN, COUNT, HAVING filter on aggregate value
-- -----------------------------------------------------------------------------
SELECT 
    sub.subject_code,
    sub.name AS subject_name,
    sub.branch,
    COUNT(r.request_id) AS total_junior_requests,
    COUNT(DISTINCT r.junior_id) AS distinct_juniors_asking
FROM subjects sub
INNER JOIN requests r ON sub.subject_id = r.subject_id
GROUP BY sub.subject_id, sub.subject_code, sub.name, sub.branch
HAVING COUNT(r.request_id) >= 1
ORDER BY total_junior_requests DESC;

-- -----------------------------------------------------------------------------
-- QUERY 4: Correlated Subquery - Seniors with Rating Above their Branch Average
-- Features: Subquery referencing outer query table alias (s_outer.branch)
-- -----------------------------------------------------------------------------
SELECT 
    s_outer.student_id,
    u.name AS senior_name,
    s_outer.branch,
    s_outer.avg_rating,
    (
        SELECT ROUND(AVG(s_inner.avg_rating), 2)
        FROM students s_inner
        WHERE s_inner.branch = s_outer.branch
    ) AS branch_average_rating
FROM students s_outer
INNER JOIN users u ON s_outer.user_id = u.user_id
WHERE u.role = 'senior'
  AND s_outer.avg_rating > (
      SELECT AVG(s_inner.avg_rating)
      FROM students s_inner
      WHERE s_inner.branch = s_outer.branch
  );

-- -----------------------------------------------------------------------------
-- QUERY 5: LEFT OUTER JOIN with NULL checking - Unmentored Requests
-- Features: Finds junior requests that have never received any connection request
-- -----------------------------------------------------------------------------
SELECT 
    r.request_id,
    r.title,
    r.category,
    sub.name AS subject_name,
    u.name AS junior_name,
    r.created_at
FROM requests r
INNER JOIN subjects sub ON r.subject_id = sub.subject_id
INNER JOIN students s ON r.junior_id = s.student_id
INNER JOIN users u ON s.user_id = u.user_id
LEFT JOIN connections c ON r.request_id = c.request_id
WHERE c.connection_id IS NULL;

-- -----------------------------------------------------------------------------
-- QUERY 6: Subquery with EXISTS - Faculty reviewed by top-performing seniors
-- Features: EXISTS with correlated inner join
-- -----------------------------------------------------------------------------
SELECT 
    f.faculty_id,
    f.name AS faculty_name,
    f.department,
    f.designation
FROM faculty f
WHERE EXISTS (
    SELECT 1 
    FROM faculty_reviews fr
    INNER JOIN students s ON fr.student_id = s.student_id
    WHERE fr.faculty_id = f.faculty_id 
      AND s.cgpa >= 9.0
);

-- -----------------------------------------------------------------------------
-- QUERY 7: Conditional Aggregation & Pivot Simulation (Senior Availability Status)
-- Features: SUM(CASE ...), COUNT, percentage calculation
-- -----------------------------------------------------------------------------
SELECT 
    branch,
    COUNT(student_id) AS total_seniors,
    SUM(CASE WHEN is_available = 1 THEN 1 ELSE 0 END) AS available_seniors,
    SUM(CASE WHEN is_available = 0 THEN 1 ELSE 0 END) AS busy_seniors,
    ROUND(
        (SUM(CASE WHEN is_available = 1 THEN 1.0 ELSE 0.0 END) / COUNT(student_id)) * 100, 
        1
    ) AS availability_percentage
FROM students s
INNER JOIN users u ON s.user_id = u.user_id
WHERE u.role = 'senior'
GROUP BY branch;

-- -----------------------------------------------------------------------------
-- QUERY 8: Complex 5-Table Join - Full Feedback and Engagement Audit Trail
-- Features: Users, Students, Requests, Connections, Feedback
-- -----------------------------------------------------------------------------
SELECT 
    c.connection_id,
    r.title AS request_title,
    sub.name AS subject_name,
    junior_user.name AS mentee_junior,
    senior_user.name AS mentor_senior,
    c.status AS session_status,
    c.meeting_link_or_venue,
    fb.rating AS student_rating,
    fb.clarity_rating,
    fb.behavior_rating,
    fb.comment AS review_text
FROM connections c
INNER JOIN requests r ON c.request_id = r.request_id
INNER JOIN subjects sub ON r.subject_id = sub.subject_id
INNER JOIN students j_stu ON r.junior_id = j_stu.student_id
INNER JOIN users junior_user ON j_stu.user_id = junior_user.user_id
INNER JOIN students s_stu ON c.senior_id = s_stu.student_id
INNER JOIN users senior_user ON s_stu.user_id = senior_user.user_id
LEFT JOIN feedback fb ON c.connection_id = fb.connection_id
ORDER BY c.created_at DESC;

-- -----------------------------------------------------------------------------
-- QUERY 9: Set Operation (UNION) - Combined Active Academic Engagements
-- Features: UNION of requests and resources for holistic platform activity
-- -----------------------------------------------------------------------------
SELECT 
    'Junior Request' AS activity_type,
    r.title AS item_title,
    sub.name AS subject_name,
    u.name AS initiated_by,
    r.created_at AS activity_timestamp
FROM requests r
INNER JOIN subjects sub ON r.subject_id = sub.subject_id
INNER JOIN students s ON r.junior_id = s.student_id
INNER JOIN users u ON s.user_id = u.user_id

UNION ALL

SELECT 
    'Resource Upload' AS activity_type,
    res.title AS item_title,
    sub.name AS subject_name,
    u.name AS initiated_by,
    res.created_at AS activity_timestamp
FROM resources res
INNER JOIN subjects sub ON res.subject_id = sub.subject_id
INNER JOIN users u ON res.uploaded_by = u.user_id
ORDER BY activity_timestamp DESC
LIMIT 10;

