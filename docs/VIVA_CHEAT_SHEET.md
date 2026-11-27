# Top 25 DBMS Viva Questions & Answers (CampusMentor PBL)

This cheat sheet is prepared specifically for external examiners and viva evaluators. It connects core theoretical DBMS concepts directly to our project implementation.

---

### Q1: What is the core problem statement of your DBMS project?
**Answer:** Unstructured student communication on WhatsApp/Telegram suffers from lack of topic-based search, lost academic materials, and inability to discover the right senior mentor. Our platform solves this using a normalized Relational Database system that algorithmically matches juniors with seniors based on subject/topic expertise, rating, availability, and academic performance.

---

### Q2: How is your database normalized? Up to what Normal Form?
**Answer:** Our database is normalized up to **Boyce-Codd Normal Form (BCNF)** across all 12 relations.
- **1NF:** All multi-valued attributes (e.g. subjects previously stored as comma-separated strings) were separated into atomic records.
- **2NF:** Removed all partial functional dependencies on composite candidate keys.
- **3NF:** Eliminated transitive dependencies ($X \rightarrow Y \rightarrow Z$).
- **BCNF:** In every non-trivial functional dependency $X \rightarrow Y$, the determinant $X$ is strictly a **Super Key** (verified on `senior_expertise`, `connections`, and `feedback`).

---

### Q3: Explain your senior matching algorithm. How is it implemented in SQL?
**Answer:** The ranking score is computed using the weighted mathematical formula:
$$\text{Score} = (\text{Topic Match} \times 5) + (\text{Subject Match} \times 3) + (\text{Avg Rating} \times 2) + (\text{Availability} \times 2) + \frac{\text{CGPA}}{5}$$
In SQL, this is implemented in Stored Procedure `sp_match_seniors` / Stored Function `fn_calculate_senior_score` by joining `students`, `senior_expertise`, and `feedback`, filtering by `is_verified = 1`, and executing:
```sql
ORDER BY calculated_match_score DESC, s.avg_rating DESC LIMIT 10;
```

---

### Q4: What database triggers did you implement, and why?
**Answer:** We implemented `trg_after_feedback_insert`:
- **Event:** `AFTER INSERT ON feedback`
- **Purpose:** Automatically recalculates and updates the senior's `avg_rating` and `total_reviews` in the `students` cache table using SQL aggregate functions `AVG(rating)` and `COUNT(*)`.
- **Benefit:** Read operations on senior profiles do not need expensive on-the-fly `AVG()` table scans across thousands of reviews.

---

### Q5: How do you demonstrate ACID properties in your project?
**Answer:** In the procedure `sp_accept_connection_transaction`:
- **Atomicity:** When a senior accepts a request, updating `connections.status = 'ACCEPTED'` and updating `requests.status = 'IN_PROGRESS'` occur within a single `START TRANSACTION ... COMMIT` block. If either step fails, `ROLLBACK` reverts both.
- **Consistency:** Database integrity constraints (`CHECK (status IN (...))` and foreign keys) are never violated.
- **Isolation:** Uses row-level locking (`FOR UPDATE`) to prevent dirty reads and race conditions when multiple seniors attempt to accept simultaneously.
- **Durability:** Changes are flushed to the write-ahead log (WAL) upon commit.

---

### Q6: What are Database Views, and what views did you create?
**Answer:** A View is a virtual table defined by a stored SQL query. We created 5 views:
1. `vw_top_rated_seniors`: Pre-filtered list of verified seniors with their ratings and mastered topics.
2. `vw_active_requests_detail`: Joins requests with junior student details and subject titles.
3. `vw_senior_workload_and_ratings`: Summarizes pending vs active sessions per senior.
4. `vw_faculty_leaderboard`: Aggregates crowd-sourced ratings per professor.
5. `vw_subject_resource_stats`: Calculates material inventory and total downloads.
*Advantage:* Provides data security (hides sensitive user password hashes/contact details) and simplifies complex queries for front-end consumers.

---

