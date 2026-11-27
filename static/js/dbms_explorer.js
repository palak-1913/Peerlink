// =============================================================================
// CampusMentor - Interactive DBMS PBL Explorer & Viva Demonstration Suite
// Live SQL Console, Trigger Simulator, ACID Transactions, and Index Explain Plans
// =============================================================================

const DBMSExplorerController = {
  sampleQueries: {
    matching: `SELECT 
    s.student_id,
    u.name AS senior_name,
    s.branch,
    s.semester,
    s.cgpa,
    s.avg_rating,
    se.proficiency_level,
    (
        (CASE WHEN se.topic_id = 2 THEN 5.0 ELSE 0.0 END) +
        (CASE WHEN se.subject_id = 1 THEN 3.0 ELSE 0.0 END) +
        (s.avg_rating * 2.0) +
        (CASE WHEN s.is_available = 1 THEN 2.0 ELSE 0.0 END) +
        (s.cgpa / 5.0)
    ) AS calculated_match_score
FROM students s
INNER JOIN users u ON s.user_id = u.user_id
INNER JOIN senior_expertise se ON s.student_id = se.senior_id
WHERE se.subject_id = 1 
  AND (se.topic_id = 2 OR se.topic_id IS NULL)
  AND s.is_verified = 1
ORDER BY calculated_match_score DESC, s.avg_rating DESC;`,

    window_rank: `SELECT 
    s.student_id,
    u.name AS senior_name,
    s.branch,
    s.cgpa,
    s.avg_rating,
    s.total_reviews,
    RANK() OVER (PARTITION BY s.branch ORDER BY s.avg_rating DESC, s.cgpa DESC) AS branch_rank,
    DENSE_RANK() OVER (ORDER BY s.avg_rating DESC) AS overall_institute_rank
FROM students s
INNER JOIN users u ON s.user_id = u.user_id
WHERE u.role = 'senior' AND s.is_verified = 1;`,

    having_demand: `SELECT 
    sub.subject_code,
    sub.name AS subject_name,
    sub.branch,
    COUNT(r.request_id) AS total_junior_requests,
    COUNT(DISTINCT r.junior_id) AS distinct_juniors_asking
FROM subjects sub
INNER JOIN requests r ON sub.subject_id = r.subject_id
GROUP BY sub.subject_id, sub.subject_code, sub.name, sub.branch
HAVING COUNT(r.request_id) >= 1
ORDER BY total_junior_requests DESC;`,

    correlated: `SELECT 
    s_outer.student_id,
    u.name AS senior_name,
    s_outer.branch,
    s_outer.avg_rating,
    (
        SELECT ROUND(AVG(s_inner.avg_rating), 2)
        FROM students s_inner
        WHERE s_inner.branch = s_outer.branch
    ) AS branch_average_rating
FROM students s_outer
INNER JOIN users u ON s_outer.user_id = u.user_id
WHERE u.role = 'senior'
  AND s_outer.avg_rating > (
      SELECT AVG(s_inner.avg_rating)
      FROM students s_inner
      WHERE s_inner.branch = s_outer.branch
  );`,

    left_join_null: `SELECT 
    r.request_id,
    r.title,
    r.category,
    sub.name AS subject_name,
    u.name AS junior_name,
    r.created_at
FROM requests r
INNER JOIN subjects sub ON r.subject_id = sub.subject_id
INNER JOIN students s ON r.junior_id = s.student_id
INNER JOIN users u ON s.user_id = u.user_id
LEFT JOIN connections c ON r.request_id = c.request_id
WHERE c.connection_id IS NULL;`,

    exists_query: `SELECT 
    f.faculty_id,
    f.name AS faculty_name,
    f.department,
    f.designation
FROM faculty f
WHERE EXISTS (
    SELECT 1 
    FROM faculty_reviews fr
    INNER JOIN students s ON fr.student_id = s.student_id
    WHERE fr.faculty_id = f.faculty_id 
      AND s.cgpa >= 9.0
);`,

    case_pivot: `SELECT 
    branch,
    COUNT(student_id) AS total_seniors,
    SUM(CASE WHEN is_available = 1 THEN 1 ELSE 0 END) AS available_seniors,
    SUM(CASE WHEN is_available = 0 THEN 1 ELSE 0 END) AS busy_seniors,
    ROUND(
        (SUM(CASE WHEN is_available = 1 THEN 1.0 ELSE 0.0 END) / COUNT(student_id)) * 100, 
        1
    ) AS availability_pct
FROM students s
INNER JOIN users u ON s.user_id = u.user_id
WHERE u.role = 'senior'
GROUP BY branch;`
  },

  init() {
    this.bindEvents();
  },

  bindEvents() {
    // Run Query button
    const btnRun = document.getElementById('btn-run-query');
    if (btnRun) {
      btnRun.addEventListener('click', () => this.runCustomQuery());
    }

    // Explain Plan button
    const btnExplain = document.getElementById('btn-explain-plan');
    if (btnExplain) {
      btnExplain.addEventListener('click', () => this.explainPlan());
    }

    // Quick query pills
    document.querySelectorAll('.sql-pill').forEach(pill => {
      pill.addEventListener('click', () => {
        const key = pill.getAttribute('data-query');
        if (this.sampleQueries[key]) {
          document.getElementById('sql-editor').value = this.sampleQueries[key];
          this.runCustomQuery();
        }
      });
    });

    // Live Trigger Test button
    const btnTrigger = document.getElementById('btn-test-trigger');
    if (btnTrigger) {
      btnTrigger.addEventListener('click', () => this.testLiveTrigger());
    }

    // Live ACID Transaction tests
    const btnAcidSuccess = document.getElementById('btn-test-acid-commit');
    if (btnAcidSuccess) {
      btnAcidSuccess.addEventListener('click', () => this.testAcidTransaction(false));
    }

    const btnAcidRollback = document.getElementById('btn-test-acid-rollback');
    if (btnAcidRollback) {
      btnAcidRollback.addEventListener('click', () => this.testAcidTransaction(true));
    }
  },

  async loadTables() {
    const container = document.getElementById('dbms-tables-accordion');
    if (!container) return;

    try {
      const res = await fetch('/api/dbms/tables');
      const tables = await res.json();

      container.innerHTML = '';
      tables.forEach(t => {
        const item = document.createElement('div');
        item.style.marginBottom = '0.5rem';
        item.style.border = '1px solid var(--border-color)';
        item.style.borderRadius = 'var(--radius-sm)';
        item.style.overflow = 'hidden';

        const colsSummary = t.columns.map(c => `${c.name} (${c.type}${c.pk ? ' [PK]' : ''})`).join(', ');

        item.innerHTML = `
          <div style="background: #f8fafc; padding: 8px 12px; display: flex; justify-content: space-between; align-items: center; cursor: pointer; font-size: 0.85rem;" onclick="DBMSExplorerController.toggleTableDetail('tbl-${t.table_name}')">
            <div>
              <strong style="color: var(--primary);">📋 ${t.table_name}</strong>
              <span style="color: var(--text-muted); font-size: 0.78rem; margin-left: 8px;">(${t.columns.length} columns)</span>
            </div>
            <span class="pill-tag" style="background: #e2e8f0;">${t.row_count} rows</span>
          </div>
          <div id="tbl-${t.table_name}" style="display: none; padding: 10px 12px; background: white; font-size: 0.8rem; border-top: 1px solid var(--border-color);">
            <div style="color: var(--text-muted); margin-bottom: 6px;">Schema: <code>${colsSummary}</code></div>
            <button class="btn btn-secondary btn-sm" onclick="DBMSExplorerController.inspectTableRows('${t.table_name}')">
              View Data (SELECT * FROM ${t.table_name})
            </button>
          </div>
        `;
        container.appendChild(item);
      });
    } catch (err) {
      container.innerHTML = `<div style="color: var(--danger);">Failed to load tables: ${err.message}</div>`;
    }
  },

  toggleTableDetail(elementId) {
    const el = document.getElementById(elementId);
    if (el) {
      el.style.display = el.style.display === 'none' ? 'block' : 'none';
    }
  },

  inspectTableRows(tableName) {
    const query = `SELECT * FROM ${tableName} LIMIT 20;`;
    document.getElementById('sql-editor').value = query;
    this.runCustomQuery();
  },

  async runCustomQuery() {
    const sql = document.getElementById('sql-editor').value.trim();
    const resultHeader = document.getElementById('query-result-header');
    const resultBody = document.getElementById('query-result-body');
    const timingEl = document.getElementById('query-execution-timing');

    if (!sql) {
      App.showToast('Please enter an SQL query', 'info');
      return;
    }

    resultBody.innerHTML = '<tr><td colspan="10" style="text-align: center; padding: 1.5rem;">Executing query on database engine...</td></tr>';

    try {
      const res = await fetch('/api/dbms/run_query', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ query: sql })
      });
      const data = await res.json();

      if (!data.success) {
        resultHeader.innerHTML = '<th>Error</th>';
        resultBody.innerHTML = `<tr><td style="color: var(--danger); font-family: monospace;">${data.error}</td></tr>`;
        if (timingEl) timingEl.textContent = 'Execution failed';
        return;
      }

      if (timingEl) {
        timingEl.innerHTML = `⚡ Execution time: <strong>${data.execution_time_ms} ms</strong> | Rows: <strong>${data.row_count || 0}</strong>`;
      }

      if (data.columns && data.columns.length > 0) {
        resultHeader.innerHTML = data.columns.map(c => `<th>${c}</th>`).join('');
        resultBody.innerHTML = '';

        if (!data.rows || data.rows.length === 0) {
          resultBody.innerHTML = `<tr><td colspan="${data.columns.length}" style="text-align: center; color: var(--text-muted);">Query returned 0 rows.</td></tr>`;
          return;
        }

        data.rows.forEach(row => {
          const tr = document.createElement('tr');
          tr.innerHTML = data.columns.map(col => `<td>${row[col] !== null ? row[col] : '<em style="color: #94a3b8;">NULL</em>'}</td>`).join('');
          resultBody.appendChild(tr);
        });
      } else {
        resultHeader.innerHTML = '<th>Status</th>';
        resultBody.innerHTML = `<tr><td style="color: var(--success); font-weight: 600;">${data.message}</td></tr>`;
      }
    } catch (err) {
      resultHeader.innerHTML = '<th>Network Error</th>';
      resultBody.innerHTML = `<tr><td style="color: var(--danger);">${err.message}</td></tr>`;
    }
  },

  async explainPlan() {
    const sql = document.getElementById('sql-editor').value.trim();
    const resultHeader = document.getElementById('query-result-header');
    const resultBody = document.getElementById('query-result-body');
    const timingEl = document.getElementById('query-execution-timing');

    resultBody.innerHTML = '<tr><td colspan="5" style="text-align: center; padding: 1.5rem;">Generating EXPLAIN QUERY PLAN...</td></tr>';

    try {
      const res = await fetch('/api/dbms/explain_plan', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ query: sql })
      });
      const resData = await res.json();

      if (!resData.success) {
        resultHeader.innerHTML = '<th>EXPLAIN Error</th>';
        resultBody.innerHTML = `<tr><td style="color: var(--danger);">${resData.error}</td></tr>`;
        return;
      }

      const plan = resData.data;
      if (timingEl) {
        timingEl.innerHTML = `🔍 Optimizer Plan | Execution time: <strong>${plan.execution_time_ms} ms</strong>`;
      }

      resultHeader.innerHTML = '<th>Select ID</th><th>Order</th><th>From</th><th>Query Optimization Plan Detail</th>';
      resultBody.innerHTML = '';

      plan.query_plan.forEach(step => {
        const isIndex = step.detail.includes('USING INDEX') || step.detail.includes('COVERING INDEX');
        const tr = document.createElement('tr');
        tr.innerHTML = `
          <td>${step.selectid}</td>
          <td>${step.order}</td>
          <td>${step.from}</td>
          <td>
            <span style="font-family: monospace; ${isIndex ? 'color: #059669; font-weight: 700;' : 'color: #d97706;'}">
              ${isIndex ? '⚡ [B-TREE INDEX USED] ' : '⚠️ [SCAN] '} ${step.detail}
            </span>
          </td>
        `;
        resultBody.appendChild(tr);
      });
    } catch (err) {
      resultHeader.innerHTML = '<th>Error</th>';
      resultBody.innerHTML = `<tr><td style="color: var(--danger);">${err.message}</td></tr>`;
    }
  },

  async testLiveTrigger() {
    const container = document.getElementById('trigger-demo-result');
    if (!container) return;

    container.innerHTML = '<div style="color: var(--text-muted);">Firing database trigger...</div>';

    try {
      const res = await fetch('/api/dbms/test_trigger', { method: 'POST' });
      const data = await res.json();

      if (data.success) {
        container.innerHTML = `
          <div style="background: #f0fdf4; border: 1px solid #bbf7d0; border-radius: var(--radius-md); padding: 1rem; margin-top: 0.75rem;">
            <div style="font-weight: 700; color: #166534; margin-bottom: 0.5rem;">
              ✓ Trigger Executed: <code>${data.trigger_name}</code>
            </div>
            <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 1rem; font-size: 0.85rem; margin-bottom: 0.5rem;">
              <div style="background: white; padding: 8px 12px; border-radius: 6px; border: 1px solid #e2e8f0;">
                <strong>Before Trigger:</strong><br>
                Average Rating: <strong>${data.before_state.avg_rating}</strong><br>
                Total Reviews: <strong>${data.before_state.total_reviews}</strong>
              </div>
              <div style="background: white; padding: 8px 12px; border-radius: 6px; border: 1px solid #e2e8f0;">
                <strong>After Trigger:</strong><br>
                Average Rating: <strong style="color: #059669;">${data.after_state.avg_rating}</strong><br>
                Total Reviews: <strong style="color: #059669;">${data.after_state.total_reviews}</strong>
              </div>
            </div>
            <p style="font-size: 0.8rem; color: #15803d;">${data.explanation}</p>
          </div>
        `;
        App.showToast('Trigger verified: Senior rating auto-updated!', 'success');
      }
    } catch (err) {
      container.innerHTML = `<div style="color: var(--danger);">Trigger demo failed: ${err.message}</div>`;
    }
  },

  async testAcidTransaction(simulateFailure) {
    const container = document.getElementById('acid-demo-result');
    if (!container) return;

    container.innerHTML = '<div style="color: var(--text-muted);">Executing ACID transaction block...</div>';

    try {
      const res = await fetch('/api/dbms/test_acid', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ simulate_failure: simulateFailure })
      });
      const data = await res.json();

      const isPass = data.passed;
      const bg = isPass ? '#f0fdf4' : '#fef2f2';
      const border = isPass ? '#bbf7d0' : '#fecaca';
      const textColor = isPass ? '#166534' : '#991b1b';

      container.innerHTML = `
        <div style="background: ${bg}; border: 1px solid ${border}; border-radius: var(--radius-md); padding: 1rem; margin-top: 0.75rem;">
          <div style="font-weight: 700; color: ${textColor}; margin-bottom: 0.35rem;">
            ${isPass ? '✓' : '⚠️'} ${data.simulation}
          </div>
          <p style="font-size: 0.85rem; color: ${textColor}; margin-bottom: 0.5rem;">
            <strong>Result:</strong> ${data.details.message || data.details.error}
          </p>
          <div style="font-size: 0.8rem; color: #334155; background: white; padding: 8px 12px; border-radius: 6px; border: 1px solid #e2e8f0;">
            <strong>DBMS Property Verified:</strong> ${data.explanation}
          </div>
        </div>
      `;
      App.showToast(data.simulation + ' concluded.', isPass ? 'success' : 'info');
    } catch (err) {
      container.innerHTML = `<div style="color: var(--danger);">ACID demo failed: ${err.message}</div>`;
    }
  }
};

window.DBMSExplorerController = DBMSExplorerController;

