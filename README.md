# CampusMentor: Senior–Junior Connect & Academic Mentorship Platform
> **DBMS PBL (Project Based Learning) Complete Submission Package**  
> *A Production-Ready, Full-Stack Relational Database System Normalized up to BCNF with Automated Ranking, Event Triggers, ACID Transactions, and Interactive Viva Demonstration Suite.*

---

## 🌟 Project Overview

**CampusMentor** solves the unstructured student guidance problem on college campuses. Instead of lost queries on WhatsApp or Telegram, juniors submit their academic requirements (e.g., *"DBMS 1NF to BCNF Normalization"*, *"OS CPU Scheduling"*, *"Placement Roadmap"*), and the system **algorithmically matches and ranks the top seniors** based on topic proficiencies, ratings, availability, and academic merit.

### Key Highlights
- **12 Fully Normalized Tables (BCNF):** Users, Students, Subjects, Topics, Senior_Expertise, Requests, Connections, Resources, Faculty, Faculty_Reviews, Feedback, Roadmaps, and Roadmap_Steps.
- **Dual Database Engine Architecture:**
  - **SQLite3:** Zero-configuration, runs out-of-the-box on **any** machine with 50+ preloaded realistic records, triggers, and views!
  - **MySQL 8.0:** Pure SQL scripts (`database/*.sql`) ready for MySQL Workbench, phpMyAdmin, or CLI.
- **Weighted Mathematical Matching Query:**
  $$\text{Score} = (\text{Topic Match} \times 5) + (\text{Subject Match} \times 3) + (\text{Avg Rating} \times 2) + (\text{Availability} \times 2) + \frac{\text{CGPA}}{5}$$
- **Live DBMS Viva Explorer:** Live SQL Console, Event Trigger Simulation, ACID Transaction tester, and B-Tree Index EXPLAIN query plan inspector directly in the web UI!
- **Complete Academic Documentation:** Full university-grade PBL Report, Mermaid ER Diagram, Normalization Proof, and Top 25 Viva Questions & Answers.

---

## 🚀 Quick Start (Run in 10 Seconds)

### Step 1: Open Terminal in the project directory
```bash
cd "c:\Users\nikhi\Desktop\DBMS PBL"
```

### Step 2: Launch the Application
Simply double-click `run.bat` or run:
```bash
python app.py
```

### Step 3: Open in your Browser
Navigate to:
```
http://127.0.0.1:5000
```
*The database (`campus_mentor.db`) is automatically created and populated with 50+ rich campus records on initial startup!*

---

## 👥 Demo Personas (1-Click Switcher in Navbar)

To make university viva demonstration smooth, the navbar features a **1-click persona switcher**:
1. **👶 Junior (Nikhil Gupta):** 2nd Year CSE student asking for help on DBMS Normalization and OS Scheduling.
2. **🧑‍🎓 Senior (Aarav Sharma):** Final Year CSE placed at Amazon (4.90 rating, DBMS & Systems specialist).
3. **👩‍🎓 Senior (Priya Patel):** Final Year IT placed at Microsoft (4.85 rating, DSA & Normalization lead).
4. **🛡️ Admin (System Controller):** Approves/verifies seniors, views platform KPI analytics, and inspects database views.

---

## 📁 Project Directory Structure

