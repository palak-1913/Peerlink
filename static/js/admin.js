// =============================================================================
// CampusMentor - Admin Dashboard Controller
// System Metrics, Senior Verification Queue, and Database View Inspector
// =============================================================================

const AdminController = {
  init() {
    this.bindEvents();
  },

  bindEvents() {
    const viewSelect = document.getElementById('admin-view-select');
    if (viewSelect) {
      viewSelect.addEventListener('change', (e) => this.inspectView(e.target.value));
    }
  },

  async loadMetrics() {
    try {
      const res = await fetch('/api/admin/metrics');
      const metrics = await res.json();

      document.getElementById('metric-total-users').textContent = metrics.total_users || 0;
      document.getElementById('metric-total-seniors').textContent = metrics.total_seniors || 0;
      document.getElementById('metric-total-juniors').textContent = metrics.total_juniors || 0;
      document.getElementById('metric-total-requests').textContent = metrics.total_requests || 0;
      document.getElementById('metric-resolved-sessions').textContent = metrics.resolved_sessions || 0;
      document.getElementById('metric-total-resources').textContent = metrics.total_resources || 0;

      this.loadSeniorsQueue();
      this.inspectView('vw_top_rated_seniors');
    } catch (err) {
      console.error('Failed to load admin metrics:', err);
    }
  },

  async loadSeniorsQueue() {
    const container = document.getElementById('admin-seniors-tbody');
    if (!container) return;

    try {
      const res = await fetch('/api/admin/seniors');
      const seniors = await res.json();

      container.innerHTML = '';
      seniors.forEach(s => {
        const tr = document.createElement('tr');
        tr.innerHTML = `
          <td><strong>${s.name}</strong><br><small style="color: var(--text-muted);">${s.email}</small></td>
          <td>${s.branch} (Sem ${s.semester})</td>
          <td><strong>${s.cgpa}</strong></td>
          <td>★ ${s.avg_rating} (${s.total_reviews})</td>
          <td>${s.total_expertise_tags} subjects</td>
          <td>
            <span class="badge ${s.is_verified ? 'badge-resolved' : 'badge-pending'}">
              ${s.is_verified ? 'VERIFIED' : 'PENDING'}
            </span>
          </td>
          <td>
            ${s.is_verified ? `
              <span style="color: var(--success); font-weight: 600; font-size: 0.8rem;">✓ Approved</span>
            ` : `
              <button class="btn btn-primary btn-sm" onclick="AdminController.verifySenior(${s.student_id})">
                ✓ Verify Senior
              </button>
            `}
          </td>
        `;
        container.appendChild(tr);
      });
    } catch (err) {
      container.innerHTML = `<tr><td colspan="7" style="color: var(--danger);">Failed to load seniors: ${err.message}</td></tr>`;
    }
  },

  async verifySenior(studentId) {
    try {
      const res = await fetch(`/api/admin/verify_senior/${studentId}`, { method: 'POST' });
      const data = await res.json();
      if (data.success) {
        App.showToast(data.message, 'success');
        this.loadSeniorsQueue();
        this.loadMetrics();
      }
    } catch (err) {
      App.showToast('Error: ' + err.message, 'error');
    }
  },

  async inspectView(viewName) {
    const tableHeader = document.getElementById('admin-view-header');
    const tableBody = document.getElementById('admin-view-body');
    const countEl = document.getElementById('admin-view-count');
    if (!tableHeader || !tableBody) return;

    tableBody.innerHTML = '<tr><td colspan="8" style="text-align: center; padding: 1.5rem;">Querying database view...</td></tr>';

    try {
      const res = await fetch(`/api/admin/views/${viewName}`);
      const result = await res.json();

      if (!result.data || result.data.length === 0) {
        tableBody.innerHTML = '<tr><td colspan="8" style="text-align: center;">No records in this view.</td></tr>';
        return;
      }

      if (countEl) countEl.textContent = `${result.count} records returned`;

      // Extract columns dynamically
      const columns = Object.keys(result.data[0]);
      tableHeader.innerHTML = columns.map(c => `<th>${c.replace(/_/g, ' ')}</th>`).join('');

      tableBody.innerHTML = '';
      result.data.forEach(row => {
        const tr = document.createElement('tr');
        tr.innerHTML = columns.map(col => `<td>${row[col] !== null ? row[col] : '<em style="color: var(--text-light);">NULL</em>'}</td>`).join('');
        tableBody.appendChild(tr);
      });
    } catch (err) {
      tableBody.innerHTML = `<tr><td colspan="8" style="color: var(--danger);">Error loading view: ${err.message}</td></tr>`;
    }
  }
};

window.AdminController = AdminController;