### Q7: What is the difference between Clustered and Non-Clustered Indexes?
**Answer:**
- **Clustered Index:** Defines the physical storage order of rows on disk. A table can have only **one** clustered index (by default, the `PRIMARY KEY` like `user_id` or `request_id`).
- **Non-Clustered Index:** A separate B-Tree data structure containing sorted key values and row pointers (RID/tuple ID). We created non-clustered indexes on:
  - `idx_senior_expertise_lookup` on `(subject_id, topic_id, senior_id)`
  - `idx_requests_status_subject` on `(status, subject_id)`
  - `idx_users_email` on `(email)`

---

### Q8: How did you prove that indexes improve query performance?
**Answer:** In our DBMS PBL Explorer, we run `EXPLAIN QUERY PLAN` on:
```sql
SELECT * FROM senior_expertise WHERE subject_id = 1 AND topic_id = 2;
```
Without the composite index, SQLite/MySQL performs a sequential `SCAN TABLE senior_expertise` ($O(N)$). With the index, the query optimizer uses `SEARCH TABLE USING INDEX idx_senior_expertise_lookup` ($O(\log N)$).

---

### Q9: What is the difference between 3NF and BCNF? Give an example from your project.
**Answer:** 
- In 3NF, for $X \rightarrow Y$, $X$ must be a super key **OR** $Y$ must be a prime attribute.
- In BCNF, $X$ **must strictly be a super key**, with no exception for prime attributes.
- In `senior_expertise`, the candidate keys are `expertise_id` and `(senior_id, subject_id, topic_id)`. Because every determinant is a super key, it satisfies BCNF.

---

### Q10: What is a Correlated Subquery? Where is it used in your project?
**Answer:** A subquery that references an attribute from the outer query's row, requiring the inner query to evaluate once per outer row.
*Example in our project:* Finding seniors whose rating is strictly higher than the average rating of their specific engineering branch:
```sql
SELECT s_outer.student_id, u.name, s_outer.branch, s_outer.avg_rating
FROM students s_outer
INNER JOIN users u ON s_outer.user_id = u.user_id
WHERE s_outer.avg_rating > (
    SELECT AVG(s_inner.avg_rating)
    FROM students s_inner
    WHERE s_inner.branch = s_outer.branch
);
```

---

### Q11: What are Window Functions? How do `RANK()` and `DENSE_RANK()` differ?
**Answer:** Window functions calculate values over a partition of rows without collapsing the rows like `GROUP BY` does.
- `RANK()`: Skips subsequent rank numbers when there are ties (e.g. 1, 2, 2, 4).
- `DENSE_RANK()`: Leaves no gaps between rank numbers after ties (e.g. 1, 2, 2, 3).
In our project, `RANK() OVER (PARTITION BY branch ORDER BY avg_rating DESC)` assigns a mentor rank within each department.

---

### Q12: What is the difference between `WHERE` and `HAVING`?
**Answer:**
- `WHERE` filters individual rows **before** aggregation.
- `HAVING` filters aggregated groups **after** `GROUP BY`.
*Example in Query 3:* We group by `subject_id` and use `HAVING COUNT(r.request_id) >= 1` to filter only high-demand subjects.

---

### Q13: How is Lossless Join Decomposition guaranteed in your schema?
**Answer:** When decomposing relation $R$ into $R_1$ and $R_2$, the join is lossless if:
$$R_1 \cap R_2 \rightarrow R_1 \quad \text{OR} \quad R_1 \cap R_2 \rightarrow R_2$$
Because all our foreign keys reference the Unique Primary Key of the parent relation, the common attributes form a candidate key in the parent, mathematically guaranteeing no spurious records are created upon joining.

---

### Q14: What is Dependency Preservation?
**Answer:** It guarantees that all functional dependencies in the original universe can be enforced by checking constraints on individual decomposed relations without needing to compute joins. Our schema preserves all 10 core functional dependencies.

---

### Q15: What integrity constraints did you enforce?
**Answer:**
1. **Entity Integrity:** Primary keys on all tables (`AUTOINCREMENT`, `NOT NULL`, `UNIQUE`).
2. **Referential Integrity:** `FOREIGN KEY ... ON DELETE CASCADE` on child tables (`topics`, `requests`, `connections`, `feedback`).
3. **Domain Integrity:** `CHECK (semester BETWEEN 1 AND 8)`, `CHECK (cgpa >= 0.0 AND cgpa <= 10.0)`, `CHECK (rating BETWEEN 1 AND 5)`.
4. **User-Defined Constraints:** Unique composite constraint on `senior_expertise(senior_id, subject_id, topic_id)` preventing duplicate domain tags.