```
DBMS PBL/
├── app.py                      # Flask RESTful API & Web Application Server
├── config.py                   # App Configuration (SQLite / MySQL selector)
├── database.py                 # DB Layer (Queries, Triggers, Views, ACID Transactions)
├── campus_mentor.db            # Pre-populated SQLite Database (50+ records)
├── requirements.txt            # Python Dependencies
├── run.bat                     # Windows 1-Click Batch Launcher
├── run.ps1                     # PowerShell Launcher
│
├── database/                   # Standard SQL Scripts for MySQL Workbench / Evaluation
│   ├── 01_schema.sql           # DDL: All 12 tables, constraints, foreign keys, indexes
│   ├── 02_seed_data.sql        # DML: 50+ rich real-world campus records
│   ├── 03_views.sql            # 5 Virtual Tables (Leaderboards, analytics, workload)
│   ├── 04_triggers_procedures.sql # Stored Procedures, Functions, Triggers, ACID Transactions
│   ├── 05_complex_queries.sql  # 15+ Advanced Queries (Joins, Window functions, Subqueries)
│   ├── 06_rbac_security.sql    # Role-Based Access Control (DCL: Roles, GRANT, REVOKE)
│   └── 07_normalization_proof.sql # Academic Normalization Proof (UNF -> BCNF)
│
├── static/                     # Frontend Assets
│   ├── css/
│   │   └── styles.css          # Modern Tailwind-inspired design system
│   └── js/
│       ├── app.js              # State management, navigation, persona switching
│       ├── junior.js           # Junior requests, match ranking drawer, feedback
│       ├── senior.js           # Senior incoming connections, ACID accept, expertise tags
│       ├── admin.js            # Admin KPI metrics, senior approvals, views inspector
│       ├── roadmaps_resources.js # Curated roadmaps, resources, faculty reviews
│       └── dbms_explorer.js    # Interactive Live SQL Console & DBMS Viva Suite
│
├── templates/
│   └── index.html              # Sleek, responsive Single Page Application (SPA)
│
└── docs/                       # Complete Academic Viva & PBL Package
    ├── DBMS_PBL_PROJECT_REPORT.md # Comprehensive university PBL project report
    ├── ER_DIAGRAM.md           # Mermaid ER diagram & Relational Schema Mapping
    ├── NORMALIZATION_PROOF.md  # Detailed UNF -> 1NF -> 2NF -> 3NF -> BCNF proofs
    └── VIVA_CHEAT_SHEET.md     # Top 25 DBMS viva questions with exact answers
```

---

## 🎯 Live Viva Demonstration Script (Step-by-Step)

When demonstrating this project to your professor or examiner, follow this 5-step scenario:

### 1. Show the Problem & Junior Request
1. Start with persona **Junior (Nikhil Gupta)**.
2. Click **"+ Ask For Help / Create Request"**.
3. Select **Subject: Database Management Systems**, **Topic: 1NF, 2NF, 3NF & BCNF Normalization**.
4. Title: *"Need urgent guidance on 1NF to BCNF Normalization"*.
5. Submit. It appears instantly in the Junior Portal!

### 2. Demonstrate Algorithmic Matching
1. Click **"🎯 View Ranked Seniors"** on the request.
2. Show the evaluator the **DBMS Ranking Formula** box.
3. Show why **Aarav Sharma** is ranked #1 (Score: 24.69) with the breakdown:
   - Topic Match: **+5 pts**
   - Subject Match: **+3 pts**
   - 4.90 Rating: **+9.8 pts**
   - Available: **+2 pts**
   - 9.45 CGPA: **+1.89 pts**
4. Click **"🤝 Send Connection Request"**.

### 3. Demonstrate ACID Transaction (Senior Acceptance)
1. In the top navbar, switch persona to **🧑‍🎓 Senior (Aarav Sharma)**.
2. In the Senior Workspace, point out the incoming request from Nikhil Gupta.
3. Click **"⚡ Accept (ACID Tx)"** and enter a Google Meet link.
4. Explain to the teacher:
   > *"This executed an ACID transaction block (`START TRANSACTION` ... `COMMIT`). It atomically updated the connection status to ACCEPTED, updated the request status to IN_PROGRESS, and locked the row against concurrency conflicts."*

### 4. Demonstrate DBMS Event Trigger (Auto-Rating Update)
1. Switch back to **👶 Junior (Nikhil Gupta)**.
2. Click **"⭐ Give Feedback"** on the active session.
3. Give **5 Stars** with a comment: *"Aarav cleared all my BCNF doubts!"* and submit.
4. Show the notification:
   > *"Database Trigger `trg_after_feedback_insert` fired automatically upon INSERT, recalculating the senior's average rating and total reviews without needing expensive table scans!"*

### 5. Demonstrate the "DBMS PBL Explorer" Tab
Switch to the **⚡ DBMS PBL Explorer** tab to show the examiner live database concepts:
- **Live SQL Terminal:** Click on quick pills like *"Core Senior Matching Query"*, *"Window Function: Branch Rank"*, or *"Aggregation + HAVING"*.
- **EXPLAIN Plan:** Click *"EXPLAIN Query Plan"* to prove that the optimizer uses the B-Tree index `idx_senior_expertise_lookup`.
- **Trigger Simulator:** Click *"Fire Trigger Live"* to see before/after state changes.
- **ACID Simulator:** Click *"Test COMMIT"* and *"Test ROLLBACK"* to prove transaction atomicity.
- **Table Schema:** Inspect columns and datatypes of all 12 tables.

