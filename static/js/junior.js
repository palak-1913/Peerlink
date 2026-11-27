// =============================================================================
// CampusMentor - Junior Module Controller
// Requests, Match Ranking with Scoring Breakdown, Connections, and Feedback
// =============================================================================

const JuniorController = {
  currentSubjects: [],
  selectedRequestId: null,
  activeFeedbackConnectionId: null,

  init() {
    this.bindEvents();
    this.loadSubjectsForDropdown();
  },

  bindEvents() {
    // New Request Button & Modal
    const btnNewReq = document.getElementById('btn-new-request');
    if (btnNewReq) {
      btnNewReq.addEventListener('click', () => this.openNewRequestModal());
    }

    const formNewReq = document.getElementById('form-new-request');
    if (formNewReq) {
      formNewReq.addEventListener('submit', (e) => this.submitNewRequest(e));
    }

    // Cascading dropdown: Subject -> Topics
    const subjectSelect = document.getElementById('req-subject-select');
    if (subjectSelect) {
      subjectSelect.addEventListener('change', (e) => this.onSubjectChange(e.target.value));
    }

    // Feedback Form Submission
    const formFeedback = document.getElementById('form-feedback');
    if (formFeedback) {
      formFeedback.addEventListener('submit', (e) => this.submitFeedback(e));
    }
  },

  async loadSubjectsForDropdown() {
    try {
      const res = await fetch('/api/catalog/subjects');
      if (res.ok) {
        this.currentSubjects = await res.json();
        const select = document.getElementById('req-subject-select');
        if (select) {
          select.innerHTML = '<option value="">-- Choose Subject --</option>';
          this.currentSubjects.forEach(s => {
            select.innerHTML += `<option value="${s.subject_id}">${s.subject_code} - ${s.name} (Sem ${s.semester})</option>`;
          });
        }
      }
    } catch (err) {
      console.error('Failed to load subjects:', err);
    }
  },

  onSubjectChange(subjectId) {
    const topicSelect = document.getElementById('req-topic-select');
    if (!topicSelect) return;

    topicSelect.innerHTML = '<option value="">-- Entire Subject (No specific topic) --</option>';
    if (!subjectId) return;

    const sub = this.currentSubjects.find(s => s.subject_id == subjectId);
    if (sub && sub.topics) {
      sub.topics.forEach(t => {
        topicSelect.innerHTML += `<option value="${t.topic_id}">${t.topic_name}</option>`;
      });
    }
  },

  async loadRequests() {
    const container = document.getElementById('junior-requests-list');
    if (!container) return;

    container.innerHTML = '<div style="padding: 2rem; text-align: center; color: var(--text-muted);">Loading requests...</div>';

    try {
      const res = await fetch('/api/junior/requests');
      const requests = await res.json();

      if (!requests || requests.length === 0) {
        container.innerHTML = `
          <div class="card" style="text-align: center; padding: 3rem;">
            <h3>No requests posted yet</h3>
            <p style="color: var(--text-muted); margin: 0.5rem 0 1.5rem;">Have questions about DBMS, OS, or placements? Ask our campus seniors!</p>
            <button class="btn btn-primary" onclick="JuniorController.openNewRequestModal()">+ Create Your First Request</button>
          </div>
        `;
        return;
      }

      container.innerHTML = '';
      requests.forEach(req => {
        const badgeClass = `badge-${req.status.toLowerCase()}`;
        const card = document.createElement('div');
        card.className = 'card';
        card.style.marginBottom = '1rem';
        card.innerHTML = `
          <div style="display: flex; justify-content: space-between; align-items: flex-start; margin-bottom: 0.5rem;">
            <div>
              <span class="badge ${badgeClass}">${req.status.replace('_', ' ')}</span>
              <span class="pill-tag" style="margin-left: 6px;">${req.category}</span>
              <span class="pill-tag" style="background: #e0f2fe; color: #0369a1;">${req.subject_code}</span>
            </div>
            <small style="color: var(--text-muted);">${new Date(req.created_at).toLocaleDateString()}</small>
          </div>
          <h3 style="font-size: 1.15rem; font-weight: 700; margin-bottom: 0.4rem;">${req.title}</h3>
          <p style="color: var(--text-main); font-size: 0.9rem; margin-bottom: 0.75rem;">${req.description}</p>
          <div style="display: flex; justify-content: space-between; align-items: center; border-top: 1px solid var(--border-color); padding-top: 0.75rem; flex-wrap: gap;">
            <div style="font-size: 0.8rem; color: var(--text-muted);">
              <strong>Topic:</strong> ${req.topic_name} | <strong>Preferred:</strong> ${req.preferred_time || 'Flexible'}
            </div>
            <div style="display: flex; gap: 8px;">
              <button class="btn btn-primary btn-sm" onclick="JuniorController.viewRankedMatches(${req.request_id})">
                🎯 View Ranked Seniors
              </button>
              ${req.status === 'IN_PROGRESS' || req.status === 'MATCHED' ? `
                <button class="btn btn-success btn-sm" onclick="JuniorController.openFeedbackModalForRequest(${req.request_id})">
                  ⭐ Give Feedback
                </button>
              ` : ''}
            </div>
          </div>
        `;
        container.appendChild(card);
      });
    } catch (err) {
      container.innerHTML = `<div class="card" style="color: var(--danger);">Failed to load requests: ${err.message}</div>`;
    }
  },

  openNewRequestModal() {
    const modal = document.getElementById('modal-new-request');
    if (modal) modal.classList.add('active');
  },

  closeModal(modalId) {
    const modal = document.getElementById(modalId);
    if (modal) modal.classList.remove('active');
  },

  async submitNewRequest(e) {
    e.preventDefault();
    const payload = {
      category: document.getElementById('req-category').value,
      subject_id: document.getElementById('req-subject-select').value,
      topic_id: document.getElementById('req-topic-select').value || null,
      title: document.getElementById('req-title').value,
      description: document.getElementById('req-description').value,
      preferred_time: document.getElementById('req-preferred-time').value
    };

    try {
      const res = await fetch('/api/junior/requests', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(payload)
      });
      const data = await res.json();
      if (data.success) {
        App.showToast('Request submitted! Matching engine running...', 'success');
        this.closeModal('modal-new-request');
        document.getElementById('form-new-request').reset();
        await this.loadRequests();
        // Automatically open ranked matches for this new request
        if (data.request_id) {
          this.viewRankedMatches(data.request_id);
        }
      } else {
        App.showToast(data.error || 'Failed to submit request', 'error');
      }
    } catch (err) {
      App.showToast('Error: ' + err.message, 'error');
    }
  },

  async viewRankedMatches(requestId) {
    this.selectedRequestId = requestId;
    const modal = document.getElementById('modal-matched-seniors');
    const container = document.getElementById('matched-seniors-container');
    if (!modal || !container) return;

    modal.classList.add('active');
    container.innerHTML = '<div style="text-align: center; padding: 2rem;">Computing ranking scores with SQL algorithm...</div>';

    try {
      const res = await fetch(`/api/junior/match_seniors/${requestId}`);
      const data = await res.json();

      if (!data.seniors || data.seniors.length === 0) {
        container.innerHTML = `
          <div style="text-align: center; padding: 2rem;">
            <h4>No matched seniors found for this exact topic yet</h4>
            <p style="color: var(--text-muted); margin-top: 0.5rem;">Try asking for general subject guidance or browse active seniors in the catalog.</p>
          </div>
        `;
        return;
      }

      container.innerHTML = `
        <div style="background: #f1f5f9; padding: 10px 14px; border-radius: var(--radius-md); margin-bottom: 1rem; font-size: 0.85rem;">
          <strong>DBMS Ranking Formula:</strong> 
          <code style="background: #e2e8f0; padding: 2px 6px; border-radius: 4px;">Score = (Topic × 5) + (Subject × 3) + (AvgRating × 2) + (Avail × 2) + (CGPA / 5)</code>
        </div>
      `;

      data.seniors.forEach((s, idx) => {
        const isConnected = !!s.connection_status;
        const card = document.createElement('div');
        card.className = `match-card ${idx === 0 ? 'featured' : ''}`;
        card.style.marginBottom = '1rem';

        card.innerHTML = `
          ${idx === 0 ? '<div class="rank-ribbon">⭐ Top Recommendation</div>' : ''}
          <div class="senior-header">
            <img src="${s.avatar_url || 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=150'}" class="senior-avatar-lg" alt="${s.name}">
            <div>
              <div class="senior-name">${s.name}</div>
              <div class="senior-meta">${s.branch} • Semester ${s.semester} • CGPA: <strong>${s.cgpa}</strong></div>
              <div style="margin-top: 2px;">
                <span class="pill-tag" style="background: #dbeafe; color: #1e40af;">Proficiency: ${s.proficiency_level}</span>
                <span class="pill-tag ${s.is_available ? 'badge-resolved' : 'badge-rejected'}">${s.is_available ? 'Available' : 'Busy'}</span>
              </div>
            </div>
          </div>

          <p style="font-size: 0.85rem; color: var(--text-main); margin-bottom: 0.5rem;">${s.bio || 'Campus senior ready to mentor juniors.'}</p>

          <div class="match-score-badge">
            <div>
              <div class="score-number">${s.match_score} pts</div>
              <div class="score-formula-tip">
                Breakdown: Topic(+${s.score_breakdown.topic_points}) + Sub(+${s.score_breakdown.subject_points}) + Rating(+${s.score_breakdown.rating_points}) + Avail(+${s.score_breakdown.availability_points}) + CGPA(+${s.score_breakdown.cgpa_points})
              </div>
            </div>
            <div style="text-align: right;">
              <div style="color: #f59e0b; font-weight: 700;">★ ${s.avg_rating} / 5.0</div>
              <small style="color: var(--text-muted);">${s.total_reviews} reviews</small>
            </div>
          </div>

          <div style="text-align: right; margin-top: 0.5rem;">
            ${isConnected ? `
              <span class="badge badge-${s.connection_status.toLowerCase()}">${s.connection_status}</span>
            ` : `
              <button class="btn btn-primary btn-sm" onclick="JuniorController.sendConnection(${requestId}, ${s.student_id}, '${s.name}')">
                🤝 Send Connection Request
              </button>
            `}
          </div>
        `;
        container.appendChild(card);
      });
    } catch (err) {
      container.innerHTML = `<div style="color: var(--danger);">Failed to match seniors: ${err.message}</div>`;
    }
  },

  async sendConnection(requestId, seniorId, seniorName) {
    const msg = prompt(`Enter a note for ${seniorName}:`, 'Hi! Would appreciate 20 mins to clarify this concept.');
    if (msg === null) return;

    try {
      const res = await fetch('/api/junior/send_connection', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ request_id: requestId, senior_id: seniorId, message: msg })
      });
      const data = await res.json();
      if (data.success) {
        App.showToast(`Connection request sent to ${seniorName}!`, 'success');
        this.viewRankedMatches(requestId);
        this.loadRequests();
      } else {
        App.showToast(data.error || 'Failed to send connection', 'error');
      }
    } catch (err) {
      App.showToast('Error: ' + err.message, 'error');
    }
  },

  openFeedbackModalForRequest(requestId) {
    // Locate active connection
    fetch(`/api/junior/match_seniors/${requestId}`)
      .then(r => r.json())
      .then(d => {
        const connectedSenior = d.seniors.find(s => s.connection_id);
        if (connectedSenior) {
          this.activeFeedbackConnectionId = connectedSenior.connection_id;
          const modal = document.getElementById('modal-feedback');
          if (modal) modal.classList.add('active');
        } else {
          App.showToast('No active connection found to review.', 'info');
        }
      });
  },

  async submitFeedback(e) {
    e.preventDefault();
    if (!this.activeFeedbackConnectionId) {
      App.showToast('Connection ID missing.', 'error');
      return;
    }

    const payload = {
      connection_id: this.activeFeedbackConnectionId,
      rating: document.getElementById('fb-rating').value,
      clarity_rating: document.getElementById('fb-clarity').value,
      behavior_rating: document.getElementById('fb-behavior').value,
      comment: document.getElementById('fb-comment').value
    };

    try {
      const res = await fetch('/api/junior/feedback', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(payload)
      });
      const data = await res.json();
      if (data.success) {
        App.showToast('Feedback submitted! ' + data.message, 'success');
        this.closeModal('modal-feedback');
        document.getElementById('form-feedback').reset();
        this.loadRequests();
      } else {
        App.showToast(data.error || 'Failed to submit feedback', 'error');
      }
    } catch (err) {
      App.showToast('Error: ' + err.message, 'error');
    }
  }
};

window.JuniorController = JuniorController;