---

### Q16: How do you handle Role-Based Access Control (RBAC)?
**Answer:** Using Data Control Language (DCL):
- `role_junior`: Granted `SELECT` on catalog and resources; `INSERT`/`UPDATE` on requests and feedback.
- `role_senior`: Granted `UPDATE` on connections and `INSERT` on resources/roadmaps.
- `role_admin`: Granted full administrative privileges (`ALL PRIVILEGES`).
Sensitive columns like password hashes are hidden behind database views.

---

### Q17: What is an M:N (Many-to-Many) relationship in your project, and how is it resolved?
**Answer:** The relationship between `STUDENTS` (Seniors) and `SUBJECTS`/`TOPICS`.
- One Senior can be proficient in many subjects and topics.
- One Subject/Topic can have many proficient seniors.
*Resolution:* Resolved into a junction table `senior_expertise` containing foreign keys to both entities plus relationship attributes (`proficiency_level`, `years_of_experience`).

---

### Q18: What is the Cardinality ratio between `CONNECTIONS` and `FEEDBACK`?
**Answer:** It is **1:1 (One-to-One)**. Each connection session can produce at most one feedback review. This is strictly enforced in the schema by declaring `connection_id` as `UNIQUE` in the `feedback` table.

---

### Q19: What is the difference between `DROP`, `TRUNCATE`, and `DELETE`?
**Answer:**
- `DELETE`: DML command, deletes specified rows using `WHERE`, can be rolled back, fires delete triggers.
- `TRUNCATE`: DDL command, deallocates table pages quickly, cannot be filtered with `WHERE`, resets auto-increment counters.
- `DROP`: DDL command, completely destroys the table definition and schema from the data dictionary.

---

### Q20: What are dirty reads and how does Isolation Level prevent them?
**Answer:** A dirty read occurs when Transaction $T_1$ reads uncommitted data written by Transaction $T_2$, which later rolls back. Setting isolation level to **Read Committed** or **Repeatable Read** (or using pessimistic row locking with `FOR UPDATE`) ensures transactions read only permanently committed data.

---

### Q21: How do you prevent SQL Injection?
**Answer:** By using parameterized SQL queries with placeholders (`?` in SQLite or `%s` in MySQL) rather than string concatenation. User inputs are treated strictly as data literals and never evaluated as executable SQL instructions.

---

### Q22: What happens if a junior deletes their user account?
**Answer:** Because of `ON DELETE CASCADE` defined on `students.user_id`, deleting the user automatically cascades down and cleans up their student profile, requests, connection records, and associated feedbacks, maintaining referential integrity without orphaned records.

---

### Q23: Why use a Relational DBMS instead of MongoDB/NoSQL for this project?
**Answer:** Our project relies heavily on structured entity relationships (1:N, M:N), strict integrity constraints (FK, CHECK), post-session transactional consistency (ACID), and complex joins for ranking mentors. An RDBMS provides declarative relational integrity and mathematical normalization guarantees that NoSQL document stores lack.

---

### Q24: What is the role of the `COALESCE` function in your views?
**Answer:** `COALESCE(t.topic_name, 'Entire Subject')` replaces any `NULL` value in the topic column with a user-friendly default string when a junior request applies to the whole subject rather than an isolated topic.

---

### Q25: Walk me through the live demo scenario.
**Answer:**
1. Junior ("Nikhil Gupta") posts an academic request: *"Need help understanding 3NF to BCNF decomposition in DBMS"*.
2. The matching algorithm evaluates all seniors and scores them. Senior "Aarav Sharma" is ranked #1 (Score: 24.69) because of exact topic match (+5), subject expertise (+3), 4.90 rating (+9.8), availability (+2), and 9.45 CGPA (+1.89).
3. Junior clicks *"Send Connection Request"*.
4. We switch persona to Senior "Aarav Sharma". He sees the incoming connection, clicks *"Accept"*, which commits an ACID transaction.
5. Junior submits a 5-star rating. Database trigger `trg_after_feedback_insert` fires instantly, recalculating Aarav's average rating live on screen.

