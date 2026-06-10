// INITIAL MOCK DATA
const routesData = [
  { id: 'r1', code: '15-AC', title: 'Katraj - Shivajinagar', origin: 'Katraj Depot', destination: 'Shivajinagar Station', stops: 18, fare: 20.00, active: true },
  { id: 'r2', code: '104', title: 'Hadapsar - Kothrud', origin: 'Hadapsar Depot', destination: 'Kothrud Depot', stops: 22, fare: 25.00, active: true },
  { id: 'r3', code: '98-EXP', title: 'Hadapsar - Katraj', origin: 'Hadapsar Depot', destination: 'Katraj Depot', stops: 15, fare: 30.00, active: true },
];

const busesData = [
  { reg: 'MH-12-QE-4820', route: '15-AC', capacity: 60, driver: 'Ramesh Patil', type: 'AC', status: 'active' },
  { reg: 'MH-12-QE-3011', route: '104', capacity: 55, driver: 'Ganesh Shinde', type: 'Regular', status: 'active' },
  { reg: 'MH-12-TR-9901', route: '98-EXP', capacity: 60, driver: 'Sunil Jadhav', type: 'Express', status: 'active' },
];

const usersData = [
  { id: 'U-9901', name: 'Rohit Sharma', phone: '9876543210', role: 'passenger', balance: 450.00, status: 'active' },
  { id: 'U-9902', name: 'Priya Joshi', phone: '9012345678', role: 'passenger', balance: 120.00, status: 'active' },
  { id: 'U-8801', name: 'Conductor Ramesh', phone: '8877665544', role: 'conductor', balance: 0.00, status: 'active' },
];

const pendingPasses = [
  { id: 'PA-301', name: 'Amit Desai', phone: '9158309100', type: 'student', docName: 'Katraj College ID.pdf', date: '2026-06-10' },
  { id: 'PA-302', name: 'Vilas Kulkarni', phone: '7720938811', type: 'senior', docName: 'Aadhaar Card.pdf', date: '2026-06-10' },
  { id: 'PA-303', name: 'Sneha More', phone: '9822453880', type: 'student', docName: 'COEP College Fee Receipt.pdf', date: '2026-06-09' },
];

// STATE CONTROLLER
let currentTab = 'panel-home';
let loggedIn = false;
let selectedPassApp = null;

// CHARTS INSTANCES
let revenueChartInstance = null;
let modeChartInstance = null;
let passChartInstance = null;

// INITIALIZE APP
window.addEventListener('DOMContentLoaded', () => {
  initRouter();
  initLoginForm();
  initDashboard();
  initRouteManager();
  initBusManager();
  initPassQueue();
  initMapSimulation();
  initLiveFeed();
  
  // Re-draw icons
  lucide.createIcons();
});

// LOGIN LOGIC
function initLoginForm() {
  const form = document.getElementById('login-form');
  form.addEventListener('submit', (e) => {
    e.preventDefault();
    const user = document.getElementById('username').value;
    const pass = document.getElementById('password').value;

    if (user === 'admin' && pass === 'admin') {
      loggedIn = true;
      document.getElementById('login-container').classList.remove('active');
      document.getElementById('dashboard-shell').classList.add('active');
      initCharts(); // Init charts after panels are visible
      triggerPanelResize();
    } else {
      alert('Authentication failed. Check credentials.');
    }
  });

  document.getElementById('btn-logout').addEventListener('click', () => {
    loggedIn = false;
    document.getElementById('dashboard-shell').classList.remove('active');
    document.getElementById('login-container').classList.add('active');
  });
}

// NAVIGATION ROUTER
function initRouter() {
  const navItems = document.querySelectorAll('.nav-item');
  navItems.forEach(item => {
    item.addEventListener('click', (e) => {
      navItems.forEach(btn => btn.classList.remove('active'));
      const targetPanel = item.getAttribute('data-target');
      
      // Toggle panel visibility
      document.querySelectorAll('.tab-panel').forEach(panel => {
        panel.classList.remove('active');
      });
      document.getElementById(targetPanel).classList.add('active');
      item.classList.add('active');
      
      currentTab = targetPanel;
      triggerPanelResize();
    });
  });
}

function triggerPanelResize() {
  // Fix Chart.js responsiveness when parent displays flex/block
  if (revenueChartInstance) revenueChartInstance.resize();
  if (modeChartInstance) modeChartInstance.resize();
  if (passChartInstance) passChartInstance.resize();
}

