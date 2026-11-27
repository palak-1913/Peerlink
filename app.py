import os
import json
import sqlite3
import time
from flask import Flask, request, jsonify, render_template, session, send_from_directory
from flask_cors import CORS
from config import Config
import database

app = Flask(__name__, static_folder='static', template_folder='templates')
app.config.from_object(Config)
CORS(app)

# Ensure database is initialized
database.init_db()

# Set default demo user in session
@app.before_request
def make_session_permanent():
    session.permanent = True
    if 'user_id' not in session:
        # Default to Junior "Nikhil Gupta" (user_id = 9, student_id = 8)
        session['user_id'] = 9
        session['role'] = 'junior'
        session['name'] = 'Nikhil Gupta'
        session['student_id'] = 8

# Helper to fetch current user profile
def get_current_user_info():
    conn = database.get_db_connection()
    cursor = conn.cursor()
    user_id = session.get('user_id', 9)
    cursor.execute("""
        SELECT u.user_id, u.name, u.email, u.role, u.avatar_url,
               s.student_id, s.branch, s.semester, s.year_of_study, s.cgpa, 
               s.is_available, s.is_verified, s.avg_rating, s.total_reviews, s.bio
        FROM users u
        LEFT JOIN students s ON u.user_id = s.user_id
        WHERE u.user_id = ?
    """, (user_id,))
    row = cursor.fetchone()
    conn.close()
    return dict(row) if row else None

# =============================================================================
# HTML FRONTEND ROUTE
# =============================================================================
@app.route('/')
def index():
    return render_template('index.html')

# =============================================================================
# AUTHENTICATION & DEMO SWITCHER ROUTES
# =============================================================================
@app.route('/api/auth/current_user', methods=['GET'])
def current_user():
    user = get_current_user_info()
    if not user:
        return jsonify({"error": "User not found"}), 404
    return jsonify(user)

@app.route('/api/auth/switch_demo_user', methods=['POST'])
def switch_demo_user():
    data = request.json or {}
    target_role = data.get('role', 'junior')
    target_id = data.get('user_id')

    conn = database.get_db_connection()
    cursor = conn.cursor()

    if target_id:
        cursor.execute("SELECT u.user_id, u.name, u.role, s.student_id FROM users u LEFT JOIN students s ON u.user_id = s.user_id WHERE u.user_id = ?", (target_id,))
    else:
        # Predefined default demo personas
        if target_role == 'junior':
            cursor.execute("SELECT u.user_id, u.name, u.role, s.student_id FROM users u LEFT JOIN students s ON u.user_id = s.user_id WHERE u.email = 'nikhil.gupta@campus.edu'")
        elif target_role == 'senior':
            cursor.execute("SELECT u.user_id, u.name, u.role, s.student_id FROM users u LEFT JOIN students s ON u.user_id = s.user_id WHERE u.email = 'aarav.sharma@campus.edu'")
        elif target_role == 'senior_2':
            cursor.execute("SELECT u.user_id, u.name, u.role, s.student_id FROM users u LEFT JOIN students s ON u.user_id = s.user_id WHERE u.email = 'priya.patel@campus.edu'")
        elif target_role == 'admin':
            cursor.execute("SELECT u.user_id, u.name, u.role, s.student_id FROM users u LEFT JOIN students s ON u.user_id = s.user_id WHERE u.role = 'admin'")
        else:
            cursor.execute("SELECT u.user_id, u.name, u.role, s.student_id FROM users u LEFT JOIN students s ON u.user_id = s.user_id WHERE u.role = ? LIMIT 1", (target_role,))

    user = cursor.fetchone()
    conn.close()

    if not user:
        return jsonify({"error": "User persona not found"}), 404

    session['user_id'] = user['user_id']
    session['name'] = user['name']
    session['role'] = user['role']
    session['student_id'] = user['student_id']

    return jsonify({
        "success": True,
        "message": f"Switched active persona to {user['name']} ({user['role'].upper()})",
        "user": dict(user)
    })

