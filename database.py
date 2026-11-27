import sqlite3
import os
import time
from config import Config

def get_db_connection():
    """
    Returns a database connection.
    Defaults to SQLite for instant zero-dependency execution,
    or MySQL if configured and available.
    """
    if Config.DB_TYPE == 'mysql':
        try:
            import mysql.connector
            conn = mysql.connector.connect(
                host=Config.MYSQL_HOST,
                port=Config.MYSQL_PORT,
                user=Config.MYSQL_USER,
                password=Config.MYSQL_PASSWORD,
                database=Config.MYSQL_DB
            )
            return conn
        except Exception as e:
            print(f"[WARN] MySQL connection failed ({e}), falling back to SQLite.")
    
    # SQLite connection
    conn = sqlite3.connect(Config.SQLITE_PATH)
    conn.row_factory = sqlite3.Row
    conn.execute("PRAGMA foreign_keys = ON;")
    return conn

def init_db(force_reseed=False):
    """
    Initializes the SQLite database with Schema, Views, Triggers, and Seed Data.
    """
    db_exists = os.path.exists(Config.SQLITE_PATH)
    if db_exists and not force_reseed:
        return
    
    if db_exists and force_reseed:
        try:
            os.remove(Config.SQLITE_PATH)
        except Exception:
            pass

    print("[INFO] Initializing CampusMentor database...")
    conn = sqlite3.connect(Config.SQLITE_PATH)
    cursor = conn.cursor()
    cursor.execute("PRAGMA foreign_keys = ON;")

    # Read and execute 01_schema.sql
    schema_path = os.path.join(Config.BASE_DIR, 'database', '01_schema.sql')
    if os.path.exists(schema_path):
        with open(schema_path, 'r', encoding='utf-8') as f:
            cursor.executescript(f.read())
        print("[INFO] Schema created.")

    # Read and execute 02_seed_data.sql
    seed_path = os.path.join(Config.BASE_DIR, 'database', '02_seed_data.sql')
    if os.path.exists(seed_path):
        with open(seed_path, 'r', encoding='utf-8') as f:
            cursor.executescript(f.read())
        print("[INFO] Seed data inserted.")

    # Read and execute 03_views.sql
    views_path = os.path.join(Config.BASE_DIR, 'database', '03_views.sql')
    if os.path.exists(views_path):
        with open(views_path, 'r', encoding='utf-8') as f:
            cursor.executescript(f.read())
        print("[INFO] Database Views created.")

    # Create SQLite Triggers
    create_sqlite_triggers(cursor)

    conn.commit()
    conn.close()
    print("[INFO] Database initialized successfully with 50+ records.")

def create_sqlite_triggers(cursor):
    """
    Creates SQLite triggers replicating the DBMS triggers for feedback and session lifecycle.
    """
    # Trigger 1: Auto-update senior's average rating & review count upon feedback insertion
    cursor.execute("""
    CREATE TRIGGER IF NOT EXISTS trg_after_feedback_insert_sqlite
    AFTER INSERT ON feedback
    BEGIN
        UPDATE students
        SET 
            avg_rating = (
                SELECT ROUND(AVG(fb.rating), 2)
                FROM feedback fb
                INNER JOIN connections c ON fb.connection_id = c.connection_id
                WHERE c.senior_id = (SELECT senior_id FROM connections WHERE connection_id = NEW.connection_id)
            ),
            total_reviews = (
                SELECT COUNT(fb.feedback_id)
                FROM feedback fb
                INNER JOIN connections c ON fb.connection_id = c.connection_id
                WHERE c.senior_id = (SELECT senior_id FROM connections WHERE connection_id = NEW.connection_id)
            )
        WHERE student_id = (
            SELECT senior_id FROM connections WHERE connection_id = NEW.connection_id
        );
    END;
    """)

    # Trigger 2: Auto-update request status when connection is accepted
    cursor.execute("""
    CREATE TRIGGER IF NOT EXISTS trg_after_connection_accepted_sqlite
    AFTER UPDATE OF status ON connections
    WHEN NEW.status = 'ACCEPTED' AND OLD.status != 'ACCEPTED'
    BEGIN
        UPDATE requests
        SET status = 'IN_PROGRESS'
        WHERE request_id = NEW.request_id;
    END;
    """)

    # Trigger 3: Auto-update request status when connection is completed
    cursor.execute("""
    CREATE TRIGGER IF NOT EXISTS trg_after_connection_completed_sqlite
    AFTER UPDATE OF status ON connections
    WHEN NEW.status = 'COMPLETED' AND OLD.status != 'COMPLETED'
    BEGIN
        UPDATE requests
        SET status = 'RESOLVED'
        WHERE request_id = NEW.request_id;
    END;
    """)