// DASHBOARD HUD
function initDashboard() {
  // Populate users directory
  const tbody = document.getElementById('user-table-body');
  tbody.innerHTML = '';
  usersData.forEach(user => {
    const tr = document.createElement('tr');
    tr.innerHTML = `
      <td>${user.id}</td>
      <td><strong>${user.name}</strong></td>
      <td>+91 ${user.phone}</td>
      <td><span class="role-chip ${user.role}">${user.role}</span></td>
      <td>₹${user.balance.toFixed(2)}</td>
      <td><span class="status-chip ${user.status}">${user.status}</span></td>
    `;
    tbody.appendChild(tr);
  });
}

// ROUTE MANAGER CRUD
function initRouteManager() {
  const tbody = document.getElementById('route-table-body');
  const routeSelect = document.getElementById('bus-route-assign');

  function renderRoutes() {
    tbody.innerHTML = '';
    routeSelect.innerHTML = '';
    
    routesData.forEach(route => {
      // Table row
      const tr = document.createElement('tr');
      tr.innerHTML = `
        <td><strong>${route.code}</strong></td>
        <td>${route.title}</td>
        <td>${route.origin} → ${route.destination}</td>
        <td>${route.stops} Stops</td>
        <td>₹${route.fare.toFixed(2)}</td>
        <td><span class="status-chip ${route.active ? 'active' : 'inactive'}">${route.active ? 'Active' : 'Suspended'}</span></td>
      `;
      tbody.appendChild(tr);

      // Select option
      const opt = document.createElement('option');
      opt.value = route.code;
      opt.textContent = `${route.code} - ${route.title}`;
      routeSelect.appendChild(opt);
    });
  }

  renderRoutes();

  // Form handle
  const form = document.getElementById('route-form');
  form.addEventListener('submit', (e) => {
    e.preventDefault();
    const code = document.getElementById('route-code').value;
    const title = document.getElementById('route-title').value;
    const fare = parseFloat(document.getElementById('route-fare').value);
    
    const parts = title.split('-');
    const origin = parts[0]?.trim() || 'Origin Stop';
    const dest = parts[1]?.trim() || 'Destination Stop';

    const newRoute = {
      id: 'r' + (routesData.length + 1),
      code,
      title,
      origin,
      destination: dest,
      stops: 10 + Math.floor(Math.random() * 15),
      fare,
      active: true
    };

    routesData.push(newRoute);
    renderRoutes();
    form.reset();
    addTransactionActivity('Route Published', `Route ${code} has been added successfully.`);
  });
}

// BUS FLEET MANAGER
function initBusManager() {
  const tbody = document.getElementById('bus-table-body');

  function renderBuses() {
    tbody.innerHTML = '';
    busesData.forEach(bus => {
      const tr = document.createElement('tr');
      tr.innerHTML = `
        <td><strong>${bus.reg}</strong></td>
        <td><span class="route-num">${bus.route}</span></td>
        <td>${bus.capacity} seats</td>
        <td>${bus.driver}</td>
        <td>${bus.type}</td>
        <td><span class="status-chip ${bus.status}">${bus.status}</span></td>
      `;
      tbody.appendChild(tr);
    });
  }

  renderBuses();

  const form = document.getElementById('bus-form');
  form.addEventListener('submit', (e) => {
    e.preventDefault();
    const reg = document.getElementById('bus-reg').value;
    const route = document.getElementById('bus-route-assign').value;
    const driver = document.getElementById('bus-driver').value;

    const newBus = {
      reg,
      route,
      capacity: 60,
      driver,
      type: 'Regular',
      status: 'active'
    };

    busesData.push(newBus);
    renderBuses();
    form.reset();
    addTransactionActivity('Fleet Registered', `Bus ${reg} assigned to route ${route}.`);
  });
}