@app.route('/api/auth/register', methods=['POST'])
def register():
    data = request.json or {}
    name = data.get('name', '').strip()
    email = data.get('email', '').strip()
    role = data.get('role', 'junior')
    branch = data.get('branch', 'Computer Science')
    semester = int(data.get('semester', 4))
    cgpa = float(data.get('cgpa', 8.0))
    bio = data.get('bio', '')

    if not name or not email:
        return jsonify({"error": "Name and email are required"}), 400

    conn = database.get_db_connection()
    cursor = conn.cursor()
    try:
        cursor.execute("""
            INSERT INTO users (name, email, password_hash, role)
            VALUES (?, ?, 'pbkdf2:user_hash', ?)
        """, (name, email, role))
        user_id = cursor.lastrowid

        year = (semester + 1) // 2
        is_verified = 1 if role == 'junior' else 0

        cursor.execute("""
            INSERT INTO students (user_id, branch, semester, year_of_study, bio, cgpa, is_available, is_verified)
            VALUES (?, ?, ?, ?, ?, ?, 1, ?)
        """, (user_id, branch, semester, year, bio, cgpa, is_verified))
        student_id = cursor.lastrowid

        conn.commit()

        session['user_id'] = user_id
        session['name'] = name
        session['role'] = role
        session['student_id'] = student_id

        return jsonify({
            "success": True, 
            "message": "Registration successful!",
            "user_id": user_id, 
            "student_id": student_id
        })
    except sqlite3.IntegrityError as e:
        conn.rollback()
        return jsonify({"error": f"Email already registered: {str(e)}"}), 400
    finally:
        conn.close()

# =============================================================================
# JUNIOR FUNCTIONALITY (Requests, Matches, Feedback)
# =============================================================================
@app.route('/api/junior/requests', methods=['GET'])
def get_junior_requests():
    student_id = session.get('student_id')
    conn = database.get_db_connection()
    cursor = conn.cursor()
    
    # If junior, return their requests; if admin, return all
    if session.get('role') == 'junior' and student_id:
        cursor.execute("""
            SELECT r.*, sub.name as subject_name, sub.subject_code,
                   COALESCE(t.topic_name, 'Entire Subject') as topic_name,
                   (SELECT COUNT(*) FROM connections c WHERE c.request_id = r.request_id) as connections_count
            FROM requests r
            INNER JOIN subjects sub ON r.subject_id = sub.subject_id
            LEFT JOIN topics t ON r.topic_id = t.topic_id
            WHERE r.junior_id = ?
            ORDER BY r.created_at DESC
        """, (student_id,))
    else:
        cursor.execute("""
            SELECT r.*, sub.name as subject_name, sub.subject_code,
                   COALESCE(t.topic_name, 'Entire Subject') as topic_name,
                   u.name as junior_name,
                   (SELECT COUNT(*) FROM connections c WHERE c.request_id = r.request_id) as connections_count
            FROM requests r
            INNER JOIN subjects sub ON r.subject_id = sub.subject_id
            LEFT JOIN topics t ON r.topic_id = t.topic_id
            INNER JOIN students st ON r.junior_id = st.student_id
            INNER JOIN users u ON st.user_id = u.user_id
            ORDER BY r.created_at DESC
        """)
        
    requests_data = [dict(row) for row in cursor.fetchall()]
    conn.close()
    return jsonify(requests_data)

@app.route('/api/junior/requests', methods=['POST'])
def create_junior_request():
    student_id = session.get('student_id')
    if not student_id:
        return jsonify({"error": "Unauthorized or not a student"}), 401
    
    data = request.json or {}
    category = data.get('category', 'Academic Help')
    subject_id = data.get('subject_id')
    topic_id = data.get('topic_id') or None
    title = data.get('title', '').strip()
    description = data.get('description', '').strip()
    preferred_time = data.get('preferred_time', 'Flexible')

    if not subject_id or not title or not description:
        return jsonify({"error": "Subject, title, and description are required"}), 400

    conn = database.get_db_connection()
    cursor = conn.cursor()
    cursor.execute("""
        INSERT INTO requests (junior_id, category, subject_id, topic_id, title, description, preferred_time, status)
        VALUES (?, ?, ?, ?, ?, ?, ?, 'OPEN')
    """, (student_id, category, subject_id, topic_id, title, description, preferred_time))
    request_id = cursor.lastrowid
    conn.commit()
    conn.close()

    return jsonify({
        "success": True, 
        "message": "Request created successfully!", 
        "request_id": request_id
    })

