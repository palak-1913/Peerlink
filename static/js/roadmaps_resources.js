// =============================================================================
// CampusMentor - Resources, Roadmaps, and Faculty Reviews Controller
// =============================================================================

const RoadmapsResourcesController = {
  currentSubjects: [],

  init() {
    this.bindEvents();
    this.loadSubjects();
  },

  bindEvents() {
    // Resource filter by subject
    const resSubjectFilter = document.getElementById('res-filter-subject');
    if (resSubjectFilter) {
      resSubjectFilter.addEventListener('change', (e) => this.loadResources(e.target.value));
    }

    // Upload resource form
    const formUpload = document.getElementById('form-upload-resource');
    if (formUpload) {
      formUpload.addEventListener('submit', (e) => this.submitResource(e));
    }

    // Submit faculty review form
    const formFacReview = document.getElementById('form-faculty-review');
    if (formFacReview) {
      formFacReview.addEventListener('submit', (e) => this.submitFacultyReview(e));
    }
  },

  async loadSubjects() {
    try {
      const res = await fetch('/api/catalog/subjects');
      this.currentSubjects = await res.json();
      
      const filterSelect = document.getElementById('res-filter-subject');
      const uploadSelect = document.getElementById('upload-res-subject');
      const facReviewSubSelect = document.getElementById('fac-review-subject');

      const optionsHtml = '<option value="">All Subjects</option>' + 
        this.currentSubjects.map(s => `<option value="${s.subject_id}">${s.subject_code} - ${s.name}</option>`).join('');

      if (filterSelect) filterSelect.innerHTML = optionsHtml;
      if (uploadSelect) uploadSelect.innerHTML = optionsHtml;
      if (facReviewSubSelect) facReviewSubSelect.innerHTML = optionsHtml;
    } catch (err) {
      console.error(err);
    }
  },

  // ---------------------------------------------------------------------------
  // RESOURCES
  // ---------------------------------------------------------------------------
  async loadResources(subjectId = '') {
    const container = document.getElementById('resources-list');
    if (!container) return;

    container.innerHTML = '<div style="text-align: center; padding: 2rem;">Loading academic resources...</div>';

    try {
      const url = subjectId ? `/api/catalog/resources?subject_id=${subjectId}` : '/api/catalog/resources';
      const res = await fetch(url);
      const resources = await res.json();

      if (resources.length === 0) {
        container.innerHTML = '<div class="card" style="text-align: center; color: var(--text-muted); padding: 2rem;">No study materials found for this subject.</div>';
        return;
      }

      container.innerHTML = '';
      resources.forEach(r => {
        const card = document.createElement('div');
        card.className = 'card';
        card.style.display = 'flex';
        card.style.flexDirection = 'column';
        card.style.justifyContent = 'space-between';

        card.innerHTML = `
          <div>
            <div style="display: flex; justify-content: space-between; align-items: flex-start; margin-bottom: 0.5rem;">
              <span class="pill-tag" style="background: #e0e7ff; color: #4338ca;">${r.type}</span>
              <span class="pill-tag" style="background: #f1f5f9;">${r.subject_code}</span>
            </div>
            <h4 style="font-size: 1.05rem; font-weight: 700; margin-bottom: 0.35rem;">${r.title}</h4>
            <div style="font-size: 0.8rem; color: var(--text-muted); margin-bottom: 0.75rem;">
              Topic: <strong>${r.topic_name}</strong> • Uploaded by: ${r.uploader_name}
            </div>
          </div>
          <div style="display: flex; justify-content: space-between; align-items: center; border-top: 1px solid var(--border-color); padding-top: 0.75rem;">
            <span style="font-size: 0.8rem; color: var(--text-muted);">📥 ${r.downloads_count} views</span>
            <a href="${r.link}" target="_blank" class="btn btn-secondary btn-sm" style="color: var(--primary);">
              🔗 Access Resource
            </a>
          </div>
        `;
        container.appendChild(card);
      });
    } catch (err) {
      container.innerHTML = `<div style="color: var(--danger);">Failed to load resources: ${err.message}</div>`;
    }
  },

  async submitResource(e) {
    e.preventDefault();
    const payload = {
      subject_id: document.getElementById('upload-res-subject').value,
      title: document.getElementById('upload-res-title').value,
      type: document.getElementById('upload-res-type').value,
      link: document.getElementById('upload-res-link').value
    };

    try {
      const res = await fetch('/api/catalog/resources', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(payload)
      });
      const data = await res.json();
      if (data.success) {
        App.showToast('Resource uploaded and tagged in database!', 'success');
        document.getElementById('modal-upload-resource').classList.remove('active');
        document.getElementById('form-upload-resource').reset();
        this.loadResources();
      } else {
        App.showToast(data.error || 'Failed to upload', 'error');
      }
    } catch (err) {
      App.showToast('Error: ' + err.message, 'error');
    }
  },

  // ---------------------------------------------------------------------------
  // ROADMAPS
  // ---------------------------------------------------------------------------
  async loadRoadmaps() {
    const container = document.getElementById('roadmaps-list');
    if (!container) return;

    container.innerHTML = '<div style="text-align: center; padding: 2rem;">Loading curated roadmaps...</div>';

    try {
      const res = await fetch('/api/catalog/roadmaps');
      const roadmaps = await res.json();

      container.innerHTML = '';
      roadmaps.forEach(rm => {
        const card = document.createElement('div');
        card.className = 'card';
        card.style.marginBottom = '1.5rem';

        const stepsHtml = (rm.steps || []).map(st => `
          <div style="display: flex; gap: 1rem; margin-bottom: 0.75rem; align-items: flex-start;">
            <div style="background: var(--primary); color: white; width: 26px; height: 26px; border-radius: 50%; display: flex; align-items: center; justify-content: center; font-size: 0.8rem; font-weight: 700; flex-shrink: 0;">
              ${st.step_order}
            </div>
            <div style="flex-grow: 1;">
              <div style="display: flex; justify-content: space-between; align-items: center;">
                <h5 style="font-weight: 700; font-size: 0.95rem;">${st.title}</h5>
                <span class="pill-tag" style="font-size: 0.7rem;">${st.recommended_duration || '2-3 Weeks'}</span>
              </div>
              <p style="font-size: 0.85rem; color: var(--text-main); margin-top: 2px;">${st.description}</p>
              ${st.resource_link ? `<a href="${st.resource_link}" target="_blank" style="font-size: 0.75rem; color: var(--primary); text-decoration: none;">Recommended Guide →</a>` : ''}
            </div>
          </div>
        `).join('');

        card.innerHTML = `
          <div style="display: flex; justify-content: space-between; align-items: flex-start; margin-bottom: 0.5rem;">
            <div>
              <span class="pill-tag" style="background: #fef3c7; color: #b45309;">${rm.category}</span>
              <h3 style="font-size: 1.25rem; font-weight: 700; margin-top: 4px;">${rm.title}</h3>
            </div>
            <span style="font-size: 0.8rem; color: var(--text-muted);">Curated by: ${rm.author_name}</span>
          </div>
          <p style="color: var(--text-muted); font-size: 0.9rem; margin-bottom: 1rem;">${rm.description}</p>
          <div style="border-top: 1px solid var(--border-color); padding-top: 1rem;">
            <h5 style="font-size: 0.85rem; text-transform: uppercase; color: var(--text-muted); letter-spacing: 0.05em; margin-bottom: 0.75rem;">Structured Pathway</h5>
            ${stepsHtml}
          </div>
        `;
        container.appendChild(card);
      });
    } catch (err) {
      container.innerHTML = `<div style="color: var(--danger);">Failed to load roadmaps: ${err.message}</div>`;
    }
  },

  // ---------------------------------------------------------------------------
  // FACULTY REVIEWS
  // ---------------------------------------------------------------------------
  async loadFaculty() {
    const container = document.getElementById('faculty-list');
    if (!container) return;

    container.innerHTML = '<div style="text-align: center; padding: 2rem;">Loading faculty directory and ratings...</div>';

    try {
      const res = await fetch('/api/catalog/faculty');
      const facultyList = await res.json();

      container.innerHTML = '';
      facultyList.forEach(fac => {
        const card = document.createElement('div');
        card.className = 'card';
        card.style.marginBottom = '1.25rem';

        const reviewsHtml = (fac.reviews || []).slice(0, 3).map(rv => `
          <div style="background: #f8fafc; padding: 8px 12px; border-radius: var(--radius-sm); margin-bottom: 6px;">
            <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 2px;">
              <span style="font-weight: 600; font-size: 0.8rem;">${rv.reviewer_name} (${rv.subject_name})</span>
              <span style="color: #f59e0b; font-weight: 700; font-size: 0.8rem;">★ ${rv.rating}/5</span>
            </div>
            <p style="font-size: 0.8rem; color: var(--text-main);">"${rv.comment}"</p>
            <div style="font-size: 0.72rem; color: var(--text-muted); margin-top: 2px;">
              Teaching: <em>${rv.teaching_style || 'Conceptual'}</em> | Exam Strictness: <em>${rv.exam_strictness || 'Moderate'}</em>
            </div>
          </div>
        `).join('');

        card.innerHTML = `
          <div style="display: flex; justify-content: space-between; align-items: flex-start; margin-bottom: 0.75rem; flex-wrap: wrap;">
            <div>
              <h3 style="font-size: 1.2rem; font-weight: 700;">${fac.name}</h3>
              <div style="font-size: 0.85rem; color: var(--text-muted);">
                ${fac.designation} • ${fac.department} • 📍 Cabin: ${fac.cabin_location || 'Faculty Block'}
              </div>
            </div>
            <div style="text-align: right;">
              <div style="font-size: 1.25rem; font-weight: 800; color: #f59e0b;">★ ${fac.average_rating} / 5.0</div>
              <small style="color: var(--text-muted);">${fac.total_reviews} student reviews</small>
            </div>
          </div>

          <div style="border-top: 1px solid var(--border-color); padding-top: 0.75rem;">
            <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 0.5rem;">
              <span style="font-size: 0.8rem; font-weight: 700; text-transform: uppercase; color: var(--text-muted);">Recent Senior Feedback</span>
              <button class="btn btn-secondary btn-sm" onclick="RoadmapsResourcesController.openFacultyReviewModal(${fac.faculty_id}, '${fac.name}')">
                + Add Review
              </button>
            </div>
            ${reviewsHtml || '<p style="color: var(--text-muted); font-size: 0.8rem;">No reviews yet. Be the first to advise juniors!</p>'}
          </div>
        `;
        container.appendChild(card);
      });
    } catch (err) {
      container.innerHTML = `<div style="color: var(--danger);">Failed to load faculty: ${err.message}</div>`;
    }
  },

  openFacultyReviewModal(facultyId, facultyName) {
    document.getElementById('fac-review-faculty-id').value = facultyId;
    document.getElementById('fac-review-modal-title').textContent = `Review: ${facultyName}`;
    document.getElementById('modal-faculty-review').classList.add('active');
  },

  async submitFacultyReview(e) {
    e.preventDefault();
    const payload = {
      faculty_id: document.getElementById('fac-review-faculty-id').value,
      subject_id: document.getElementById('fac-review-subject').value,
      rating: document.getElementById('fac-review-rating').value,
      teaching_style: document.getElementById('fac-review-style').value,
      exam_strictness: document.getElementById('fac-review-strictness').value,
      comment: document.getElementById('fac-review-comment').value,
      is_anonymous: document.getElementById('fac-review-anon').checked
    };

    try {
      const res = await fetch('/api/catalog/faculty', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(payload)
      });
      const data = await res.json();
      if (data.success) {
        App.showToast('Faculty review posted!', 'success');
        document.getElementById('modal-faculty-review').classList.remove('active');
        document.getElementById('form-faculty-review').reset();
        this.loadFaculty();
      } else {
        App.showToast(data.error || 'Failed to submit review', 'error');
      }
    } catch (err) {
      App.showToast('Error: ' + err.message, 'error');
    }
  }
};

window.RoadmapsResourcesController = RoadmapsResourcesController;