def calculate_senior_match_score(senior_id, subject_id, topic_id):
    """
    Python/SQL scoring logic matching the formula:
    Score = (topic_match * 5) + (subject_match * 3) + (avg_rating * 2) + (availability * 2) + (cgpa / 5)
    """
    conn = get_db_connection()
    cursor = conn.cursor()
    
    # Check topic match
    cursor.execute("""
        SELECT COUNT(*) as cnt FROM senior_expertise
        WHERE senior_id = ? AND subject_id = ? AND topic_id = ? AND topic_id IS NOT NULL
    """, (senior_id, subject_id, topic_id))
    topic_match = cursor.fetchone()['cnt']

    # Check subject match
    cursor.execute("""
        SELECT COUNT(*) as cnt FROM senior_expertise
        WHERE senior_id = ? AND subject_id = ?
    """, (senior_id, subject_id))
    subject_match = cursor.fetchone()['cnt']

    # Fetch student attributes
    cursor.execute("""
        SELECT avg_rating, is_available, cgpa FROM students
        WHERE student_id = ?
    """, (senior_id,))
    row = cursor.fetchone()
    conn.close()

    if not row:
        return 0.0

    avg_rating = float(row['avg_rating'] or 0.0)
    is_available = int(row['is_available'] or 0)
    cgpa = float(row['cgpa'] or 0.0)

    score = (topic_match * 5.0) + (3.0 if subject_match > 0 else 0.0) + (avg_rating * 2.0) + (is_available * 2.0) + (cgpa / 5.0)
    return round(score, 2)

def execute_accept_connection_transaction(connection_id, senior_id, meeting_link):
    """
    Demonstrates an ACID transaction.
    If anything fails, automatic rollback is triggered.
    """
    conn = get_db_connection()
    try:
        cursor = conn.cursor()
        
        # 1. Verify connection row
        cursor.execute("""
            SELECT request_id, status FROM connections
            WHERE connection_id = ? AND senior_id = ?
        """, (connection_id, senior_id))
        conn_row = cursor.fetchone()
        
        if not conn_row:
            return {"success": False, "error": "Connection not found or senior unauthorized."}
            
        if conn_row['status'] != 'PENDING':
            return {"success": False, "error": f"Connection is already {conn_row['status']}."}
            
        request_id = conn_row['request_id']

        # 2. Update connection status
        cursor.execute("""
            UPDATE connections
            SET status = 'ACCEPTED',
                meeting_link_or_venue = ?,
                accepted_at = CURRENT_TIMESTAMP
            WHERE connection_id = ?
        """, (meeting_link, connection_id))

        # 3. Update request status to IN_PROGRESS
        cursor.execute("""
            UPDATE requests
            SET status = 'IN_PROGRESS'
            WHERE request_id = ?
        """, (request_id,))

        conn.commit()
        return {
            "success": True, 
            "message": "Transaction committed successfully: Connection accepted and session scheduled."
        }
    except Exception as e:
        conn.rollback()
        return {"success": False, "error": f"Transaction rolled back due to error: {str(e)}"}
    finally:
        conn.close()

def query_explain_plan(sql_query, params=()):
    """
    Executes EXPLAIN QUERY PLAN in SQLite to demonstrate Index Usage vs Full Table Scan for PBL viva.
    """
    conn = get_db_connection()
    cursor = conn.cursor()
    explain_sql = f"EXPLAIN QUERY PLAN {sql_query}"
    start_time = time.perf_counter()
    cursor.execute(explain_sql, params)
    plan_rows = [dict(row) for row in cursor.fetchall()]
    
    # Run the actual query to measure execution time in milliseconds
    cursor.execute(sql_query, params)
    data_rows = [dict(row) for row in cursor.fetchall()]
    elapsed_ms = round((time.perf_counter() - start_time) * 1000, 3)
    conn.close()
    
    return {
        "execution_time_ms": elapsed_ms,
        "rows_returned": len(data_rows),
        "query_plan": plan_rows
    }