@app.route('/api/junior/match_seniors/<int:request_id>', methods=['GET'])
def match_seniors_for_request(request_id):
    """
    Ranks seniors using the formula:
    Score = (topic match * 5) + (subject match * 3) + (avg rating * 2) + (availability * 2) + (cgpa / 5)
    """
    conn = database.get_db_connection()
    cursor = conn.cursor()

    # Fetch request details
    cursor.execute("SELECT * FROM requests WHERE request_id = ?", (request_id,))
    req = cursor.fetchone()
    if not req:
        conn.close()
        return jsonify({"error": "Request not found"}), 404

    subject_id = req['subject_id']
    topic_id = req['topic_id']

    # Query all verified seniors with matching subject expertise
    cursor.execute("""
        SELECT 
            s.student_id,
            u.user_id,
            u.name as senior_name,
            u.email,
            u.avatar_url,
            s.branch,
            s.semester,
            s.cgpa,
            s.avg_rating,
            s.total_reviews,
            s.is_available,
            s.bio,
            se.proficiency_level,
            se.years_of_experience,
            se.topic_id as matched_topic_id,
            (CASE WHEN se.topic_id = ? AND ? IS NOT NULL THEN 1 ELSE 0 END) as exact_topic_match
        FROM students s
        INNER JOIN users u ON s.user_id = u.user_id
        INNER JOIN senior_expertise se ON s.student_id = se.senior_id
        WHERE u.role = 'senior' 
          AND s.is_verified = 1
          AND se.subject_id = ?
        ORDER BY exact_topic_match DESC, s.avg_rating DESC
    """, (topic_id, topic_id, subject_id))
    
    rows = cursor.fetchall()
    
    # Process unique seniors and compute score breakdown
    seniors_map = {}
    for r in rows:
        sid = r['student_id']
        if sid not in seniors_map:
            score = database.calculate_senior_match_score(sid, subject_id, topic_id)
            
            # Check if junior already sent a connection request to this senior
            cursor.execute("""
                SELECT status, connection_id FROM connections
                WHERE request_id = ? AND senior_id = ?
            """, (request_id, sid))
            existing_conn = cursor.fetchone()

            seniors_map[sid] = {
                "student_id": sid,
                "user_id": r['user_id'],
                "name": r['senior_name'],
                "email": r['email'],
                "avatar_url": r['avatar_url'],
                "branch": r['branch'],
                "semester": r['semester'],
                "cgpa": float(r['cgpa'] or 0.0),
                "avg_rating": float(r['avg_rating'] or 0.0),
                "total_reviews": r['total_reviews'],
                "is_available": bool(r['is_available']),
                "bio": r['bio'],
                "proficiency_level": r['proficiency_level'],
                "match_score": score,
                "score_breakdown": {
                    "topic_points": 5 if r['exact_topic_match'] else 0,
                    "subject_points": 3,
                    "rating_points": round(float(r['avg_rating'] or 0) * 2, 2),
                    "availability_points": 2 if r['is_available'] else 0,
                    "cgpa_points": round(float(r['cgpa'] or 0) / 5.0, 2)
                },
                "connection_status": existing_conn['status'] if existing_conn else None,
                "connection_id": existing_conn['connection_id'] if existing_conn else None
            }

    ranked_seniors = sorted(seniors_map.values(), key=lambda x: x['match_score'], reverse=True)
    conn.close()

    return jsonify({
        "request_id": request_id,
        "subject_id": subject_id,
        "topic_id": topic_id,
        "matched_count": len(ranked_seniors),
        "seniors": ranked_seniors
    })

@app.route('/api/junior/send_connection', methods=['POST'])
def send_connection_request():
    data = request.json or {}
    request_id = data.get('request_id')
    senior_id = data.get('senior_id')
    message = data.get('message', 'Hi, I need your mentorship on this topic!')

    if not request_id or not senior_id:
        return jsonify({"error": "request_id and senior_id are required"}), 400

    conn = database.get_db_connection()
    cursor = conn.cursor()
    try:
        cursor.execute("""
            INSERT INTO connections (request_id, senior_id, status, request_message)
            VALUES (?, ?, 'PENDING', ?)
        """, (request_id, senior_id, message))
        
        # Update request status to MATCHED
        cursor.execute("UPDATE requests SET status = 'MATCHED' WHERE request_id = ? AND status = 'OPEN'", (request_id,))
        
        conn.commit()
        return jsonify({"success": True, "message": "Connection request sent to senior!"})
    except sqlite3.IntegrityError:
        return jsonify({"error": "Connection request already sent to this senior."}), 400
    finally:
        conn.close()

