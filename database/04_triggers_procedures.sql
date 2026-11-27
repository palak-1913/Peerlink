-- =============================================================================
-- Senior–Junior Connect Platform (CampusMentor)
-- DBMS PBL Stored Procedures, Functions, Triggers & ACID Transactions
-- (Compatible with MySQL 8.0+; corresponding SQLite logic provided in Python DB engine)
-- =============================================================================

DELIMITER $$

-- -----------------------------------------------------------------------------
-- 1. STORED FUNCTION: fn_calculate_senior_score
-- Purpose: Deterministic mathematical scoring for matching seniors with requests
-- Formula: (topic_match * 5) + (subject_match * 3) + (avg_rating * 2) + (availability * 2)
-- -----------------------------------------------------------------------------
DROP FUNCTION IF EXISTS fn_calculate_senior_score$$
CREATE FUNCTION fn_calculate_senior_score(
    p_senior_id INT,
    p_subject_id INT,
    p_topic_id INT
) 
RETURNS DECIMAL(6,2)
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_topic_match INT DEFAULT 0;
    DECLARE v_subject_match INT DEFAULT 0;
    DECLARE v_avg_rating DECIMAL(3,2) DEFAULT 0.0;
    DECLARE v_is_available INT DEFAULT 0;
    DECLARE v_cgpa DECIMAL(3,2) DEFAULT 0.0;
    DECLARE v_score DECIMAL(6,2) DEFAULT 0.0;

    -- Check if senior has expertise in exact topic
    SELECT COUNT(*) INTO v_topic_match
    FROM senior_expertise
    WHERE senior_id = p_senior_id 
      AND subject_id = p_subject_id 
      AND (topic_id = p_topic_id AND p_topic_id IS NOT NULL);

    -- Check if senior has general subject expertise
    SELECT COUNT(*) INTO v_subject_match
    FROM senior_expertise
    WHERE senior_id = p_senior_id 
      AND subject_id = p_subject_id;

    -- Fetch rating, availability and CGPA
    SELECT COALESCE(avg_rating, 0.0), is_available, COALESCE(cgpa, 0.0)
    INTO v_avg_rating, v_is_available, v_cgpa
    FROM students
    WHERE student_id = p_senior_id;

    -- Apply weighted formula
    SET v_score = (v_topic_match * 5.0) 
                + (CASE WHEN v_subject_match > 0 THEN 3.0 ELSE 0.0 END) 
                + (v_avg_rating * 2.0) 
                + (v_is_available * 2.0)
                + (v_cgpa / 5.0);

    RETURN v_score;
END$$

-- -----------------------------------------------------------------------------
-- 2. STORED PROCEDURE: sp_match_seniors
-- Purpose: Ranks all eligible seniors for a given request_id using ranking query
-- -----------------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_match_seniors$$
CREATE PROCEDURE sp_match_seniors(IN p_request_id INT)
BEGIN
    DECLARE v_subject_id INT;
    DECLARE v_topic_id INT;

    -- Fetch target subject and topic from the request
    SELECT subject_id, topic_id 
    INTO v_subject_id, v_topic_id
    FROM requests 
    WHERE request_id = p_request_id;

    -- Query seniors with ranking score, details, and expertise
    SELECT 
        s.student_id AS senior_id,
        u.name AS senior_name,
        u.email AS senior_email,
        s.branch,
        s.semester,
        s.cgpa,
        s.avg_rating,
        s.total_reviews,
        s.is_available,
        s.bio,
        se.proficiency_level,
        fn_calculate_senior_score(s.student_id, v_subject_id, v_topic_id) AS match_score
    FROM students s
    INNER JOIN users u ON s.user_id = u.user_id
    INNER JOIN senior_expertise se ON s.student_id = se.senior_id
    WHERE u.role = 'senior' 
      AND s.is_verified = 1
      AND se.subject_id = v_subject_id
      AND (se.topic_id = v_topic_id OR se.topic_id IS NULL OR v_topic_id IS NULL)
    GROUP BY s.student_id, u.name, u.email, s.branch, s.semester, s.cgpa, s.avg_rating, s.total_reviews, s.is_available, s.bio, se.proficiency_level
    ORDER BY match_score DESC, s.avg_rating DESC, s.cgpa DESC
    LIMIT 10;
