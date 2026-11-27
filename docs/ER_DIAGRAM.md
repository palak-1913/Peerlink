# CampusMentor ER Diagram & Relational Mapping

## 1. Entity-Relationship (ER) Diagram (Mermaid)

```mermaid
erDiagram
    USERS ||--o| STUDENTS : "specializes into"
    USERS ||--o{ RESOURCES : "uploads"
    USERS ||--o{ ROADMAPS : "authors"
    
    STUDENTS ||--o{ SENIOR_EXPERTISE : "possesses"
    SUBJECTS ||--o{ SENIOR_EXPERTISE : "scoped to"
    TOPICS ||--o{ SENIOR_EXPERTISE : "specializes in"

    SUBJECTS ||--o{ TOPICS : "contains"
    SUBJECTS ||--o{ RESOURCES : "categorized under"
    SUBJECTS ||--o{ REQUESTS : "relates to"
    TOPICS ||--o{ REQUESTS : "focuses on"

    STUDENTS ||--o{ REQUESTS : "creates (Junior)"
    REQUESTS ||--o{ CONNECTIONS : "spawns"
    STUDENTS ||--o{ CONNECTIONS : "mentors (Senior)"
    CONNECTIONS ||--o| FEEDBACK : "evaluated by"

    ROADMAPS ||--o{ ROADMAP_STEPS : "consists of"

    FACULTY ||--o{ FACULTY_REVIEWS : "evaluated in"
    STUDENTS ||--o{ FACULTY_REVIEWS : "writes"
    SUBJECTS ||--o{ FACULTY_REVIEWS : "taught during"

    USERS {
        int user_id PK
        string name
        string email UK
        string password_hash
        string role "junior | senior | admin"
        string avatar_url
        timestamp created_at
    }

    STUDENTS {
        int student_id PK
        int user_id FK, UK
        string branch
        int semester
        int year_of_study
        decimal cgpa
        boolean is_available
        boolean is_verified
        decimal avg_rating
        int total_reviews
        text bio
    }

    SUBJECTS {
        int subject_id PK
        string subject_code UK
        string name
        int semester
        string branch
        text description
    }

    TOPICS {
        int topic_id PK
        int subject_id FK
        string topic_name
        text description
    }

    SENIOR_EXPERTISE {
        int expertise_id PK
        int senior_id FK
        int subject_id FK
        int topic_id FK
        string proficiency_level
        int years_of_experience
    }

    REQUESTS {
        int request_id PK
        int junior_id FK
        string category
        int subject_id FK
        int topic_id FK
        string title
        text description
        string status "OPEN | MATCHED | IN_PROGRESS | RESOLVED | CLOSED"
        string preferred_time
        timestamp created_at
    }

    CONNECTIONS {
        int connection_id PK
        int request_id FK
        int senior_id FK
        string status "PENDING | ACCEPTED | REJECTED | COMPLETED"
        text request_message
        text senior_reply
        string meeting_link_or_venue
        timestamp accepted_at
        timestamp completed_at
        timestamp created_at
    }

    FEEDBACK {
        int feedback_id PK
        int connection_id FK, UK
        int rating
        int clarity_rating
        int behavior_rating
        text comment
        timestamp created_at
    }

    RESOURCES {
        int resource_id PK
        int uploaded_by FK
        int subject_id FK
        int topic_id FK
        string title
        string type
        string link
        int downloads_count
        timestamp created_at
    }

    FACULTY {
        int faculty_id PK
        string name
        string department
        string designation
        string email
        string cabin_location
    }

    FACULTY_REVIEWS {
        int review_id PK
        int faculty_id FK
        int student_id FK
        int subject_id FK
        int rating
        string teaching_style
        string exam_strictness
        text comment
        boolean is_anonymous
        timestamp created_at
    }

    ROADMAPS {
        int roadmap_id PK
        string title
        string category
        text description
        int created_by FK
        timestamp created_at
    }

    ROADMAP_STEPS {
        int step_id PK
        int roadmap_id FK
        int step_order
        string title
        text description
        string recommended_duration
        string resource_link
    }
```

## 2. Relational Schema Mapping (Table-by-Table)

1. **USERS** (<ins>user_id</ins>, name, email, password_hash, role, avatar_url, created_at)
2. **STUDENTS** (<ins>student_id</ins>, user_id*, branch, semester, year_of_study, bio, cgpa, is_available, is_verified, avg_rating, total_reviews)
   - *Foreign Key:* `user_id` references `USERS(user_id)` ON DELETE CASCADE
3. **SUBJECTS** (<ins>subject_id</ins>, subject_code, name, semester, branch, description)
4. **TOPICS** (<ins>topic_id</ins>, subject_id*, topic_name, description)
   - *Foreign Key:* `subject_id` references `SUBJECTS(subject_id)` ON DELETE CASCADE
5. **SENIOR_EXPERTISE** (<ins>expertise_id</ins>, senior_id*, subject_id*, topic_id*, proficiency_level, years_of_experience)
   - *Foreign Keys:* `senior_id` references `STUDENTS(student_id)`, `subject_id` references `SUBJECTS(subject_id)`, `topic_id` references `TOPICS(topic_id)`
   - *Candidate Key / Unique Constraint:* `(senior_id, subject_id, topic_id)`
6. **REQUESTS** (<ins>request_id</ins>, junior_id*, category, subject_id*, topic_id*, title, description, status, preferred_time, created_at)
   - *Foreign Keys:* `junior_id` references `STUDENTS(student_id)`, `subject_id` references `SUBJECTS(subject_id)`, `topic_id` references `TOPICS(topic_id)`
7. **CONNECTIONS** (<ins>connection_id</ins>, request_id*, senior_id*, status, request_message, senior_reply, meeting_link_or_venue, accepted_at, completed_at, created_at)
   - *Foreign Keys:* `request_id` references `REQUESTS(request_id)`, `senior_id` references `STUDENTS(student_id)`
   - *Unique Constraint:* `(request_id, senior_id)`
8. **FEEDBACK** (<ins>feedback_id</ins>, connection_id*, rating, clarity_rating, behavior_rating, comment, created_at)
   - *Foreign Key:* `connection_id` references `CONNECTIONS(connection_id)` ON DELETE CASCADE (Unique 1:1)
9. **RESOURCES** (<ins>resource_id</ins>, uploaded_by*, subject_id*, topic_id*, title, type, link, downloads_count, created_at)
   - *Foreign Keys:* `uploaded_by` references `USERS(user_id)`, `subject_id` references `SUBJECTS(subject_id)`, `topic_id` references `TOPICS(topic_id)`
10. **FACULTY** (<ins>faculty_id</ins>, name, department, designation, email, cabin_location)
11. **FACULTY_REVIEWS** (<ins>review_id</ins>, faculty_id*, student_id*, subject_id*, rating, teaching_style, exam_strictness, comment, is_anonymous, created_at)
    - *Foreign Keys:* `faculty_id` references `FACULTY(faculty_id)`, `student_id` references `STUDENTS(student_id)`, `subject_id` references `SUBJECTS(subject_id)`
12. **ROADMAPS** (<ins>roadmap_id</ins>, title, category, description, created_by*, created_at)
    - *Foreign Key:* `created_by` references `USERS(user_id)`
13. **ROADMAP_STEPS** (<ins>step_id</ins>, roadmap_id*, step_order, title, description, recommended_duration, resource_link)
    - *Foreign Key:* `roadmap_id` references `ROADMAPS(roadmap_id)` ON DELETE CASCADE

