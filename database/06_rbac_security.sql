-- =============================================================================
-- Senior–Junior Connect Platform (CampusMentor)
-- DBMS PBL Role-Based Access Control (RBAC & DCL Security)
-- Demonstrates: CREATE USER, CREATE ROLE, GRANT, REVOKE, View Encapsulation
-- =============================================================================

-- -----------------------------------------------------------------------------
-- 1. DEFINE DATABASE ROLES
-- -----------------------------------------------------------------------------
DROP ROLE IF EXISTS role_junior;
DROP ROLE IF EXISTS role_senior;
DROP ROLE IF EXISTS role_admin;

CREATE ROLE role_junior;
CREATE ROLE role_senior;
CREATE ROLE role_admin;

-- -----------------------------------------------------------------------------
-- 2. GRANT PERMISSIONS TO JUNIOR ROLE
-- Juniors can browse catalog, create requests, read resources, submit feedback
-- -----------------------------------------------------------------------------
-- Read-only access to academic catalog & directory
GRANT SELECT ON subjects TO role_junior;
GRANT SELECT ON topics TO role_junior;
GRANT SELECT ON resources TO role_junior;
GRANT SELECT ON roadmaps TO role_junior;
GRANT SELECT ON roadmap_steps TO role_junior;
GRANT SELECT ON faculty TO role_junior;
GRANT SELECT ON faculty_reviews TO role_junior;

-- Read-only access via security view (hides private senior columns like phone/email hash)
GRANT SELECT ON vw_top_rated_seniors TO role_junior;

-- Write access to requests & connections
GRANT SELECT, INSERT, UPDATE ON requests TO role_junior;
GRANT SELECT, INSERT ON connections TO role_junior;
GRANT SELECT, INSERT ON feedback TO role_junior;

-- -----------------------------------------------------------------------------
-- 3. GRANT PERMISSIONS TO SENIOR ROLE
-- Seniors can manage their expertise, accept connections, upload resources, create roadmaps
-- -----------------------------------------------------------------------------
GRANT SELECT ON subjects TO role_senior;
GRANT SELECT ON topics TO role_senior;
GRANT SELECT, INSERT, UPDATE, DELETE ON senior_expertise TO role_senior;
GRANT SELECT ON requests TO role_senior;
GRANT SELECT, UPDATE ON connections TO role_senior;
GRANT SELECT, INSERT, UPDATE ON resources TO role_senior;
GRANT SELECT, INSERT, UPDATE ON roadmaps TO role_senior;
GRANT SELECT, INSERT, UPDATE ON roadmap_steps TO role_senior;
GRANT SELECT, INSERT ON faculty_reviews TO role_senior;
GRANT SELECT ON feedback TO role_senior;
GRANT SELECT ON vw_senior_workload_and_ratings TO role_senior;

-- -----------------------------------------------------------------------------
-- 4. GRANT PERMISSIONS TO ADMIN ROLE
-- Admins have administrative oversight, auditing, and verification controls
-- -----------------------------------------------------------------------------
GRANT ALL PRIVILEGES ON users TO role_admin;
GRANT ALL PRIVILEGES ON students TO role_admin;
GRANT ALL PRIVILEGES ON subjects TO role_admin;
GRANT ALL PRIVILEGES ON topics TO role_admin;
GRANT ALL PRIVILEGES ON senior_expertise TO role_admin;
GRANT ALL PRIVILEGES ON requests TO role_admin;
GRANT ALL PRIVILEGES ON connections TO role_admin;
GRANT ALL PRIVILEGES ON resources TO role_admin;
GRANT ALL PRIVILEGES ON faculty TO role_admin;
GRANT ALL PRIVILEGES ON faculty_reviews TO role_admin;
GRANT ALL PRIVILEGES ON feedback TO role_admin;
GRANT ALL PRIVILEGES ON roadmaps TO role_admin;
GRANT ALL PRIVILEGES ON roadmap_steps TO role_admin;

-- -----------------------------------------------------------------------------
-- 5. CREATE USERS AND ASSIGN ROLES
-- -----------------------------------------------------------------------------
CREATE USER IF NOT EXISTS 'campus_junior_user'@'localhost' IDENTIFIED BY 'JuniorSecure#2026';
CREATE USER IF NOT EXISTS 'campus_senior_user'@'localhost' IDENTIFIED BY 'SeniorMentor#2026';
CREATE USER IF NOT EXISTS 'campus_admin_user'@'localhost' IDENTIFIED BY 'AdminRoot#2026';

GRANT role_junior TO 'campus_junior_user'@'localhost';
GRANT role_senior TO 'campus_senior_user'@'localhost';
GRANT role_admin TO 'campus_admin_user'@'localhost';

SET DEFAULT ROLE role_junior TO 'campus_junior_user'@'localhost';
SET DEFAULT ROLE role_senior TO 'campus_senior_user'@'localhost';
SET DEFAULT ROLE role_admin TO 'campus_admin_user'@'localhost';

-- -----------------------------------------------------------------------------
-- 6. AUDIT & REVOKE DEMONSTRATION
-- Showing principle of least privilege: Revoke DROP permission from juniors
-- -----------------------------------------------------------------------------
REVOKE DELETE ON requests FROM role_junior;

FLUSH PRIVILEGES;

