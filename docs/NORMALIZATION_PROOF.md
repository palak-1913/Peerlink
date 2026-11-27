# Academic Normalization Proof: UNF to BCNF
**Project:** Senior–Junior Connect Platform (CampusMentor)  
**Subject:** Database Management Systems (DBMS PBL)

---

## 1. Un-Normalized Form (UNF)

Suppose college mentorship interactions were initially logged in a single flat universal relation:

```
UniversalMentorship(
    user_id, student_name, email, role, branch, semester, cgpa,
    expertise_subjects_and_topics,       -- Repeating group! e.g., "DBMS: Normalization, Joins; OS: Scheduling"
    request_id, req_title, req_category, req_subject_name, req_topic_name,
    senior_id, connection_status, meeting_venue,
    feedback_rating, feedback_comment,
    faculty_id, faculty_name, faculty_dept, faculty_rating
)
```

### Anomalies in UNF:
1. **Insertion Anomaly:** We cannot add a new Subject or Faculty member unless a student creates a request or a senior registers an expertise.
2. **Deletion Anomaly:** If we delete the last request for a subject, the subject definition and curriculum details are wiped from the database.
3. **Update Anomaly:** If a student updates their email or branch, multiple rows across different requests and sessions must be modified. Inconsistency occurs if one row is missed.
4. **Non-Atomic Attributes:** `expertise_subjects_and_topics` contains comma-separated lists and composite multi-valued values.

---

## 2. First Normal Form (1NF)

### 1NF Definition:
A relation is in **1NF** if and only if all domain values are **atomic** (indivisible) and there are no repeating groups.

### Step 1: Decomposition for Atomicity
- Eliminate the multi-valued attribute `expertise_subjects_and_topics` into atomic domain tuples.
- Each tuple now represents one single subject and topic expertise association.
- Identify primary/candidate keys for the composite flattened structure:
  $$\text{Candidate Key} = \{\text{user\_id}, \text{subject\_id}, \text{topic\_id}, \text{request\_id}\}$$

### Set of Functional Dependencies (FDs) in the Universe:
- **FD1:** $\text{user\_id} \rightarrow \text{name}, \text{email}, \text{password\_hash}, \text{role}$
- **FD2:** $\text{student\_id} \rightarrow \text{user\_id}, \text{branch}, \text{semester}, \text{year\_of\_study}, \text{bio}, \text{cgpa}, \text{is\_available}, \text{is\_verified}$
- **FD3:** $\text{subject\_id} \rightarrow \text{subject\_code}, \text{name}, \text{semester}, \text{branch}$
- **FD4:** $\text{topic\_id} \rightarrow \text{subject\_id}, \text{topic\_name}, \text{description}$
- **FD5:** $(\text{senior\_id}, \text{subject\_id}, \text{topic\_id}) \rightarrow \text{proficiency\_level}, \text{years\_of\_experience}$
- **FD6:** $\text{request\_id} \rightarrow \text{junior\_id}, \text{category}, \text{subject\_id}, \text{topic\_id}, \text{title}, \text{description}, \text{status}, \text{created\_at}$
- **FD7:** $(\text{request\_id}, \text{senior\_id}) \rightarrow \text{connection\_id}, \text{status}, \text{meeting\_link\_or\_venue}, \text{accepted\_at}$
- **FD8:** $\text{connection\_id} \rightarrow \text{feedback\_id}, \text{rating}, \text{clarity\_rating}, \text{behavior\_rating}, \text{comment}$
- **FD9:** $\text{faculty\_id} \rightarrow \text{name}, \text{department}, \text{designation}, \text{email}, \text{cabin\_location}$
- **FD10:** $\text{review\_id} \rightarrow \text{faculty\_id}, \text{student\_id}, \text{subject\_id}, \text{rating}, \text{teaching\_style}, \text{comment}$

### 2NF Violation Analysis:
In 1NF, because the primary key is composite $(\text{user\_id}, \text{subject\_id}, \text{topic\_id}, \text{request\_id})$:
$$\text{user\_id} \rightarrow \text{name}, \text{email}$$
Here, non-prime attributes `name` and `email` depend on **part** of the primary key ($\text{user\_id}$), not the whole key. This is a **Partial Dependency**.

---

## 3. Second Normal Form (2NF)

### 2NF Definition:
A relation is in **2NF** if:
1. It is in 1NF.
2. It contains **no partial dependencies**; every non-prime attribute is fully functionally dependent on the entire primary key.

### Decomposition into 2NF Relations:
We decompose based on the independent determinants:

1. **R_USERS** ($\underline{\text{user\_id}}$, name, email, password_hash, role, avatar_url)
2. **R_STUDENTS** ($\underline{\text{student\_id}}$, user_id*, branch, semester, year_of_study, cgpa, is_available, is_verified)
3. **R_SUBJECTS** ($\underline{\text{subject\_id}}$, subject_code, name, semester, branch)
4. **R_TOPICS** ($\underline{\text{topic\_id}}$, subject_id*, topic_name, description)
5. **R_EXPERTISE** ($\underline{\text{expertise\_id}}$, senior_id*, subject_id*, topic_id*, proficiency_level, years_of_experience)
6. **R_REQUESTS** ($\underline{\text{request\_id}}$, junior_id*, category, subject_id*, topic_id*, title, description, status)
7. **R_CONNECTIONS** ($\underline{\text{connection\_id}}$, request_id*, senior_id*, status, meeting_link_or_venue, accepted_at)
8. **R_FEEDBACK** ($\underline{\text{feedback\_id}}$, connection_id*, rating, clarity_rating, behavior_rating, comment)
9. **R_FACULTY** ($\underline{\text{faculty\_id}}$, name, department, designation, email, cabin_location)
10. **R_FACULTY_REVIEWS** ($\underline{\text{review\_id}}$, faculty_id*, student_id*, subject_id*, rating, comment)

