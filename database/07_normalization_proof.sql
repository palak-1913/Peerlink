-- =============================================================================
-- Senior–Junior Connect Platform (CampusMentor)
-- DBMS PBL Normalization Proof & Functional Dependencies
-- Academic Proof: UNF -> 1NF -> 2NF -> 3NF -> BCNF
-- =============================================================================

/*
--------------------------------------------------------------------------------
1. UN-NORMALIZED FORM (UNF) - INITIAL FLAT SPREADSHEET / DOCUMENT
--------------------------------------------------------------------------------
Suppose an un-normalized campus sheet records mentorship activities in a single flat structure:

MentorMenteeSheet(
    user_id, student_name, email, role, branch, semester, cgpa,
    expertise_subjects_and_topics, -- Multi-valued / repeating group! e.g. "DBMS: Normalization, Joins; OS: Scheduling"
    request_id, req_title, req_category, req_subject, req_topic,
    senior_id, connection_status, meeting_venue,
    feedback_rating, feedback_comment,
    faculty_id, faculty_name, faculty_dept, faculty_rating
)

Anomalies in UNF:
- Insertion Anomaly: Cannot register a new subject or faculty without a student request.
- Update Anomaly: If student changes their email, hundreds of rows must be updated.
- Deletion Anomaly: If a request is deleted, we lose the faculty or subject info completely.
- Multi-valued attributes: Comma-separated topics violate atomic values.

--------------------------------------------------------------------------------
2. FIRST NORMAL FORM (1NF) - ATOMICITY & NO REPEATING GROUPS
--------------------------------------------------------------------------------
Condition for 1NF:
- All attribute values must be atomic (no arrays, lists, or composite fields).
- Each record must have a unique identifier (Primary Key).

Step 1: Eliminate repeating group 'expertise_subjects_and_topics' and split multi-valued attributes into separate rows.
Composite Candidate Key: (user_id, subject_id, topic_id, request_id)

Functional Dependencies (FDs) identified:
FD1: user_id -> student_name, email, role
FD2: user_id -> branch, semester, cgpa
FD3: (student_id, subject_id, topic_id) -> proficiency_level
FD4: request_id -> junior_id, category, subject_id, topic_id, req_title, req_status
FD5: (request_id, senior_id) -> connection_status, meeting_venue, accepted_at
FD6: connection_id -> feedback_rating, feedback_comment
FD7: faculty_id -> faculty_name, faculty_dept
FD8: (faculty_id, student_id) -> faculty_rating, faculty_review_comment
FD9: subject_id -> subject_name, subject_code, semester, branch
FD10: topic_id -> subject_id, topic_name

Violation of 2NF:
In 1NF with composite primary key (user_id, subject_id, topic_id, request_id):
- FD1 (user_id -> student_name, email) depends on ONLY PART of the primary key!
- This is a PARTIAL DEPENDENCY.

--------------------------------------------------------------------------------
3. SECOND NORMAL FORM (2NF) - REMOVAL OF PARTIAL DEPENDENCIES
--------------------------------------------------------------------------------
Condition for 2NF:
- Must be in 1NF.
- No non-prime attribute is functionally dependent on any proper subset of any candidate key.
  (All non-prime attributes must depend on the WHOLE primary key).

Decomposition:
Split relations based on the determinant subsets:
R1: Users(user_id, name, email, password_hash, role)
R2: Students(student_id, user_id, branch, semester, year_of_study, bio, cgpa, is_available)
R3: Subjects(subject_id, subject_code, name, semester, branch)
R4: Topics(topic_id, subject_id, topic_name)
R5: Senior_Expertise(expertise_id, senior_id, subject_id, topic_id, proficiency_level)
R6: Requests(request_id, junior_id, category, subject_id, topic_id, title, description, status)
R7: Connections(connection_id, request_id, senior_id, status, meeting_link_or_venue)
R8: Feedback(feedback_id, connection_id, rating, clarity_rating, comment)
R9: Faculty(faculty_id, name, department, designation)
R10: Faculty_Reviews(review_id, faculty_id, student_id, subject_id, rating, comment)

Proof:
In each relation, every non-prime attribute depends on the ENTIRE primary key of that table.
No partial dependencies exist. Hence, Schema is in 2NF.

--------------------------------------------------------------------------------
4. THIRD NORMAL FORM (3NF) - REMOVAL OF TRANSITIVE DEPENDENCIES
--------------------------------------------------------------------------------
Condition for 3NF:
- Must be in 2NF.
- For every non-trivial functional dependency X -> Y:
    EITHER X is a Super Key,
    OR Y is a Prime Attribute (member of a candidate key).
- In informal terms: No non-prime attribute transitively depends on another non-prime attribute (X -> Z via X -> Y and Y -> Z).

Examination of Relations:
1. Students Table:
   user_id is unique key; student_id is PK.
   student_id -> user_id, branch, semester, cgpa.
   All non-prime attributes depend ONLY on student_id. No transitive dependencies.
2. Topics Table:
   topic_id -> subject_id, topic_name.
   (subject_id -> subject_name is decoupled into Subjects table). No transitive dependency inside Topics!
3. Feedback Table:
   feedback_id -> connection_id, rating, comment.
   connection_id -> request_id, senior_id is decoupled into Connections table.
4. Requests Table:
   request_id -> junior_id, subject_id, topic_id, status.
   No transitive relationships among non-prime attributes.

Conclusion:
Every functional dependency X -> Y satisfies the condition that X is a super key.
Therefore, the schema is strictly in 3NF.

--------------------------------------------------------------------------------
5. BOYCE-CODD NORMAL FORM (BCNF) - STRICT DETERMINANT SUPER-KEY RULE
--------------------------------------------------------------------------------
Condition for BCNF:
- A relation R is in BCNF if for every functional dependency X -> Y, X is a SUPER KEY.
  (Even if Y is a prime attribute).

Evaluation:
Consider Senior_Expertise table:
Candidate Key 1: (senior_id, subject_id, topic_id)
Candidate Key 2: (expertise_id)
Dependencies:
- expertise_id -> senior_id, subject_id, topic_id, proficiency_level (expertise_id is Super Key)
- (senior_id, subject_id, topic_id) -> proficiency_level, expertise_id ((senior_id, subject_id, topic_id) is Super Key)
Since EVERY determinant X is a Super Key, Senior_Expertise is in BCNF.

Consider Connections table:
Candidate Key 1: (request_id, senior_id)
Candidate Key 2: (connection_id)
Dependencies:
- connection_id -> request_id, senior_id, status (connection_id is Super Key)
- (request_id, senior_id) -> connection_id, status ((request_id, senior_id) is Super Key)
Every determinant is a Super Key. Hence in BCNF.

Consider Feedback table:
- connection_id is UNIQUE (1:1 with feedback)
- feedback_id is PK
- feedback_id -> connection_id, rating
- connection_id -> feedback_id, rating
Both determinants are Candidate Keys. Hence in BCNF.

PROPERTIES ACHIEVED:
1. Lossless Join Decomposition:
   R1 ⨝ R2 ⨝ ... ⨝ Rn = R (Guaranteed because relations join on Primary/Foreign Keys).
2. Dependency Preservation:
   All identified functional dependencies FD1 through FD10 are preserved across the tables.
3. Zero Redundancy & Anomaly-Free.
*/