@app.route('/api/junior/feedback', methods=['POST'])
def submit_feedback():
    data = request.json or {}
    connection_id = data.get('connection_id')
    rating = int(data.get('rating', 5))
    clarity_rating = int(data.get('clarity_rating', 5))
    behavior_rating = int(data.get('behavior_rating', 5))
    comment = data.get('comment', '').strip()

    if not connection_id:
        return jsonify({"error": "connection_id is required"}), 400

    conn = database.get_db_connection()
    cursor = conn.cursor()
    try:
        cursor.execute("""
            INSERT INTO feedback (connection_id, rating, clarity_rating, behavior_rating, comment)
            VALUES (?, ?, ?, ?, ?)
        """, (connection_id, rating, clarity_rating, behavior_rating, comment))
        
        # Mark connection as completed
        cursor.execute("UPDATE connections SET status = 'COMPLETED', completed_at = CURRENT_TIMESTAMP WHERE connection_id = ?", (connection_id,))
        
        conn.commit()

        # Fetch updated senior rating to demonstrate trigger effect
        cursor.execute("""
            SELECT s.student_id, s.avg_rating, s.total_reviews, u.name
            FROM students s
            INNER JOIN users u ON s.user_id = u.user_id
            INNER JOIN connections c ON s.student_id = c.senior_id
            WHERE c.connection_id = ?
        """, (connection_id,))
        senior_info = cursor.fetchone()

        return jsonify({
            "success": True,
            "message": "Feedback submitted! DBMS Trigger auto-updated senior rating cache.",
            "senior_updated": dict(senior_info) if senior_info else None
        })
    except sqlite3.IntegrityError as e:
        conn.rollback()
        return jsonify({"error": f"Feedback already submitted for this connection or error: {str(e)}"}), 400
    finally:
        conn.close()

# =============================================================================
# SENIOR FUNCTIONALITY (Dashboard, Accept/Reject, Expertise)
# =============================================================================
@app.route('/api/senior/dashboard', methods=['GET'])
def senior_dashboard():
    student_id = session.get('student_id')
    if not student_id:
        return jsonify({"error": "Unauthorized"}), 401

    conn = database.get_db_connection()
    cursor = conn.cursor()

    # Fetch stats
    cursor.execute("""
        SELECT 
            COUNT(c.connection_id) as total_connections,
            SUM(CASE WHEN c.status = 'PENDING' THEN 1 ELSE 0 END) as pending_requests,
            SUM(CASE WHEN c.status = 'ACCEPTED' THEN 1 ELSE 0 END) as active_sessions,
            SUM(CASE WHEN c.status = 'COMPLETED' THEN 1 ELSE 0 END) as completed_sessions
        FROM connections c
        WHERE c.senior_id = ?
    """, (student_id,))
    stats = dict(cursor.fetchone())

    # Fetch pending connections
    cursor.execute("""
        SELECT c.*, r.title, r.description, r.category, r.preferred_time,
               sub.name as subject_name,
               COALESCE(t.topic_name, 'Entire Subject') as topic_name,
               u.name as junior_name, u.email as junior_email
        FROM connections c
        INNER JOIN requests r ON c.request_id = r.request_id
        INNER JOIN subjects sub ON r.subject_id = sub.subject_id
        LEFT JOIN topics t ON r.topic_id = t.topic_id
        INNER JOIN students j_stu ON r.junior_id = j_stu.student_id
        INNER JOIN users u ON j_stu.user_id = u.user_id
        WHERE c.senior_id = ?
        ORDER BY c.created_at DESC
    """, (student_id,))
    connections = [dict(row) for row in cursor.fetchall()]

    # Fetch senior feedback reviews
    cursor.execute("""
        SELECT fb.*, r.title as request_title, u.name as junior_name
        FROM feedback fb
        INNER JOIN connections c ON fb.connection_id = c.connection_id
        INNER JOIN requests r ON c.request_id = r.request_id
        INNER JOIN students j_stu ON r.junior_id = j_stu.student_id
        INNER JOIN users u ON j_stu.user_id = u.user_id
        WHERE c.senior_id = ?
        ORDER BY fb.created_at DESC
    """, (student_id,))
    feedbacks = [dict(row) for row in cursor.fetchall()]

    conn.close()

    return jsonify({
        "stats": stats,
        "connections": connections,
        "feedbacks": feedbacks
    })

@app.route('/api/senior/accept_connection', methods=['POST'])
def accept_connection():
    student_id = session.get('student_id')
    data = request.json or {}
    connection_id = data.get('connection_id')
    venue_link = data.get('meeting_link', 'Google Meet: meet.google.com/campus-mentor-session')

    if not connection_id or not student_id:
        return jsonify({"error": "Missing connection_id or unauthorized"}), 400

    # Execute ACID transaction demonstration
    result = database.execute_accept_connection_transaction(connection_id, student_id, venue_link)
    if result.get("success"):
        return jsonify(result)
    else:
        return jsonify(result), 400

@app.route('/api/senior/reject_connection', methods=['POST'])
def reject_connection():
    student_id = session.get('student_id')
    data = request.json or {}
    connection_id = data.get('connection_id')

    conn = database.get_db_connection()
    cursor = conn.cursor()
    cursor.execute("""
        UPDATE connections 
        SET status = 'REJECTED' 
        WHERE connection_id = ? AND senior_id = ?
    """, (connection_id, student_id))
    conn.commit()
    conn.close()
    return jsonify({"success": True, "message": "Connection request declined."})