### Proof of 2NF:
- In `R_USERS`, Primary Key is single attribute `user_id`. Hence, no partial dependency can exist.
- In `R_EXPERTISE`, `expertise_id` is PK; the alternate composite candidate key $(\text{senior\_id}, \text{subject\_id}, \text{topic\_id})$ fully determines `proficiency_level`.
- In `R_CONNECTIONS`, `connection_id` is PK; $(\text{request\_id}, \text{senior\_id})$ fully determines `status`.
- All relations satisfy full functional dependency. Therefore, the schema is in **2NF**.

---

## 4. Third Normal Form (3NF)

### 3NF Definition:
A relation is in **3NF** if:
1. It is in 2NF.
2. For every non-trivial functional dependency $X \rightarrow Y$:
   - Either $X$ is a **Super Key**,
   - Or $Y$ is a **Prime Attribute** (part of a candidate key).
*(In simple terms: No transitive dependency $X \rightarrow Y$ and $Y \rightarrow Z$ where $Z$ is non-prime and $Y$ is not a superkey).*

### Verification of Relations:
1. **Students Relation:**
   - $\text{student\_id} \rightarrow \text{branch}, \text{semester}, \text{cgpa}$
   - Does $\text{branch} \rightarrow \text{semester}$? No.
   - Does $\text{semester} \rightarrow \text{cgpa}$? No.
   - All non-prime attributes depend **only** on candidate keys $\text{student\_id}$ and $\text{user\_id}$. No transitive dependencies.
2. **Topics Relation:**
   - $\text{topic\_id} \rightarrow \text{subject\_id}, \text{topic\_name}$
   - Notice that $\text{subject\_id} \rightarrow \text{subject\_name}$ is NOT in Topics; it was separated into `Subjects`.
   - Hence, $\text{topic\_id} \rightarrow \text{subject\_id} \rightarrow \text{subject\_name}$ is prevented.
3. **Feedback Relation:**
   - $\text{feedback\_id} \rightarrow \text{connection\_id}, \text{rating}$
   - Connection properties (senior, request) reside in Connections table, eliminating transitive chaining.

### Conclusion:
In every relation, every determinant is a super key. Thus, **3NF is strictly satisfied**.

---

## 5. Boyce-Codd Normal Form (BCNF)

### BCNF Definition:
A relation $R$ is in **BCNF** if and only if for every non-trivial functional dependency $X \rightarrow Y$, **$X$ is a SUPER KEY**.

### Rigorous Evaluation:

#### Case 1: Senior_Expertise
- Candidate Key 1: $\text{expertise\_id}$
- Candidate Key 2: $(\text{senior\_id}, \text{subject\_id}, \text{topic\_id})$
- Dependencies:
  - $\text{expertise\_id} \rightarrow \text{senior\_id}, \text{subject\_id}, \text{topic\_id}, \text{proficiency\_level}$ ($\text{expertise\_id}$ is a Super Key)
  - $(\text{senior\_id}, \text{subject\_id}, \text{topic\_id}) \rightarrow \text{proficiency\_level}$ ($(\text{senior\_id}, \text{subject\_id}, \text{topic\_id})$ is a Super Key)
- Determinants are both Super Keys $\implies$ **In BCNF**.

#### Case 2: Connections
- Candidate Key 1: $\text{connection\_id}$
- Candidate Key 2: $(\text{request\_id}, \text{senior\_id})$
- Dependencies:
  - $\text{connection\_id} \rightarrow \text{request\_id}, \text{senior\_id}, \text{status}, \text{meeting\_link\_or\_venue}$ ($\text{connection\_id}$ is a Super Key)
  - $(\text{request\_id}, \text{senior\_id}) \rightarrow \text{connection\_id}, \text{status}$ ($(\text{request\_id}, \text{senior\_id})$ is a Super Key)
- Every determinant is a Super Key $\implies$ **In BCNF**.

#### Case 3: Feedback
- Candidate Key 1: $\text{feedback\_id}$
- Candidate Key 2: $\text{connection\_id}$ (Because a connection can receive at most one feedback review: Unique 1:1)
- Dependencies:
  - $\text{feedback\_id} \rightarrow \text{connection\_id}, \text{rating}, \text{comment}$ ($\text{feedback\_id}$ is a Super Key)
  - $\text{connection\_id} \rightarrow \text{feedback\_id}, \text{rating}, \text{comment}$ ($\text{connection\_id}$ is a Super Key)
- Both determinants are Candidate Keys $\implies$ **In BCNF**.

---

## 6. Mathematical Guarantees

1. **Lossless Join Decomposition:**
   $$\pi_{R_1}(R) \bowtie \pi_{R_2}(R) \bowtie \dots \bowtie \pi_{R_n}(R) = R$$
   Every decomposition was performed on a Functional Dependency $X \rightarrow Y$ where $R_1 \cap R_2 = X$, and $X$ forms a key in at least one relation. Therefore, no spurious tuples are generated.

2. **Dependency Preservation:**
   $$(\bigcup_{i=1}^{n} F_{R_i})^{+} = F^{+}$$
   Every original functional dependency $FD1$ through $FD10$ can be verified directly on a single decomposed relation without requiring a relational join.

3. **Zero Insertion / Deletion / Update Anomalies:**
   - New faculty, subjects, or roadmaps can be inserted independently.
   - Removing a connection leaves student, subject, and request entities untouched.
   - Updates to emails or names require modifying exactly **one** tuple.