// CONCESSION PASS QUEUE
function initPassQueue() {
  const queueWrap = document.getElementById('pass-queue');
  const countBadge = document.getElementById('pending-count');

  function renderQueue() {
    queueWrap.innerHTML = '';
    countBadge.textContent = pendingPasses.length;

    if (pendingPasses.length === 0) {
      queueWrap.innerHTML = `<p class="empty-state-text">No pending approvals</p>`;
      resetViewerPanel();
      return;
    }

    pendingPasses.forEach(pass => {
      const div = document.createElement('div');
      div.className = `queue-item ${selectedPassApp?.id === pass.id ? 'active' : ''}`;
      div.innerHTML = `
        <div class="queue-item-info">
          <h4>${pass.name}</h4>
          <span>${pass.type.toUpperCase()} • ${pass.date}</span>
        </div>
        <i data-lucide="chevron-right"></i>
      `;
      div.addEventListener('click', () => {
        selectedPassApp = pass;
        renderQueue();
        renderDetailPanel(pass);
      });
      queueWrap.appendChild(div);
    });
    lucide.createIcons();
  }

  function resetViewerPanel() {
    const detailPanel = document.getElementById('approval-detail');
    detailPanel.innerHTML = `
      <div class="empty-detail-state">
        <i data-lucide="file-text" style="width:40px;height:40px;"></i>
        <p>Select a pending application from the queue to verify details.</p>
      </div>
    `;
    lucide.createIcons();
  }

  function renderDetailPanel(pass) {
    const detailPanel = document.getElementById('approval-detail');
    detailPanel.innerHTML = `
      <div class="pass-detail-header">
        <h2>${pass.name}</h2>
        <p>Concession Pass Application Request</p>
      </div>
      <div class="pass-detail-body">
        <div class="detail-row"><span>Pass Type</span><strong>${pass.type.toUpperCase()} CONCESSION</strong></div>
        <div class="detail-row"><span>Phone Number</span><strong>+91 ${pass.phone}</strong></div>
        <div class="detail-row"><span>Submitted Date</span><strong>${pass.date}</strong></div>
        <div class="detail-row"><span>Document Name</span><strong>${pass.docName}</strong></div>
        
        <div class="doc-preview">
          <i data-lucide="file-check" style="width:36px;height:36px;margin-bottom:10px;"></i>
          <span>Document Attached: ${pass.docName}</span>
        </div>
      </div>
      <div class="actions-row">
        <button class="btn btn-primary btn-approve">Approve Concession</button>
        <button class="btn btn-secondary btn-reject" style="background:#ef4444;color:#fff;">Reject</button>
      </div>
    `;
    lucide.createIcons();

    detailPanel.querySelector('.btn-approve').addEventListener('click', () => {
      // Remove from queue
      const idx = pendingPasses.indexOf(pass);
      if (idx > -1) pendingPasses.splice(idx, 1);
      selectedPassApp = null;
      renderQueue();
      addTransactionActivity('Pass Approved', `Verified & Approved ${pass.type} pass for ${pass.name}.`);
    });

    detailPanel.querySelector('.btn-reject').addEventListener('click', () => {
      const idx = pendingPasses.indexOf(pass);
      if (idx > -1) pendingPasses.splice(idx, 1);
      selectedPassApp = null;
      renderQueue();
      addTransactionActivity('Pass Rejected', `Rejected application for ${pass.name} (invalid documentation).`);
    });
  }

  renderQueue();
}

// MAP VEHICLE SIMULATION
function initMapSimulation() {
  const bus1 = document.querySelector('.bus-1');
  const bus2 = document.querySelector('.bus-2');

  if (!bus1 || !bus2) return;

  // Simple animation tick updating bus positions on grid
  let t1 = 0;
  let t2 = 0.5;

  setInterval(() => {
    t1 += 0.005;
    t2 += 0.004;

    // Bus 1 moves along horizontal road 1 (25% top) and vertical 3 (30% left)
    const b1x = 30 + Math.sin(t1) * 20;
    const b1y = 25;
    bus1.style.left = `${b1x}%`;
    bus1.style.top = `${b1y}%`;

    // Bus 2 moves along horizontal road 2 (60% top) and vertical 4 (70% left)
    const b2x = 70;
    const b2y = 60 + Math.cos(t2) * 20;
    bus2.style.left = `${b2x}%`;
    bus2.style.top = `${b2y}%`;
  }, 200);
}

