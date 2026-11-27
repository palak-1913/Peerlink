// =============================================================================
// CampusMentor - Core Application Framework
// State Management, Navigation, Persona Switching, and Toast Alerts
// =============================================================================

const App = {
  currentUser: null,
  activeTab: 'junior-tab',

  async init() {
    console.log('[CampusMentor] Initializing application...');
    this.bindEvents();
    await this.fetchCurrentUser();
    this.switchTab('junior-tab');
    
    // Initialize child controllers
    if (window.JuniorController) window.JuniorController.init();
    if (window.SeniorController) window.SeniorController.init();
    if (window.RoadmapsResourcesController) window.RoadmapsResourcesController.init();
    if (window.AdminController) window.AdminController.init();
    if (window.DBMSExplorerController) window.DBMSExplorerController.init();
  },

  bindEvents() {
    // Navigation Tabs
    document.querySelectorAll('.tab-link').forEach(link => {
      link.addEventListener('click', (e) => {
        e.preventDefault();
        const tabId = link.getAttribute('data-tab');
        this.switchTab(tabId);
      });
    });

    // Persona Switcher buttons
    document.querySelectorAll('.persona-btn').forEach(btn => {
      btn.addEventListener('click', async () => {
        const role = btn.getAttribute('data-persona');
        await this.switchPersona(role);
      });
    });
  },

  async fetchCurrentUser() {
    try {
      const res = await fetch('/api/auth/current_user');
      if (res.ok) {
        this.currentUser = await res.json();
        this.updateUserUI();
      }
    } catch (err) {
      console.error('Failed to load current user:', err);
    }
  },

  updateUserUI() {
    if (!this.currentUser) return;
    const nameEl = document.getElementById('current-user-name');
    const roleEl = document.getElementById('current-user-role');
    const avatarEl = document.getElementById('current-user-avatar');

    if (nameEl) nameEl.textContent = this.currentUser.name;
    if (roleEl) roleEl.textContent = `(${this.currentUser.role.toUpperCase()})`;
    if (avatarEl && this.currentUser.avatar_url) avatarEl.src = this.currentUser.avatar_url;

    // Highlight active persona button
    document.querySelectorAll('.persona-btn').forEach(btn => {
      const persona = btn.getAttribute('data-persona');
      const isMatch = (persona === this.currentUser.role) || 
                      (persona === 'senior_2' && this.currentUser.email === 'priya.patel@campus.edu');
      btn.classList.toggle('active', isMatch);
    });
  },

  async switchPersona(role) {
    try {
      const res = await fetch('/api/auth/switch_demo_user', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ role })
      });
      const data = await res.json();
      if (data.success) {
        this.showToast(`Switched persona to ${data.user.name} (${data.user.role.toUpperCase()})`, 'success');
        this.currentUser = data.user;
        this.updateUserUI();

        // Auto-switch to appropriate tab
        if (role === 'junior') this.switchTab('junior-tab');
        else if (role.startsWith('senior')) this.switchTab('senior-tab');
        else if (role === 'admin') this.switchTab('admin-tab');

        // Refresh active views
        if (window.JuniorController) window.JuniorController.loadRequests();
        if (window.SeniorController) window.SeniorController.loadDashboard();
        if (window.AdminController) window.AdminController.loadMetrics();
      }
    } catch (err) {
      this.showToast('Failed to switch persona: ' + err.message, 'error');
    }
  },

  switchTab(tabId) {
    this.activeTab = tabId;

    // Update tab header links
    document.querySelectorAll('.tab-link').forEach(link => {
      link.classList.toggle('active', link.getAttribute('data-tab') === tabId);
    });

    // Update tab contents
    document.querySelectorAll('.tab-content').forEach(content => {
      content.classList.toggle('active', content.id === tabId);
    });

    // Trigger tab-specific refresh
    if (tabId === 'junior-tab' && window.JuniorController) window.JuniorController.loadRequests();
    if (tabId === 'senior-tab' && window.SeniorController) window.SeniorController.loadDashboard();
    if (tabId === 'resources-tab' && window.RoadmapsResourcesController) window.RoadmapsResourcesController.loadResources();
    if (tabId === 'roadmaps-tab' && window.RoadmapsResourcesController) window.RoadmapsResourcesController.loadRoadmaps();
    if (tabId === 'faculty-tab' && window.RoadmapsResourcesController) window.RoadmapsResourcesController.loadFaculty();
    if (tabId === 'admin-tab' && window.AdminController) window.AdminController.loadMetrics();
    if (tabId === 'dbms-tab' && window.DBMSExplorerController) window.DBMSExplorerController.loadTables();
  },

  showToast(message, type = 'info') {
    let container = document.getElementById('toast-container');
    if (!container) {
      container = document.createElement('div');
      container.id = 'toast-container';
      container.className = 'toast-container';
      document.body.appendChild(container);
    }

    const toast = document.createElement('div');
    toast.className = `toast ${type}`;
    const icon = type === 'success' ? '✓' : type === 'error' ? '✕' : 'ℹ';
    toast.innerHTML = `<span><strong>${icon}</strong> ${message}</span>`;
    container.appendChild(toast);

    setTimeout(() => {
      toast.style.opacity = '0';
      toast.style.transform = 'translateY(20px)';
      setTimeout(() => toast.remove(), 300);
    }, 4000);
  }
};

document.addEventListener('DOMContentLoaded', () => App.init());