@app.route('/api/senior/expertise', methods=['GET', 'POST'])
def senior_expertise():
    student_id = session.get('student_id')
    conn = database.get_db_connection()
    cursor = conn.cursor()

    if request.method == 'POST':
        data = request.json or {}
        subject_id = data.get('subject_id')
        topic_id = data.get('topic_id') or None
        proficiency = data.get('proficiency_level', 'Intermediate')
        exp = int(data.get('years_of_experience', 1))

        try:
            cursor.execute("""
                INSERT INTO senior_expertise (senior_id, subject_id, topic_id, proficiency_level, years_of_experience)
                VALUES (?, ?, ?, ?, ?)
            """, (student_id, subject_id, topic_id, proficiency, exp))
            conn.commit()
            return jsonify({"success": True, "message": "Expertise added successfully!"})
        except sqlite3.IntegrityError:
            return jsonify({"error": "This subject/topic expertise is already added."}), 400
        finally:
            conn.close()

    # GET
    cursor.execute("""
        SELECT se.*, sub.name as subject_name, sub.subject_code,
               COALESCE(t.topic_name, 'All Topics (Full Subject)') as topic_name
        FROM senior_expertise se
        INNER JOIN subjects sub ON se.subject_id = sub.subject_id
        LEFT JOIN topics t ON se.topic_id = t.topic_id
        WHERE se.senior_id = ?
    """, (student_id,))
    expertise_list = [dict(row) for row in cursor.fetchall()]
    conn.close()
    return jsonify(expertise_list)

@app.route('/api/senior/toggle_availability', methods=['POST'])
def toggle_availability():
    student_id = session.get('student_id')
    conn = database.get_db_connection()
    cursor = conn.cursor()
    cursor.execute("""
        UPDATE students
        SET is_available = CASE WHEN is_available = 1 THEN 0 ELSE 1 END
        WHERE student_id = ?
    """, (student_id,))
    conn.commit()
    
    cursor.execute("SELECT is_available FROM students WHERE student_id = ?", (student_id,))
    new_status = cursor.fetchone()['is_available']
    conn.close()
    return jsonify({"success": True, "is_available": bool(new_status)})

# =============================================================================
# ACADEMIC CATALOG (Subjects, Topics, Resources, Faculty, Roadmaps)
# =============================================================================
@app.route('/api/catalog/subjects', methods=['GET'])
def get_subjects():
    conn = database.get_db_connection()
    cursor = conn.cursor()
    cursor.execute("SELECT * FROM subjects ORDER BY semester, name")
    subjects = [dict(row) for row in cursor.fetchall()]
    
    for s in subjects:
        cursor.execute("SELECT * FROM topics WHERE subject_id = ? ORDER BY topic_name", (s['subject_id'],))
        s['topics'] = [dict(t) for t in cursor.fetchall()]
        
    conn.close()
    return jsonify(subjects)

@app.route('/api/catalog/resources', methods=['GET', 'POST'])
def resources():
    conn = database.get_db_connection()
    cursor = conn.cursor()

    if request.method == 'POST':
        user_id = session.get('user_id')
        data = request.json or {}
        subject_id = data.get('subject_id')
        topic_id = data.get('topic_id') or None
        title = data.get('title', '').strip()
        rtype = data.get('type', 'Notes PDF')
        link = data.get('link', '').strip()

        if not subject_id or not title or not link:
            conn.close()
            return jsonify({"error": "Subject, title, and valid link are required"}), 400

        cursor.execute("""
            INSERT INTO resources (uploaded_by, subject_id, topic_id, title, type, link)
            VALUES (?, ?, ?, ?, ?, ?)
        """, (user_id, subject_id, topic_id, title, rtype, link))
        conn.commit()
        conn.close()
        return jsonify({"success": True, "message": "Resource shared with campus community!"})

    # GET
    subject_id = request.args.get('subject_id')
    query = """
        SELECT r.*, sub.name as subject_name, sub.subject_code,
               COALESCE(t.topic_name, 'General Subject') as topic_name,
               u.name as uploader_name
        FROM resources r
        INNER JOIN subjects sub ON r.subject_id = sub.subject_id
        LEFT JOIN topics t ON r.topic_id = t.topic_id
        INNER JOIN users u ON r.uploaded_by = u.user_id
    """
    params = []
    if subject_id:
        query += " WHERE r.subject_id = ?"
        params.append(subject_id)
    query += " ORDER BY r.downloads_count DESC, r.created_at DESC"

    cursor.execute(query, params)
    res_list = [dict(row) for row in cursor.fetchall()]
    conn.close()
    return jsonify(res_list)