// LIVE ACTIVITY STREAM
function initLiveFeed() {
  const feed = document.getElementById('transaction-feed');
  if (!feed) return;

  const initialActivities = [
    { type: 'debit', title: 'Ticket Issued', desc: '₹20.00 debited from Rohit S. for Katraj Route', time: '1m ago' },
    { type: 'credit', title: 'Wallet Topup', desc: '₹500.00 credited via UPI by Priya J.', time: '4m ago' },
    { type: 'debit', title: 'Weekly Pass Purchase', desc: '₹300.00 debited for Sneha M.', time: '12m ago' }
  ];

  function renderFeed() {
    feed.innerHTML = '';
    initialActivities.forEach(act => {
      const item = document.createElement('div');
      item.className = 'activity-item';
      item.innerHTML = `
        <div class="activity-dot" style="background:${act.type === 'credit' ? 'var(--color-success)' : 'var(--color-primary)'}"></div>
        <div class="activity-details">
          <strong>${act.title}</strong>
          <p>${act.desc}</p>
        </div>
        <div class="activity-time">${act.time}</div>
      `;
      feed.appendChild(item);
    });
  }

  renderFeed();

  // Periodically add simulated transactions
  const randomRoutes = ['15-AC', '104', '98-EXP'];
  const names = ['Aman P.', 'Rohit K.', 'Sneha S.', 'Vijay G.', 'Kiran B.'];
  
  setInterval(() => {
    if (!loggedIn) return;
    const name = names[Math.floor(Math.random() * names.length)];
    const route = randomRoutes[Math.floor(Math.random() * randomRoutes.length)];
    const amount = (10 + Math.floor(Math.random() * 4) * 5).toFixed(2);

    const newAct = {
      type: 'debit',
      title: 'Ticket Issued',
      desc: `₹${amount} debited from ${name} for Route ${route}`,
      time: 'Just now'
    };

    initialActivities.unshift(newAct);
    if (initialActivities.length > 5) initialActivities.pop();
    renderFeed();
  }, 9000);
}

function addTransactionActivity(title, desc) {
  const feed = document.getElementById('transaction-feed');
  if (!feed) return;

  const item = document.createElement('div');
  item.className = 'activity-item';
  item.innerHTML = `
    <div class="activity-dot" style="background:var(--color-info)"></div>
    <div class="activity-details">
      <strong>${title}</strong>
      <p>${desc}</p>
    </div>
    <div class="activity-time">Just now</div>
  `;
  
  feed.insertBefore(item, feed.firstChild);
}

// CHART.JS INITIALIZATIONS
function initCharts() {
  // Chart 1: Revenue trend
  const ctxHome = document.getElementById('homeRevenueChart');
  if (ctxHome) {
    revenueChartInstance = new Chart(ctxHome, {
      type: 'line',
      data: {
        labels: ['June 04', 'June 05', 'June 06', 'June 07', 'June 08', 'June 09', 'June 10'],
        datasets: [{
          label: 'Revenue (₹)',
          data: [14200, 16800, 15100, 12800, 18500, 17200, 18240],
          borderColor: '#e53935',
          backgroundColor: 'rgba(229, 57, 53, 0.1)',
          fill: true,
          tension: 0.4
        }]
      },
      options: {
        responsive: true,
        maintainAspectRatio: false,
        plugins: {
          legend: { display: false }
        },
        scales: {
          x: { grid: { color: 'rgba(255, 255, 255, 0.05)' }, ticks: { color: '#9ca3af' } },
          y: { grid: { color: 'rgba(255, 255, 255, 0.05)' }, ticks: { color: '#9ca3af' } }
        }
      }
    });
  }

  // Chart 2: Revenue Modes
  const ctxMode = document.getElementById('revenueModeChart');
  if (ctxMode) {
    modeChartInstance = new Chart(ctxMode, {
      type: 'doughnut',
      data: {
        labels: ['Wallet Auto-Debit', 'UPI Payments', 'Credit Card/Net Banking'],
        datasets: [{
          data: [65, 25, 10],
          backgroundColor: ['#e53935', '#10b981', '#3b82f6'],
          borderWidth: 0
        }]
      },
      options: {
        responsive: true,
        maintainAspectRatio: false,
        plugins: {
          legend: { position: 'bottom', labels: { color: '#9ca3af' } }
        }
      }
    });
  }

  // Chart 3: Pass Sales distribution
  const ctxPass = document.getElementById('passSalesChart');
  if (ctxPass) {
    passChartInstance = new Chart(ctxPass, {
      type: 'bar',
      data: {
        labels: ['Daily', 'Weekly', 'Monthly', 'Student', 'Senior'],
        datasets: [{
          label: 'Passes Issued',
          data: [180, 240, 120, 310, 80],
          backgroundColor: '#e53935'
        }]
      },
      options: {
        responsive: true,
        maintainAspectRatio: false,
        plugins: {
          legend: { display: false }
        },
        scales: {
          x: { grid: { color: 'rgba(255, 255, 255, 0.05)' }, ticks: { color: '#9ca3af' } },
          y: { grid: { color: 'rgba(255, 255, 255, 0.05)' }, ticks: { color: '#9ca3af' } }
        }
      }
    });
  }
}
