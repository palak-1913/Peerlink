-- =============================================================================
-- Senior–Junior Connect Platform (CampusMentor)
-- DBMS PBL Comprehensive Seed Data (50+ Records)
-- =============================================================================

-- -----------------------------------------------------------------------------
-- 1. USERS (Admin, Seniors, Juniors)
-- Passwords set to hashed demo string (bcrypt or demo 'pbkdf2:sha256:admin123')
-- -----------------------------------------------------------------------------
INSERT INTO users (user_id, name, email, password_hash, role, avatar_url) VALUES
-- Admin
(1, 'Admin Controller', 'admin@campus.edu', 'pbkdf2:demo_admin_hash', 'admin', 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=150'),

-- Seniors (Mentors)
(2, 'Aarav Sharma', 'aarav.sharma@campus.edu', 'pbkdf2:demo_pass_hash', 'senior', 'https://images.unsplash.com/photo-1539571696357-5a69c17a67c6?w=150'),
(3, 'Priya Patel', 'priya.patel@campus.edu', 'pbkdf2:demo_pass_hash', 'senior', 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=150'),
(4, 'Rohan Verma', 'rohan.verma@campus.edu', 'pbkdf2:demo_pass_hash', 'senior', 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=150'),
(5, 'Sneha Kulkarni', 'sneha.kulkarni@campus.edu', 'pbkdf2:demo_pass_hash', 'senior', 'https://images.unsplash.com/photo-1517841905240-472988babdf9?w=150'),
(6, 'Vikram Aditya', 'vikram.aditya@campus.edu', 'pbkdf2:demo_pass_hash', 'senior', 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=150'),
(7, 'Ananya Iyer', 'ananya.iyer@campus.edu', 'pbkdf2:demo_pass_hash', 'senior', 'https://images.unsplash.com/photo-1524504388940-b1c1722653e1?w=150'),
(8, 'Kabir Mehta', 'kabir.mehta@campus.edu', 'pbkdf2:demo_pass_hash', 'senior', 'https://images.unsplash.com/photo-1522075469751-3a6694fb2f61?w=150'),

-- Juniors (Seekers)
(9, 'Nikhil Gupta', 'nikhil.gupta@campus.edu', 'pbkdf2:demo_pass_hash', 'junior', 'https://images.unsplash.com/photo-1506794778202-cad84cf45f1d?w=150'),
(10, 'Ishita Deshmukh', 'ishita.deshmukh@campus.edu', 'pbkdf2:demo_pass_hash', 'junior', 'https://images.unsplash.com/photo-1544005313-94ddf0286df2?w=150'),
(11, 'Aryan Singhania', 'aryan.singhania@campus.edu', 'pbkdf2:demo_pass_hash', 'junior', 'https://images.unsplash.com/photo-1519085360753-af0119f7cbe7?w=150'),
(12, 'Tanvi Joshi', 'tanvi.joshi@campus.edu', 'pbkdf2:demo_pass_hash', 'junior', 'https://images.unsplash.com/photo-1517841905240-472988babdf9?w=150'),
(13, 'Rahul Nair', 'rahul.nair@campus.edu', 'pbkdf2:demo_pass_hash', 'junior', 'https://images.unsplash.com/photo-1492562080023-ab3db95bfbce?w=150'),
(14, 'Meera Reddy', 'meera.reddy@campus.edu', 'pbkdf2:demo_pass_hash', 'junior', 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=150'),
(15, 'Aditya Choudhary', 'aditya.c@campus.edu', 'pbkdf2:demo_pass_hash', 'junior', 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=150');

-- -----------------------------------------------------------------------------
-- 2. STUDENTS (Senior Mentors: IDs 1..7, Junior Mentees: IDs 8..14)
-- -----------------------------------------------------------------------------
INSERT INTO students (student_id, user_id, branch, semester, year_of_study, bio, cgpa, is_available, is_verified, avg_rating, total_reviews) VALUES
-- Seniors (Sem 6 & 8)
(1, 2, 'Computer Science', 8, 4, 'Placed at Amazon (SDE-1). Passionate about DBMS internals, SQL optimization, and Distributed Systems.', 9.45, 1, 1, 4.90, 18),
(2, 3, 'Information Technology', 8, 4, 'Upcoming Microsoft SWE. Strong in DSA, System Design, and DBMS Normalization & Transactions.', 9.62, 1, 1, 4.85, 14),
(3, 4, 'Computer Science', 6, 3, 'Core Systems enthusiast. Research in OS Process Scheduling and Database Indexing algorithms.', 8.90, 1, 1, 4.75, 9),
(4, 5, 'AI & Data Science', 6, 3, 'Specializing in SQL analytics, ETL pipelines, and Machine Learning. Always ready to guide juniors.', 9.15, 1, 1, 4.80, 11),
(5, 6, 'Computer Science', 8, 4, 'Competitive programmer (Candidate Master on Codeforces) & Full Stack Developer.', 8.70, 0, 1, 4.60, 8),
(6, 7, 'Information Technology', 6, 3, 'Tutor for Computer Networks and Web Architectures. Love simplifying tough theoretical concepts.', 9.30, 1, 1, 4.95, 15),
(7, 8, 'Computer Science', 8, 4, 'Placed at Cisco. Computer Networks & Linux guru. Passionate about faculty guide suggestions.', 8.55, 1, 0, 4.50, 5),

-- Juniors (Sem 2 & 4)
(8, 9, 'Computer Science', 4, 2, '2nd year CSE student currently tackling DBMS and OS. Looking for mentor on Normalization and Joins.', 8.40, 1, 1, 0.00, 0),
(9, 10, 'Information Technology', 4, 2, 'Curious learner aiming for product company internships. Need guidance on Data Structures.', 8.85, 1, 1, 0.00, 0),
(10, 11, 'Computer Science', 4, 2, 'Passionate about backend engineering. Seeking assistance with complex SQL queries and PBL.', 7.95, 1, 1, 0.00, 0),
(11, 12, 'AI & Data Science', 2, 1, '1st year student seeking faculty suggestions for Sem 2 and engineering math tips.', 8.60, 1, 1, 0.00, 0),
(12, 13, 'Computer Science', 4, 2, 'Struggling with Operating System concurrency and Deadlock problems. Need clear notes.', 7.80, 1, 1, 0.00, 0),
(13, 14, 'Information Technology', 2, 1, 'Freshman eager to explore open source and roadmap for 1st year students.', 8.25, 1, 1, 0.00, 0),
(14, 15, 'Computer Science', 4, 2, 'Preparing for technical interviews. Need roadmap review from a placed senior.', 8.10, 1, 1, 0.00, 0);

-- -----------------------------------------------------------------------------
-- 3. SUBJECTS (Core Engineering Curriculum)
-- -----------------------------------------------------------------------------
INSERT INTO subjects (subject_id, subject_code, name, semester, branch, description) VALUES
(1, 'CS401', 'Database Management Systems', 4, 'Computer Science', 'Relational models, Normalization, SQL, Transactions, Indexing, and NoSQL fundamentals.'),
(2, 'CS402', 'Operating Systems', 4, 'Computer Science', 'Process management, Threads, CPU scheduling, Synchronization, Deadlocks, Memory Management.'),
(3, 'CS301', 'Data Structures & Algorithms', 3, 'Computer Science', 'Linear & non-linear data structures, trees, graphs, sorting, searching, DP, greedy techniques.'),
(4, 'CS501', 'Computer Networks', 5, 'Computer Science', 'OSI model, TCP/IP protocol suite, Routing algorithms, Congestion control, Network security.'),
(5, 'IT403', 'Object-Oriented Programming (Java)', 4, 'Information Technology', 'Encapsulation, Inheritance, Polymorphism, Collections framework, Multi-threading in Java.'),
(6, 'CS503', 'Theory of Computation', 5, 'Computer Science', 'Finite Automata, Regular expressions, Context-free grammars, Turing machines, P vs NP.'),
(7, 'MA201', 'Discrete Mathematics', 3, 'Computer Science', 'Set theory, Propositional logic, Combinatorics, Graph theory, Recurrence relations.'),
(8, 'IT502', 'Web Technologies & Frameworks', 5, 'Information Technology', 'HTML5/CSS3, JavaScript ES6+, RESTful APIs, Single-page applications, Full-stack architecture.'),
(9, 'AD601', 'Machine Learning & Analytics', 6, 'AI & Data Science', 'Supervised & unsupervised learning, Regression, Classification, Neural networks, Scikit-learn.'),
(10, 'CS602', 'Software Engineering & Agile', 6, 'Computer Science', 'SDLC models, Agile Scrum, Requirement engineering, Software testing, CI/CD pipelines.');

-- -----------------------------------------------------------------------------
-- 4. TOPICS (Granular decomposition per subject)
-- -----------------------------------------------------------------------------
INSERT INTO topics (topic_id, subject_id, topic_name, description) VALUES
-- DBMS Topics (Subject 1)
(1, 1, 'ER Modeling & Relational Mapping', 'Entities, relationships, cardinality ratios, ER-to-table translation.'),
(2, 1, '1NF, 2NF, 3NF & BCNF Normalization', 'Functional dependencies, lossless decomposition, dependency preservation, normal forms.'),
(3, 1, 'SQL Joins, Subqueries & Aggregations', 'INNER, LEFT, RIGHT, FULL OUTER joins, correlated subqueries, GROUP BY, HAVING.'),
(4, 1, 'Transactions, ACID & Concurrency Control', 'Schedules, serializability, two-phase locking (2PL), deadlock prevention, isolation levels.'),
(5, 1, 'Indexing, B+ Trees & Query Optimization', 'Clustered vs non-clustered indexes, B+ Tree traversal, EXPLAIN plans and query cost.'),
(6, 1, 'Stored Procedures, Triggers & Views', 'Procedural SQL routines, event triggers, updating views, security encapsulation.'),

-- Operating Systems Topics (Subject 2)
(7, 2, 'CPU Scheduling Algorithms', 'FCFS, SJF, Round Robin, Priority Scheduling, Gantt charts and turnaround times.'),
(8, 2, 'Process Synchronization & Semaphores', 'Critical section problem, Peterson algorithm, mutexes, counting semaphores, classic IPC.'),
(9, 2, 'Deadlock Detection & Prevention', 'Banker algorithm, resource allocation graphs, deadlock recovery.'),
(10, 2, 'Virtual Memory & Page Replacement', 'Paging, TLB, FIFO, LRU, Optimal page replacement algorithms.'),

-- DSA Topics (Subject 3)
(11, 3, 'Binary Search Trees & AVL Trees', 'Balanced trees, rotations, range queries, tree traversals.'),
(12, 3, 'Graph Algorithms (BFS, DFS, Dijkstra)', 'Shortest paths, minimum spanning trees (Prim, Kruskal), topological sort.'),
(13, 3, 'Dynamic Programming & Memoization', 'Knapsack problem, Longest Common Subsequence, Grid paths, tabulation.'),

-- Computer Networks Topics (Subject 4)
(14, 4, 'IP Subnetting & Addressing (IPv4/IPv6)', 'Classless inter-domain routing (CIDR), subnet masks, VLSM calculation.'),
(15, 4, 'TCP vs UDP Transport Layer Protocols', 'Three-way handshake, flow control, sliding window protocol, congestion control.');

-- -----------------------------------------------------------------------------
-- 5. SENIOR_EXPERTISE (M:N Mapping: Seniors mastering Subjects & Topics)
-- -----------------------------------------------------------------------------
INSERT INTO senior_expertise (expertise_id, senior_id, subject_id, topic_id, proficiency_level, years_of_experience) VALUES
-- Senior 1 (Aarav Sharma - DBMS specialist)
(1, 1, 1, 2, 'Expert', 3),        -- DBMS Normalization
(2, 1, 1, 3, 'Expert', 3),        -- SQL Joins
(3, 1, 1, 4, 'Advanced', 2),      -- Transactions & ACID
(4, 1, 1, 5, 'Expert', 3),        -- Indexing & B+ Trees
(5, 1, 3, 12, 'Advanced', 2),     -- Graph Algorithms

-- Senior 2 (Priya Patel - DBMS & DSA)
(6, 2, 1, 2, 'Expert', 3),        -- DBMS Normalization
(7, 2, 1, 6, 'Expert', 3),        -- Stored Procedures & Triggers
(8, 2, 3, 11, 'Expert', 3),       -- Binary Trees & AVL
(9, 2, 3, 13, 'Expert', 3),       -- Dynamic Programming

-- Senior 3 (Rohan Verma - OS & Systems)
(10, 3, 2, 7, 'Expert', 2),       -- CPU Scheduling
(11, 3, 2, 8, 'Advanced', 2),     -- Process Synchronization
(12, 3, 2, 9, 'Expert', 2),       -- Deadlocks & Banker Algorithm
(13, 3, 1, 5, 'Intermediate', 2), -- Indexing

-- Senior 4 (Sneha Kulkarni - Data Science & SQL)
(14, 4, 1, 3, 'Expert', 2),       -- SQL Joins & Aggregations
(15, 4, 1, 2, 'Advanced', 2),     -- Normalization
(16, 4, 9, NULL, 'Expert', 2),    -- Machine Learning entire subject

-- Senior 5 (Vikram Aditya - Competitive Coding)
(17, 5, 3, 12, 'Expert', 4),      -- Graph Algorithms
(18, 5, 3, 13, 'Expert', 4),      -- DP
(19, 5, 8, NULL, 'Advanced', 3),  -- Web Tech

-- Senior 6 (Ananya Iyer - Networks & Web)
(20, 6, 4, 14, 'Expert', 3),      -- IP Subnetting
(21, 6, 4, 15, 'Expert', 3),      -- TCP/UDP
(22, 6, 8, NULL, 'Expert', 3),    -- Web Technologies

-- Senior 7 (Kabir Mehta - Networks & Systems)
(23, 7, 4, 14, 'Advanced', 2),    -- Subnetting
(24, 7, 2, 7, 'Advanced', 2);     -- CPU Scheduling

-- -----------------------------------------------------------------------------
-- 6. REQUESTS (Junior queries needing mentor matching)
-- -----------------------------------------------------------------------------
INSERT INTO requests (request_id, junior_id, category, subject_id, topic_id, title, description, status, preferred_time, created_at) VALUES
(1, 8, 'Academic Help', 1, 2, 'Need urgent guidance on 1NF to BCNF Normalization', 'Struggling with finding candidate keys and checking lossless join decomposition for our DBMS PBL assignment.', 'OPEN', 'Weekdays after 5 PM', '2026-11-10 14:30:00'),
(2, 8, 'Notes/Resources', 1, 5, 'B+ Tree Indexing Visual Notes needed', 'Need handwritten notes or quick reference guide on B+ Tree insertion and deletion algorithms.', 'MATCHED', 'Anytime', '2026-11-11 10:15:00'),
(3, 9, 'Academic Help', 3, 12, 'Graph Shortest Path (Dijkstra) intuition', 'Can someone explain Dijkstra algorithm implementation using priority queue in C++?', 'IN_PROGRESS', 'Weekend mornings', '2026-11-12 16:45:00'),
(4, 10, 'Exam Strategy', 2, 7, 'CPU Scheduling numericals for Mid-Terms', 'Need 30-minute session to practice Gantt chart numericals for Preemptive SJF and Round Robin.', 'RESOLVED', 'Friday evening', '2026-11-08 11:20:00'),
(5, 11, 'Faculty Guidance', 1, NULL, 'Faculty recommendation for Sem 4 DBMS Elective', 'Which professor is recommended for Database Internals and Advanced SQL project guidance?', 'RESOLVED', 'Flexible', '2026-11-07 09:00:00'),
(6, 12, 'Academic Help', 2, 9, 'Banker Algorithm safe state calculation', 'How to check if system is in safe state? Need step-by-step example problem solved.', 'OPEN', 'Tuesday 4 PM', '2026-11-13 18:00:00'),
(7, 13, 'Placement/Career', 3, 13, 'Dynamic Programming roadmap for 2nd year', 'How to start DP from scratch? Which 20 standard LeetCode problems should I solve first?', 'OPEN', 'Sunday afternoon', '2026-11-14 12:00:00'),
(8, 14, 'Placement/Career', 1, 3, 'SQL Interview Questions Mock Drill', 'Looking for senior placed at top product company to conduct 30 min mock SQL interview (Window functions, Self Joins).', 'OPEN', 'Saturday 6 PM', '2026-11-14 19:30:00');

-- -----------------------------------------------------------------------------
-- 7. CONNECTIONS (Junior-Senior engagements)
-- -----------------------------------------------------------------------------
INSERT INTO connections (connection_id, request_id, senior_id, status, request_message, senior_reply, meeting_link_or_venue, accepted_at, completed_at, created_at) VALUES
(1, 2, 1, 'ACCEPTED', 'Hi Aarav bhaiya, saw your high rating in DBMS. Would love your B+ Tree notes.', 'Sure Nikhil! Happy to share notes and explain the node splitting logic.', 'Google Meet: meet.google.com/xyz-dbms-notes', '2026-11-11 11:00:00', NULL, '2026-11-11 10:30:00'),
(2, 3, 2, 'ACCEPTED', 'Hello Priya di, need help with Dijkstra adjacency list implementation.', 'Accepted! Let us meet tomorrow at 11 AM in Central Library 2nd floor.', 'Central Library Discussion Room 3', '2026-11-12 18:00:00', NULL, '2026-11-12 17:00:00'),
(3, 4, 3, 'COMPLETED', 'Hi Rohan, need 30 mins for OS Scheduling numericals before tomorrow midsem.', 'Glad to help Aryan. Join the link, we will solve 4 previous year questions.', 'Google Meet: meet.google.com/os-scheduling-prep', '2026-11-08 12:00:00', '2026-11-08 13:15:00', '2026-11-08 11:30:00'),
(4, 5, 1, 'COMPLETED', 'Need honest review regarding DBMS lab faculty choices.', 'Shared detailed breakdown of Dr. Ramanujan and Prof. Sunita classes.', 'Cafeteria Table 5 / Phone Call', '2026-11-07 10:00:00', '2026-11-07 10:45:00', '2026-11-07 09:15:00'),
(5, 1, 1, 'PENDING', 'Hey Aarav bhaiya, need help with Normalization decomposition for PBL.', NULL, NULL, NULL, NULL, '2026-11-10 15:00:00'),
(6, 1, 2, 'PENDING', 'Hi Priya di, your profile matched for DBMS Normalization. Could you please accept?', NULL, NULL, NULL, NULL, '2026-11-10 15:05:00');

-- -----------------------------------------------------------------------------
-- 8. FEEDBACK (Post-help reviews)
-- -----------------------------------------------------------------------------
INSERT INTO feedback (feedback_id, connection_id, rating, clarity_rating, behavior_rating, comment, created_at) VALUES
(1, 3, 5, 5, 5, 'Rohan bhaiya explained Preemptive SJF with such a clear timeline approach. Scored full 10/10 in that question in my midsem!', '2026-11-08 14:00:00'),
(2, 4, 5, 5, 5, 'Super helpful faculty guidance. Aarav suggested Prof. Ramanujan and gave great tips on what questions he asks in viva.', '2026-11-07 11:30:00');

-- -----------------------------------------------------------------------------
-- 9. RESOURCES (Academic Notes & Repositories)
-- -----------------------------------------------------------------------------
INSERT INTO resources (resource_id, uploaded_by, subject_id, topic_id, title, type, link, downloads_count, created_at) VALUES
(1, 2, 1, 2, 'DBMS Complete Normalization Guide (1NF to BCNF with 15 Solved Examples)', 'Notes PDF', 'https://campus.edu/resources/dbms_normalization_guide.pdf', 142, '2026-10-15 10:00:00'),
(2, 2, 1, 3, 'Mastering SQL Joins & Subqueries Cheatsheet', 'Cheat Sheet', 'https://campus.edu/resources/sql_joins_cheatsheet.pdf', 210, '2026-10-20 12:00:00'),
(3, 3, 1, 5, 'B+ Tree Insertion and Deletion Illustrated Handout', 'Formula Sheet', 'https://campus.edu/resources/bplus_trees_visual.pdf', 98, '2026-10-25 15:30:00'),
(4, 4, 2, 7, 'OS CPU Scheduling Algorithms Quick Revision & Gantt Chart Formulas', 'Handwritten Notes', 'https://campus.edu/resources/os_cpu_scheduling.pdf', 175, '2026-11-01 09:00:00'),
(5, 4, 2, 9, 'Banker Algorithm Safe State Step-by-Step Solver Notes', 'Notes PDF', 'https://campus.edu/resources/bankers_algorithm_notes.pdf', 85, '2026-11-03 14:00:00'),
(6, 3, 3, 12, 'Graph Algorithms in C++ (BFS, DFS, Dijkstra, Bellman-Ford) Code Repo', 'Code Repository', 'https://github.com/campus-seniors/dsa-graphs-cpp', 320, '2026-09-10 11:00:00'),
(7, 5, 3, 13, 'Top 50 Dynamic Programming Patterns & Solutions', 'Notes PDF', 'https://campus.edu/resources/dp_patterns_top50.pdf', 412, '2026-09-22 17:00:00'),
(8, 7, 4, 14, 'Computer Networks IP Subnetting & CIDR Tricks in 10 Minutes', 'Formula Sheet', 'https://campus.edu/resources/cidr_subnetting_tricks.pdf', 160, '2026-10-05 13:45:00');

-- -----------------------------------------------------------------------------
-- 10. FACULTY (College Professors)
-- -----------------------------------------------------------------------------
INSERT INTO faculty (faculty_id, name, department, designation, email, cabin_location) VALUES
(1, 'Dr. K. Ramanujan', 'Computer Science', 'Professor & HOD', 'k.ramanujan@campus.edu', 'Block-A, Room 301'),
(2, 'Prof. Sunita Deshpande', 'Computer Science', 'Associate Professor (DBMS Lead)', 's.deshpande@campus.edu', 'Block-A, Room 314'),
(3, 'Dr. Rajeshwari Sen', 'Computer Science', 'Associate Professor (OS & Systems)', 'r.sen@campus.edu', 'Block-B, Room 205'),
(4, 'Prof. Arvind Swaminathan', 'Information Technology', 'Assistant Professor (DSA & Algorithms)', 'a.swaminathan@campus.edu', 'Block-C, Room 102'),
(5, 'Dr. Meenakshi Sundaram', 'Computer Science', 'Professor (Computer Networks)', 'm.sundaram@campus.edu', 'Block-A, Room 402'),
(6, 'Prof. Amitava Ghosh', 'AI & Data Science', 'Assistant Professor (ML & Big Data)', 'a.ghosh@campus.edu', 'Block-D, Room 110');

-- -----------------------------------------------------------------------------
-- 11. FACULTY_REVIEWS (Crowd-sourced senior feedback on professors)
-- -----------------------------------------------------------------------------
INSERT INTO faculty_reviews (review_id, faculty_id, student_id, subject_id, rating, teaching_style, exam_strictness, comment, is_anonymous, created_at) VALUES
(1, 2, 1, 1, 5, 'Highly conceptual, draws crystal-clear ER diagrams', 'Moderate', 'Prof. Sunita is the best for DBMS! She asks students to write SQL queries on blackboard. Attend all labs and you will easily get A+.', 1, '2026-10-01 11:00:00'),
(2, 2, 2, 1, 5, 'Interactive & practical', 'Moderate', 'Explains 3NF and BCNF with real banking transaction examples. Extremely supportive in PBL mentoring.', 0, '2026-10-05 14:30:00'),
(3, 1, 3, 1, 4, 'Formal lecture style, deep mathematical rigor', 'Strict', 'Very strict in internal evaluation. Expects formal relational algebra notation in answers. Great for theoretical clarity.', 1, '2026-09-15 16:00:00'),
(4, 3, 3, 2, 5, 'Energetic and uses real Linux terminal demos', 'Lenient', 'Dr. Rajeshwari makes OS fun. She demonstrates fork(), pipes, and semaphores live in C. Highly recommended!', 0, '2026-10-12 10:15:00'),
(5, 4, 2, 3, 5, 'Problem-solving focused, LeetCode style teaching', 'Moderate', 'Prof. Arvind breaks down complex DP into recursive subtrees. Best faculty for placements prep.', 1, '2026-09-28 17:45:00'),
(6, 5, 6, 4, 4, 'Slide-based with Cisco Packet Tracer simulations', 'Strict', 'Draws packet headers meticulously. Strict on attendance (75% compulsory), but teaches subnetting better than any YouTube video.', 1, '2026-10-18 12:20:00');

-- -----------------------------------------------------------------------------
-- 12. ROADMAPS & ROADMAP_STEPS
-- -----------------------------------------------------------------------------
INSERT INTO roadmaps (roadmap_id, title, category, description, created_by, created_at) VALUES
(1, 'Product-Based Company SDE Placement Roadmap', 'Placement', 'A comprehensive 4-year structured guide to cracking Tier-1 tech interviews (Amazon, Microsoft, Google, Atlassian).', 2, '2026-08-15 10:00:00'),
(2, 'Mastering Database Management Systems for College & Viva', 'Academic', 'Step-by-step pathway from basic relational concepts to advanced BCNF normalization, B+ Trees, and transactions.', 2, '2026-08-20 12:00:00'),
(3, 'Data Structures & Algorithms (Zero to Hero in C++)', 'DSA', 'Structured progression from arrays and pointers to recursion, trees, graphs, and dynamic programming.', 3, '2026-09-01 14:00:00'),
(4, 'Modern Full-Stack Web Development Roadmap', 'Development', 'Frontend, REST APIs, SQL Database integration, authentication, and cloud deployment on Linux/VPS.', 6, '2026-09-10 16:00:00');

INSERT INTO roadmap_steps (step_id, roadmap_id, step_order, title, description, recommended_duration, resource_link) VALUES
-- SDE Placement Roadmap Steps
(1, 1, 1, 'Master One Language (C++ or Java)', 'Learn memory layout, OOP, STL / Java Collections framework, and time complexity basics.', '4 Weeks', 'https://learncpp.com'),
(2, 1, 2, 'Core DSA & 150 LeetCode Patterns', 'Solve 150 categorized problems covering arrays, two-pointers, sliding window, binary search, and trees.', '12 Weeks', 'https://neetcode.io/roadmap'),
(3, 1, 3, 'CS Fundamentals (DBMS, OS, CN)', 'Study ACID properties, Normalization, Process Synchronization, Virtual Memory, and TCP/IP.', '6 Weeks', 'https://gateoverflow.in'),
(4, 1, 4, 'Full-Stack Project with Relational DB', 'Build an end-to-end web app with proper normalization, indexing, and role-based access.', '4 Weeks', 'https://fullstackopen.com'),
(5, 1, 5, 'Mock Interviews & Resume Polishing', 'Conduct peer mock interviews, STAR format project descriptions, and system design basics.', '3 Weeks', 'https://pramp.com'),

-- DBMS Roadmap Steps
(6, 2, 1, 'Relational Model & ER Diagrams', 'Understand strong/weak entities, primary/foreign key constraints, and Cardinality mapping.', '1 Week', 'https://campus.edu/resources/dbms_er_guide.pdf'),
(7, 2, 2, 'SQL DDL, DML & Intermediate Joins', 'Practice SELECT, INNER/LEFT joins, GROUP BY, HAVING, and subqueries on sample schemas.', '2 Weeks', 'https://sqlzoo.net'),
(8, 2, 3, 'Functional Dependencies & Normalization', 'Master 1NF, 2NF, 3NF, BCNF decomposition proofs and canonical cover derivation.', '2 Weeks', 'https://campus.edu/resources/dbms_normalization_guide.pdf'),
(9, 2, 4, 'Transactions, ACID & Concurrency', 'Conflict serializability, view serializability, and 2-Phase Locking protocols.', '2 Weeks', 'https://campus.edu/resources/transactions_guide.pdf'),
(10, 2, 5, 'Storage, B+ Trees & Indexing', 'Internal page structure, dense/sparse indexes, and query execution plans.', '1 Week', 'https://campus.edu/resources/bplus_trees_visual.pdf'),

-- DSA Roadmap Steps
(11, 3, 1, 'Time & Space Complexity + STL', 'Big-O notation, vector, map, set, unordered_map internal hash tables.', '2 Weeks', 'https://geeksforgeeks.org/c-plus-plus/'),
(12, 3, 2, 'Linked Lists, Stacks & Queues', 'Monotonic stack, LRU cache implementation, queue using stacks.', '3 Weeks', 'https://leetcode.com'),
(13, 3, 3, 'Trees, BST & Heaps', 'Tree traversals, lowest common ancestor, min-heap and priority queues.', '4 Weeks', 'https://visualgo.net/en/bst'),
(14, 3, 4, 'Graphs & Shortest Path Algorithms', 'BFS/DFS traversal, Dijkstra algorithm, Bellman Ford, topological sorting.', '4 Weeks', 'https://cp-algorithms.com/graph/dijkstra.html'),
(15, 3, 5, 'Dynamic Programming Patterns', '0/1 Knapsack, unbounded knapsack, LCS, LIS, matrix chain multiplication.', '5 Weeks', 'https://campus.edu/resources/dp_patterns_top50.pdf');