END$$

-- -----------------------------------------------------------------------------
-- 3. STORED PROCEDURE & ACID TRANSACTION: sp_accept_connection_transaction
-- Demonstrates Atomicity, Consistency, Isolation, Durability (ACID)
-- Updates connection, marks request as IN_PROGRESS, and validates state
-- -----------------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_accept_connection_transaction$$
CREATE PROCEDURE sp_accept_connection_transaction(
    IN p_connection_id INT,
    IN p_senior_id INT,
    IN p_venue_link VARCHAR(255),
    OUT p_status_code VARCHAR(20),
    OUT p_message VARCHAR(255)
)
BEGIN
    DECLARE v_request_id INT;
    DECLARE v_current_status VARCHAR(20);

    -- Exception Handler: Rollback on any SQL error
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_status_code = 'ERROR';
        SET p_message = 'Transaction aborted: Database error encountered during connection acceptance.';
    END;

    -- Start ACID Transaction
    START TRANSACTION;

    -- 1. Validate connection existence and lock row for update (Pessimistic Concurrency)
    SELECT request_id, status 
    INTO v_request_id, v_current_status
    FROM connections
    WHERE connection_id = p_connection_id AND senior_id = p_senior_id
    FOR UPDATE;

    IF v_request_id IS NULL THEN
        ROLLBACK;
        SET p_status_code = 'NOT_FOUND';
        SET p_message = 'Error: Connection request does not exist or unauthorized senior.';
    ELSEIF v_current_status != 'PENDING' THEN
        ROLLBACK;
        SET p_status_code = 'INVALID_STATE';
        SET p_message = CONCAT('Error: Connection is already in status ', v_current_status);
    ELSE
        -- 2. Update Connection record
        UPDATE connections
        SET status = 'ACCEPTED',
            meeting_link_or_venue = p_venue_link,
            accepted_at = CURRENT_TIMESTAMP
        WHERE connection_id = p_connection_id;

        -- 3. Update Request status to IN_PROGRESS
        UPDATE requests
        SET status = 'IN_PROGRESS'
        WHERE request_id = v_request_id;

        -- Commit Transaction
        COMMIT;
        SET p_status_code = 'SUCCESS';
        SET p_message = 'Transaction committed: Connection accepted and session scheduled successfully.';
    END IF;
END$$

-- -----------------------------------------------------------------------------
-- 4. TRIGGER: trg_after_feedback_insert
-- Purpose: Automatically re-computes and caches senior's avg_rating and total_reviews
-- -----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_after_feedback_insert$$
CREATE TRIGGER trg_after_feedback_insert
AFTER INSERT ON feedback
FOR EACH ROW
BEGIN
    DECLARE v_senior_id INT;
    DECLARE v_new_avg DECIMAL(3,2);
    DECLARE v_review_count INT;

    -- Locate senior for this connection
    SELECT c.senior_id INTO v_senior_id
    FROM connections c
    WHERE c.connection_id = NEW.connection_id;

    -- Calculate fresh aggregated metrics
    SELECT 
        ROUND(AVG(fb.rating), 2),
        COUNT(fb.feedback_id)
    INTO v_new_avg, v_review_count
    FROM feedback fb
    INNER JOIN connections c ON fb.connection_id = c.connection_id
    WHERE c.senior_id = v_senior_id;

    -- Update senior student cache
    UPDATE students
    SET avg_rating = COALESCE(v_new_avg, 0.0),
        total_reviews = COALESCE(v_review_count, 0)
    WHERE student_id = v_senior_id;
END$$

-- -----------------------------------------------------------------------------
-- 5. TRIGGER: trg_after_connection_completed
-- Purpose: Auto-marks request as RESOLVED when session completes
-- -----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_after_connection_completed$$
CREATE TRIGGER trg_after_connection_completed
AFTER UPDATE ON connections
FOR EACH ROW
BEGIN
    IF NEW.status = 'COMPLETED' AND OLD.status != 'COMPLETED' THEN
        UPDATE requests
        SET status = 'RESOLVED'
        WHERE request_id = NEW.request_id;
    END IF;
END$$

DELIMITER ;