@app.route('/api/catalog/faculty', methods=['GET', 'POST'])
def faculty_catalog():
    conn = database.get_db_connection()
    cursor = conn.cursor()

    if request.method == 'POST':
        # Submit new faculty review
        student_id = session.get('student_id')
        data = request.json or {}
        faculty_id = data.get('faculty_id')
        subject_id = data.get('subject_id')
        rating = int(data.get('rating', 5))
        teaching_style = data.get('teaching_style', 'Clear & Conceptual')
        exam_strictness = data.get('exam_strictness', 'Moderate')
        comment = data.get('comment', '').strip()
        is_anonymous = 1 if data.get('is_anonymous', True) else 0

        cursor.execute("""
            INSERT INTO faculty_reviews (faculty_id, student_id, subject_id, rating, teaching_style, exam_strictness, comment, is_anonymous)
            VALUES (?, ?, ?, ?, ?, ?, ?, ?)
        """, (faculty_id, student_id, subject_id, rating, teaching_style, exam_strictness, comment, is_anonymous))
        conn.commit()
        conn.close()
        return jsonify({"success": True, "message": "Faculty review posted successfully!"})

    # GET
    cursor.execute("""
        SELECT f.*, 
               COUNT(fr.review_id) as total_reviews,
               COALESCE(ROUND(AVG(fr.rating), 2), 0.0) as average_rating
        FROM faculty f
        LEFT JOIN faculty_reviews fr ON f.faculty_id = fr.faculty_id
        GROUP BY f.faculty_id
        ORDER BY average_rating DESC, total_reviews DESC
    """)
    faculty_list = [dict(row) for row in cursor.fetchall()]

    for f in faculty_list:
        cursor.execute("""
            SELECT fr.*, sub.name as subject_name,
                   CASE WHEN fr.is_anonymous = 1 THEN 'Anonymous Student' ELSE u.name END as reviewer_name
            FROM faculty_reviews fr
            INNER JOIN subjects sub ON fr.subject_id = sub.subject_id
            LEFT JOIN students st ON fr.student_id = st.student_id
            LEFT JOIN users u ON st.user_id = u.user_id
            WHERE fr.faculty_id = ?
            ORDER BY fr.created_at DESC
        """, (f['faculty_id'],))
        f['reviews'] = [dict(r) for r in cursor.fetchall()]

    conn.close()
    return jsonify(faculty_list)

@app.route('/api/catalog/roadmaps', methods=['GET'])
def get_roadmaps():
    conn = database.get_db_connection()
    cursor = conn.cursor()
    cursor.execute("""
        SELECT r.*, u.name as author_name
        FROM roadmaps r
        INNER JOIN users u ON r.created_by = u.user_id
        ORDER BY r.created_at DESC
    """)
    roadmaps = [dict(row) for row in cursor.fetchall()]

    for rm in roadmaps:
        cursor.execute("""
            SELECT * FROM roadmap_steps
            WHERE roadmap_id = ?
            ORDER BY step_order ASC
        """, (rm['roadmap_id'],))
        rm['steps'] = [dict(s) for s in cursor.fetchall()]

    conn.close()
    return jsonify(roadmaps)

# =============================================================================
# ADMIN DASHBOARD & VERIFICATION
# =============================================================================
@app.route('/api/admin/metrics', methods=['GET'])
def admin_metrics():
    conn = database.get_db_connection()
    cursor = conn.cursor()

    cursor.execute("SELECT COUNT(*) FROM users")
    total_users = cursor.fetchone()[0]

    cursor.execute("SELECT COUNT(*) FROM students WHERE user_id IN (SELECT user_id FROM users WHERE role = 'senior')")
    total_seniors = cursor.fetchone()[0]

    cursor.execute("SELECT COUNT(*) FROM students WHERE user_id IN (SELECT user_id FROM users WHERE role = 'junior')")
    total_juniors = cursor.fetchone()[0]

    cursor.execute("SELECT COUNT(*) FROM requests")
    total_requests = cursor.fetchone()[0]

    cursor.execute("SELECT COUNT(*) FROM connections WHERE status = 'COMPLETED'")
    resolved_sessions = cursor.fetchone()[0]

    cursor.execute("SELECT COUNT(*) FROM resources")
    total_resources = cursor.fetchone()[0]

    cursor.execute("SELECT COUNT(*) FROM feedback")
    total_feedbacks = cursor.fetchone()[0]

    conn.close()

    return jsonify({
        "total_users": total_users,
        "total_seniors": total_seniors,
        "total_juniors": total_juniors,
        "total_requests": total_requests,
        "resolved_sessions": resolved_sessions,
        "total_resources": total_resources,
        "total_feedbacks": total_feedbacks
    })

