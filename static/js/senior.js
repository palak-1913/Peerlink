// =============================================================================
// CampusMentor - Senior Module Controller
// Mentorship Dashboard, ACID Connection Acceptance, Expertise Manager
// =============================================================================

const SeniorController = {
  currentSubjects: [],

  init() {
    this.bindEvents();
    this.loadSubjectsForExpertiseDropdown();
  },

  bindEvents() {
    // Add Expertise Form
    const formExp = document.getElementById('form-add-expertise');
    if (formExp) {
      formExp.addEventListener('submit', (e) => this.submitAddExpertise(e));
    }

    const expSubSelect = document.getElementById('exp-subject-select');
    if (expSubSelect) {
      expSubSelect.addEventListener('change', (e) => this.onExpertiseSubjectChange(e.target.value));
    }

    // Toggle Availability Button
    const btnAvail = document.getElementById('btn-toggle-availability');
    if (btnAvail) {
      btnAvail.addEventListener('click', () => this.toggleAvailability());
    }
  },

  async loadSubjectsForExpertiseDropdown() {
    try {
      const res = await fetch('/api/catalog/subjects');
      if (res.ok) {
        this.currentSubjects = await res.json();
        const select = document.getElementById('exp-subject-select');
        if (select) {
          select.innerHTML = '<option value="">-- Choose Subject --</option>';
          this.currentSubjects.forEach(s => {
            select.innerHTML += `<option value="${s.subject_id}">${s.subject_code} - ${s.name}</option>`;
          });
        }
      }
    } catch (err) {
      console.error('Failed to load subjects:', err);
    }
  },

  onExpertiseSubjectChange(subjectId) {
    const topicSelect = document.getElementById('exp-topic-select');
    if (!topicSelect) return;

    topicSelect.innerHTML = '<option value="">-- All Topics (Full Subject Expertise) --</option>';
    if (!subjectId) return;

    const sub = this.currentSubjects.find(s => s.subject_id == subjectId);
    if (sub && sub.topics) {
      sub.topics.forEach(t => {
        topicSelect.innerHTML += `<option value="${t.topic_id}">${t.topic_name}</option>`;
      });
    }
  },

  async loadDashboard() {
    try {
      const res = await fetch('/api/senior/dashboard');
      if (!res.ok) return;
      const data = await res.json();

      // Render stats
      const stats = data.stats || {};
      const elPending = document.getElementById('stat-senior-pending');
      const elActive = document.getElementById('stat-senior-active');
      const elCompleted = document.getElementById('stat-senior-completed');

      if (elPending) elPending.textContent = stats.pending_requests || 0;
      if (elActive) elActive.textContent = stats.active_sessions || 0;
      if (elCompleted) elCompleted.textContent = stats.completed_sessions || 0;

      // Render Connections
      this.renderConnections(data.connections || []);

      // Render Feedbacks
      this.renderFeedbacks(data.feedbacks || []);

      // Load expertise list
      this.loadExpertiseList();
    } catch (err) {
      console.error('Failed to load senior dashboard:', err);
    }
  },

  renderConnections(connections) {
    const container = document.getElementById('senior-connections-list');
    if (!container) return;

    if (connections.length === 0) {
      container.innerHTML = '<div class="card" style="text-align: center; color: var(--text-muted); padding: 2rem;">No connection requests received yet.</div>';
      return;
    }

    container.innerHTML = '';
    connections.forEach(c => {
      const isPending = c.status === 'PENDING';
      const isAccepted = c.status === 'ACCEPTED';
      const isCompleted = c.status === 'COMPLETED';

      const card = document.createElement('div');
      card.className = 'card';
      card.style.marginBottom = '1rem';
      card.innerHTML = `
        <div style="display: flex; justify-content: space-between; align-items: flex-start; margin-bottom: 0.5rem;">
          <div>
            <span class="badge badge-${c.status.toLowerCase()}">${c.status}</span>
            <span class="pill-tag" style="margin-left: 6px;">From: <strong>${c.junior_name}</strong> (${c.junior_email})</span>
          </div>
          <small style="color: var(--text-muted);">${new Date(c.created_at).toLocaleDateString()}</small>
        </div>

        <h4 style="font-weight: 700; margin-bottom: 0.25rem;">${c.title}</h4>
        <p style="font-size: 0.85rem; color: var(--text-muted); margin-bottom: 0.5rem;">
          Subject: <strong>${c.subject_name}</strong> | Topic: <strong>${c.topic_name}</strong>
        </p>

        <div style="background: #f8fafc; padding: 8px 12px; border-radius: var(--radius-sm); border-left: 3px solid var(--primary); margin-bottom: 0.75rem; font-size: 0.85rem;">
          "${c.request_message || 'Can you guide me on this topic?'}"
        </div>

        ${c.meeting_link_or_venue ? `
          <div style="font-size: 0.85rem; margin-bottom: 0.75rem; color: #0369a1;">
            📍 <strong>Session Venue / Link:</strong> <a href="${c.meeting_link_or_venue}" target="_blank">${c.meeting_link_or_venue}</a>
          </div>
        ` : ''}

        <div style="display: flex; justify-content: flex-end; gap: 8px; border-top: 1px solid var(--border-color); padding-top: 0.5rem;">
          ${isPending ? `
            <button class="btn btn-secondary btn-sm" onclick="SeniorController.rejectConnection(${c.connection_id})">Decline</button>
            <button class="btn btn-primary btn-sm" onclick="SeniorController.openAcceptModal(${c.connection_id})">⚡ Accept (ACID Tx)</button>
          ` : ''}
          ${isAccepted ? `
            <button class="btn btn-success btn-sm" onclick="SeniorController.completeConnection(${c.connection_id})">✓ Mark as Finished</button>
          ` : ''}
          ${isCompleted ? `
            <span style="font-size: 0.8rem; color: var(--success); font-weight: 600;">✓ Mentorship Completed</span>
          ` : ''}
        </div>
      `;
      container.appendChild(card);
    });
  },

  renderFeedbacks(feedbacks) {
    const container = document.getElementById('senior-feedback-list');
    if (!container) return;

    if (feedbacks.length === 0) {
      container.innerHTML = '<div style="color: var(--text-muted); font-size: 0.85rem;">No reviews received yet.</div>';
      return;
    }

    container.innerHTML = '';
    feedbacks.forEach(f => {
      const item = document.createElement('div');
      item.style.padding = '8px 0';
      item.style.borderBottom = '1px solid var(--border-color)';
      item.innerHTML = `
        <div style="display: flex; justify-content: space-between; align-items: center;">
          <span style="font-weight: 600; font-size: 0.85rem;">${f.junior_name}</span>
          <span style="color: #f59e0b; font-weight: 700; font-size: 0.85rem;">★ ${f.rating} / 5</span>
        </div>
        <p style="font-size: 0.8rem; color: var(--text-main); margin-top: 2px;">"${f.comment || 'Helpful session!'}"</p>
        <small style="color: var(--text-muted); font-size: 0.72rem;">On request: ${f.request_title}</small>
      `;
      container.appendChild(item);
    });
  },

  async loadExpertiseList() {
    const container = document.getElementById('senior-expertise-tags');
    if (!container) return;

    try {
      const res = await fetch('/api/senior/expertise');
      const list = await res.json();
      container.innerHTML = '';
      if (list.length === 0) {
        container.innerHTML = '<span style="color: var(--text-muted); font-size: 0.85rem;">No expertise tagged yet. Add subjects below.</span>';
        return;
      }

      list.forEach(item => {
        const span = document.createElement('span');
        span.className = 'pill-tag';
        span.style.background = '#eef2ff';
        span.style.color = '#3730a3';
        span.style.padding = '4px 10px';
        span.innerHTML = `<strong>${item.subject_code}</strong>: ${item.topic_name} (${item.proficiency_level})`;
        container.appendChild(span);
      });
    } catch (err) {
      console.error(err);
    }
  },

  async openAcceptModal(connectionId) {
    const link = prompt('Enter Meeting Link or Physical Venue:', 'Google Meet: meet.google.com/dbms-prep-session');
    if (link === null) return;

    try {
      const res = await fetch('/api/senior/accept_connection', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ connection_id: connectionId, meeting_link: link })
      });
      const data = await res.json();
      if (data.success) {
        App.showToast(data.message, 'success');
        this.loadDashboard();
      } else {
        App.showToast(data.error || 'Failed to accept', 'error');
      }
    } catch (err) {
      App.showToast('Error: ' + err.message, 'error');
    }
  },

  async rejectConnection(connectionId) {
    if (!confirm('Are you sure you want to decline this request?')) return;
    try {
      const res = await fetch('/api/senior/reject_connection', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ connection_id: connectionId })
      });
      const data = await res.json();
      if (data.success) {
        App.showToast(data.message, 'info');
        this.loadDashboard();
      }
    } catch (err) {
      App.showToast('Error: ' + err.message, 'error');
    }
  },

  async completeConnection(connectionId) {
    try {
      const res = await fetch('/api/junior/feedback', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ connection_id: connectionId, rating: 5, comment: 'Session successfully concluded.' })
      });
      App.showToast('Session marked completed!', 'success');
      this.loadDashboard();
    } catch (err) {
      App.showToast('Error: ' + err.message, 'error');
    }
  },

  async toggleAvailability() {
    try {
      const res = await fetch('/api/senior/toggle_availability', { method: 'POST' });
      const data = await res.json();
      if (data.success) {
        const text = data.is_available ? 'Available for Mentorship' : 'Currently Busy / Away';
        App.showToast(`Status updated: ${text}`, 'info');
        this.loadDashboard();
      }
    } catch (err) {
      App.showToast('Error: ' + err.message, 'error');
    }
  },

  async submitAddExpertise(e) {
    e.preventDefault();
    const payload = {
      subject_id: document.getElementById('exp-subject-select').value,
      topic_id: document.getElementById('exp-topic-select').value || null,
      proficiency_level: document.getElementById('exp-proficiency').value,
      years_of_experience: document.getElementById('exp-years').value
    };

    if (!payload.subject_id) {
      App.showToast('Please select a subject.', 'error');
      return;
    }

    try {
      const res = await fetch('/api/senior/expertise', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(payload)
      });
      const data = await res.json();
      if (data.success) {
        App.showToast('Subject domain added to your profile!', 'success');
        this.loadExpertiseList();
      } else {
        App.showToast(data.error || 'Failed to add expertise', 'error');
      }
    } catch (err) {
      App.showToast('Error: ' + err.message, 'error');
    }
  }
};

window.SeniorController = SeniorController;