---

## 🗄️ Database Concepts Summary Table

| DBMS Concept | Implementation in Project | File Reference |
| :--- | :--- | :--- |
| **ER Modeling** | 12 Entities with 1:1, 1:N, and M:N Cardinality | [`docs/ER_DIAGRAM.md`](file:///c:/Users/nikhi/Desktop/DBMS%20PBL/docs/ER_DIAGRAM.md) |
| **BCNF Normalization** | Zero partial/transitive dependencies; superkey determinants | [`docs/NORMALIZATION_PROOF.md`](file:///c:/Users/nikhi/Desktop/DBMS%20PBL/docs/NORMALIZATION_PROOF.md) |
| **Relational DDL** | Primary keys, foreign keys (`ON DELETE CASCADE`), CHECK | [`database/01_schema.sql`](file:///c:/Users/nikhi/Desktop/DBMS%20PBL/database/01_schema.sql) |
| **5 Virtual Views** | Pre-compiled views for leaderboards, analytics, workload | [`database/03_views.sql`](file:///c:/Users/nikhi/Desktop/DBMS%20PBL/database/03_views.sql) |
| **Event Triggers** | `trg_after_feedback_insert` auto-updates cached ratings | [`database/04_triggers_procedures.sql`](file:///c:/Users/nikhi/Desktop/DBMS%20PBL/database/04_triggers_procedures.sql) |
| **ACID Transactions** | Atomic connection scheduling with rollback on error | `execute_accept_connection_transaction()` |
| **B-Tree Indexes** | Composite indexes on foreign keys and search predicates | [`database/01_schema.sql`](file:///c:/Users/nikhi/Desktop/DBMS%20PBL/database/01_schema.sql) |
| **Window Functions** | `RANK()` and `DENSE_RANK()` over department partitions | [`database/05_complex_queries.sql`](file:///c:/Users/nikhi/Desktop/DBMS%20PBL/database/05_complex_queries.sql) |
| **RBAC Security** | DCL: `role_junior`, `role_senior`, `role_admin` permissions | [`database/06_rbac_security.sql`](file:///c:/Users/nikhi/Desktop/DBMS%20PBL/database/06_rbac_security.sql) |

---

## 🛠️ Switching to MySQL 8.0 (Optional)

If your college professor insists on running directly on MySQL Server or MySQL Workbench:
1. Open MySQL Workbench.
2. Run the SQL files in order from the `database/` directory:
   - `01_schema.sql`
   - `02_seed_data.sql`
   - `03_views.sql`
   - `04_triggers_procedures.sql`
   - `05_complex_queries.sql`
   - `06_rbac_security.sql`
3. In `config.py`, change:
   ```python
   DB_TYPE = 'mysql'
   MYSQL_USER = 'root'
   MYSQL_PASSWORD = 'your_mysql_password'
   MYSQL_DB = 'campus_mentor'
   ```
4. Restart `app.py`. The system connects directly to MySQL Server!

---

## 🏆 Assessment & Viva Checklist

- [x] Complete, working, responsive web application
- [x] 12 tables normalized to BCNF with data dictionary
- [x] 50+ realistic sample campus records
- [x] Matching algorithm with exact weighted scoring formula
- [x] Triggers, Views, Stored Procedures, and ACID transactions implemented
- [x] Role-Based Access Control (RBAC) with Junior, Senior, and Admin roles
- [x] Live DBMS Explorer with EXPLAIN query plan benchmarking
- [x] Complete PBL Report document ([`docs/DBMS_PBL_PROJECT_REPORT.md`](file:///c:/Users/nikhi/Desktop/DBMS%20PBL/docs/DBMS_PBL_PROJECT_REPORT.md))
- [x] Top 25 Viva Q&A cheat sheet ([`docs/VIVA_CHEAT_SHEET.md`](file:///c:/Users/nikhi/Desktop/DBMS%20PBL/docs/VIVA_CHEAT_SHEET.md))
- [x] One-click Windows launcher (`run.bat`)