@app.route('/api/admin/seniors', methods=['GET'])
def admin_seniors_list():
    conn = database.get_db_connection()
    cursor = conn.cursor()
    cursor.execute("""
        SELECT s.student_id, u.user_id, u.name, u.email, s.branch, s.semester, s.cgpa,
               s.is_verified, s.is_available, s.avg_rating, s.total_reviews, s.bio,
               COUNT(se.expertise_id) as total_expertise_tags
        FROM students s
        INNER JOIN users u ON s.user_id = u.user_id
        LEFT JOIN senior_expertise se ON s.student_id = se.senior_id
        WHERE u.role = 'senior'
        GROUP BY s.student_id
        ORDER BY s.is_verified ASC, s.student_id DESC
    """)
    seniors = [dict(row) for row in cursor.fetchall()]
    conn.close()
    return jsonify(seniors)

@app.route('/api/admin/verify_senior/<int:student_id>', methods=['POST'])
def verify_senior(student_id):
    conn = database.get_db_connection()
    cursor = conn.cursor()
    cursor.execute("UPDATE students SET is_verified = 1 WHERE student_id = ?", (student_id,))
    conn.commit()
    conn.close()
    return jsonify({"success": True, "message": "Senior mentor verified and authorized!"})

@app.route('/api/admin/views/<view_name>', methods=['GET'])
def get_database_view_data(view_name):
    allowed_views = [
        'vw_top_rated_seniors',
        'vw_active_requests_detail',
        'vw_senior_workload_and_ratings',
        'vw_faculty_leaderboard',
        'vw_subject_resource_stats'
    ]
    if view_name not in allowed_views:
        return jsonify({"error": "Invalid view name"}), 400

    conn = database.get_db_connection()
    cursor = conn.cursor()
    cursor.execute(f"SELECT * FROM {view_name} LIMIT 50")
    data = [dict(row) for row in cursor.fetchall()]
    conn.close()
    return jsonify({"view": view_name, "count": len(data), "data": data})

# =============================================================================
# INTERACTIVE DBMS PLAYGROUND / VIVA DEMONSTRATION SUITE
# =============================================================================
@app.route('/api/dbms/tables', methods=['GET'])
def get_dbms_tables():
    conn = database.get_db_connection()
    cursor = conn.cursor()
    cursor.execute("SELECT name FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%' ORDER BY name")
    tables = [row['name'] for row in cursor.fetchall()]

    result = []
    for tbl in tables:
        cursor.execute(f"PRAGMA table_info({tbl})")
        columns = [dict(c) for c in cursor.fetchall()]
        cursor.execute(f"SELECT COUNT(*) as cnt FROM {tbl}")
        count = cursor.fetchone()['cnt']
        result.append({
            "table_name": tbl,
            "row_count": count,
            "columns": columns
        })

    conn.close()
    return jsonify(result)

@app.route('/api/dbms/run_query', methods=['POST'])
def run_custom_query():
    data = request.json or {}
    sql = data.get('query', '').strip()

    if not sql:
        return jsonify({"error": "SQL query is empty"}), 400

    # Safety check for demo: block DROP, ALTER in web console
    forbidden = ['DROP', 'ALTER', 'ATTACH', 'DETACH']
    for kw in forbidden:
        if kw in sql.upper():
            return jsonify({"error": f"Keyword '{kw}' is blocked in web demo for database safety."}), 400

    start_time = time.perf_counter()
    conn = database.get_db_connection()
    cursor = conn.cursor()
    try:
        cursor.execute(sql)
        elapsed_ms = round((time.perf_counter() - start_time) * 1000, 3)

        if sql.strip().upper().startswith('SELECT') or sql.strip().upper().startswith('EXPLAIN'):
            rows = cursor.fetchall()
            columns = [col[0] for col in cursor.description] if cursor.description else []
            data_rows = [dict(row) for row in rows]
            conn.close()
            return jsonify({
                "success": True,
                "execution_time_ms": elapsed_ms,
                "row_count": len(data_rows),
                "columns": columns,
                "rows": data_rows
            })
        else:
            conn.commit()
            affected = cursor.rowcount
            conn.close()
            return jsonify({
                "success": True,
                "execution_time_ms": elapsed_ms,
                "message": f"Query executed successfully. Affected rows: {affected}"
            })
    except Exception as e:
        conn.close()
        return jsonify({"success": False, "error": str(e)}), 400

@app.route('/api/dbms/explain_plan', methods=['POST'])
def explain_query_plan():
    data = request.json or {}
    sql = data.get('query', '')
    if not sql:
        # Default query for demonstrating B-tree index
        sql = "SELECT * FROM senior_expertise WHERE subject_id = 1 AND topic_id = 2"
    
    try:
        plan = database.query_explain_plan(sql)
        return jsonify({"success": True, "data": plan})
    except Exception as e:
        return jsonify({"success": False, "error": str(e)}), 400

@app.route('/api/dbms/test_acid', methods=['POST'])
def test_acid_simulation():
    data = request.json or {}
    simulate_failure = data.get('simulate_failure', False)

    conn = database.get_db_connection()
    cursor = conn.cursor()
    
    # Pick a sample pending connection
    cursor.execute("SELECT connection_id, request_id, senior_id FROM connections WHERE status = 'PENDING' LIMIT 1")
    pending = cursor.fetchone()

    if not pending:
        # Insert a temporary test connection
        cursor.execute("INSERT INTO connections (request_id, senior_id, status, request_message) VALUES (1, 1, 'PENDING', 'ACID Test Request')")
        conn.commit()
        connection_id = cursor.lastrowid
        senior_id = 1
    else:
        connection_id = pending['connection_id']
        senior_id = pending['senior_id']

    conn.close()

    if simulate_failure:
        # Intentionally trigger failure by passing invalid senior_id 99999
        res = database.execute_accept_connection_transaction(connection_id, 99999, 'Test Link')
        return jsonify({
            "simulation": "ACID Failure & Rollback Test",
            "passed": not res["success"],
            "details": res,
            "explanation": "Transaction automatically invoked ROLLBACK when constraint validation failed. State remained perfectly intact (Atomicity)."
        })
    else:
        # Genuine transaction execution
        res = database.execute_accept_connection_transaction(connection_id, senior_id, 'Google Meet: meet.google.com/acid-demo')
        return jsonify({
            "simulation": "ACID Success & Commit Test",
            "passed": res["success"],
            "details": res,
            "explanation": "Transaction executed both connection status change and request status change atomically, then invoked COMMIT."
        })

@app.route('/api/dbms/test_trigger', methods=['POST'])
def test_trigger_demonstration():
    conn = database.get_db_connection()
    cursor = conn.cursor()
    
    # Senior 1 before state
    cursor.execute("SELECT student_id, avg_rating, total_reviews FROM students WHERE student_id = 1")
    before_state = dict(cursor.fetchone())

    # Find or create a connection for Senior 1 without feedback
    cursor.execute("""
        SELECT c.connection_id 
        FROM connections c 
        LEFT JOIN feedback fb ON c.connection_id = fb.connection_id
        WHERE c.senior_id = 1 AND fb.feedback_id IS NULL
        LIMIT 1
    """)
    conn_row = cursor.fetchone()
    
    if not conn_row:
        # Create a sample completed connection
        cursor.execute("INSERT INTO connections (request_id, senior_id, status, meeting_link_or_venue) VALUES (1, 1, 'COMPLETED', 'Trigger Demo Room')")
        conn.commit()
        conn_id = cursor.lastrowid
    else:
        conn_id = conn_row['connection_id']

    # Insert feedback with 5-star rating to trigger update
    cursor.execute("""
        INSERT INTO feedback (connection_id, rating, clarity_rating, behavior_rating, comment)
        VALUES (?, 5, 5, 5, 'Live DBMS Trigger demonstration rating injection!')
    """, (conn_id,))
    conn.commit()

    # Senior 1 after state
    cursor.execute("SELECT student_id, avg_rating, total_reviews FROM students WHERE student_id = 1")
    after_state = dict(cursor.fetchone())
    conn.close()

    return jsonify({
        "success": True,
        "trigger_name": "trg_after_feedback_insert",
        "before_state": before_state,
        "after_state": after_state,
        "explanation": "DBMS Trigger fired immediately on INSERT into feedback, recalculated the average rating using AVG() and COUNT(), and updated the students cache table."
    })

# =============================================================================
# MAIN ENTRYPOINT
# =============================================================================
if __name__ == '__main__':
    port = int(os.getenv('PORT', 5000))
    print(f"\n==================================================================")
    print(f" CAMPUSMENTOR - DBMS PBL Senior–Junior Connect Platform")
    print(f" Server running at: http://127.0.0.1:{port}")
    print(f" SQLite DB: {Config.SQLITE_PATH}")
    print(f" Active engine: {Config.DB_TYPE.upper()}")
    print(f"==================================================================\n")
    app.run(host='0.0.0.0', port=port, debug=True)

