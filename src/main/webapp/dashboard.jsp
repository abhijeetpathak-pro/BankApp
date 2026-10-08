<%@ page contentType="text/html;charset=UTF-8" language="java" import="java.util.*,java.text.*,com.bank.model.User,com.bank.model.Transaction,com.bank.dao.TransactionDAO" %>

<%
  // 1. Session Validation
  User user = (User) session.getAttribute("currentUser");
  if (user == null) {
      response.sendRedirect("login.jsp");
      return;
  }

  // 2. Fetch Transaction History
  TransactionDAO tDao = new TransactionDAO();
  List<Transaction> history = tDao.getTransactionsByUserId(user.getId());
%>

<%!
  // ---- Helper Data Classes ----
  class NavItem { String label; boolean active; NavItem(String l, boolean a){label=l;active=a;} }
  class DayAmt { String day; double amt; DayAmt(String d,double a){day=d;amt=a;} }
  class CatSlice { String name; double value; String color; CatSlice(String n,double v,String c){name=n;value=v;color=c;} }
  class Goal { String name; double saved,target; String color; Goal(String n,double s,double t,String c){name=n;saved=s;target=t;color=c;} }

  String fmt(double n) {
    double abs = Math.abs(n);
    DecimalFormat df = new DecimalFormat("#,##0.00");
    return "₹" + df.format(abs);
  }
%>
<%
  // Navigation Items
  NavItem[] nav = {
    new NavItem("Dashboard", true),
    new NavItem("Transactions", false),
    new NavItem("Cards", false),
    new NavItem("Savings Goals", false),
    new NavItem("FD / RD", false),
    new NavItem("Settings", false)
  };

  // Chart Data
  DayAmt[] spendData = {
    new DayAmt("Mon", 1200), new DayAmt("Tue", 2600), new DayAmt("Wed", 900),
    new DayAmt("Thu", 4100), new DayAmt("Fri", 3200), new DayAmt("Sat", 5300),
    new DayAmt("Sun", 1800)
  };

  CatSlice[] catData = {
    new CatSlice("Groceries", 8200, "#C9A227"),
    new CatSlice("EMI", 18400, "#2F6690"),
    new CatSlice("Dining", 2100, "#1F7A54"),
    new CatSlice("Utilities", 5300, "#B23A48"),
    new CatSlice("Others", 3400, "#8A93A6")
  };

  Goal[] goals = {
    new Goal("Goa Trip", 42000, 60000, "#C9A227"),
    new Goal("Emergency Fund", 118000, 150000, "#2F6690")
  };

  double currentBalance = user.getBalance();
  double monthIncome = 68500, monthSpend = 25475.5;
%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>Setu Bank — Dashboard</title>
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Fraunces:wght@400;500;600&family=Inter:wght@400;500;600&family=IBM+Plex+Mono:wght@400;500&display=swap">
<style>
  /* ========== RESET & BASE ========== */
  * { box-sizing: border-box; margin: 0; }
  body { 
    font-family: 'Inter', sans-serif; 
    background: #F8F7F4; 
    color: #1A2639; 
    transition: background 0.3s ease;
  }
  .layout { display: flex; min-height: 100vh; }
  
  /* ========== SIDEBAR ========== */
  aside { 
    width: 232px; 
    background: #0B1A2E; 
    color: #E8EDF5; 
    display: flex; 
    flex-direction: column; 
    padding: 28px 18px; 
    flex-shrink: 0;
    box-shadow: 4px 0 20px rgba(0,0,0,0.05);
  }
  .brand { 
    display: flex; 
    align-items: center; 
    gap: 12px; 
    margin-bottom: 44px; 
    padding: 0 6px; 
  }
  .brand-badge { 
    width: 38px; 
    height: 38px; 
    border-radius: 10px; 
    background: #C9A227; 
    display: flex; 
    align-items: center; 
    justify-content: center; 
    box-shadow: 0 4px 12px rgba(201, 162, 39, 0.3);
  }
  .brand-name { 
    font-family: 'Fraunces', serif; 
    font-size: 22px; 
    font-weight: 600; 
    letter-spacing: 0.5px; 
    color: #FFFFFF;
  }
  nav.side-nav { display: flex; flex-direction: column; gap: 6px; }
  .nav-item { 
    display: flex; 
    align-items: center; 
    gap: 14px; 
    padding: 12px 14px; 
    border-radius: 10px; 
    cursor: pointer; 
    border-left: 3px solid transparent; 
    color: #A8B5CF; 
    text-decoration: none; 
    transition: all 0.2s ease;
    font-weight: 500;
  }
  .nav-item:hover { 
    background: rgba(255,255,255,0.06); 
    color: #FFFFFF; 
  }
  .nav-item.active { 
    background: rgba(201, 162, 39, 0.12); 
    border-left: 3px solid #C9A227; 
    color: #F4D97A; 
    font-weight: 600; 
  }
  .nav-item.logout { 
    color: #F87171; 
    margin-top: 24px; 
    border-top: 1px solid rgba(255,255,255,0.06);
    padding-top: 16px;
    border-left: 3px solid transparent;
  }
  .nav-item.logout:hover { 
    background: rgba(248, 113, 113, 0.08); 
    color: #FF8A8A;
  }
  .help-box { 
    margin-top: auto; 
    padding: 16px; 
    border-radius: 12px; 
    background: rgba(255,255,255,0.04); 
    border: 1px solid rgba(255,255,255,0.06);
  }
  .help-box p { margin: 0; font-size: 12px; color: #7A8AA8; }
  .help-box p.phone { margin-top: 6px; font-size: 14px; color: #E8EDF5; font-weight: 500; }
  
  /* ========== MAIN CONTENT ========== */
  main { flex: 1; padding: 32px 40px; max-width: 1200px; }
  .header-row { 
    display: flex; 
    justify-content: space-between; 
    align-items: center; 
    margin-bottom: 32px; 
  }
  h1 { 
    font-family: 'Fraunces', serif; 
    font-size: 28px; 
    font-weight: 500; 
    margin: 0; 
    letter-spacing: -0.3px;
    color: #0B1A2E;
  }
  .subdate { 
    color: #6B7A99; 
    font-size: 13px; 
    margin: 4px 0 0; 
    font-weight: 400;
  }
  .header-actions { display: flex; align-items: center; gap: 16px; }
  .search-box { 
    display: flex; 
    align-items: center; 
    gap: 8px; 
    background: #FFFFFF; 
    border: 1px solid #E8E5DE; 
    border-radius: 12px; 
    padding: 8px 16px; 
    width: 220px; 
    color: #8A93A6; 
    font-size: 13px; 
    transition: all 0.2s ease;
  }
  .search-box:focus-within { 
    border-color: #C9A227; 
    box-shadow: 0 0 0 3px rgba(201, 162, 39, 0.1);
  }
  .icon-btn { 
    position: relative; 
    width: 40px; 
    height: 40px; 
    border-radius: 12px; 
    background: #FFFFFF; 
    border: 1px solid #E8E5DE; 
    display: flex; 
    align-items: center; 
    justify-content: center; 
    cursor: pointer;
    transition: all 0.2s ease;
  }
  .icon-btn:hover { 
    box-shadow: 0 4px 12px rgba(0,0,0,0.05); 
    transform: translateY(-1px);
  }
  .icon-btn .dot { 
    position: absolute; 
    top: 8px; 
    right: 8px; 
    width: 8px; 
    height: 8px; 
    border-radius: 50%; 
    background: #B23A48; 
    border: 2px solid #FFFFFF;
  }
  .avatar { 
    width: 40px; 
    height: 40px; 
    border-radius: 50%; 
    background: #2F6690; 
    color: #FFFFFF; 
    display: flex; 
    align-items: center; 
    justify-content: center; 
    font-size: 14px; 
    font-weight: 600; 
    box-shadow: 0 4px 12px rgba(47, 102, 144, 0.2);
  }
  
  /* ========== ALERT BANNER ========== */
  .alert-banner { 
    padding: 14px 20px; 
    border-radius: 12px; 
    margin-bottom: 24px; 
    font-size: 14px; 
    font-weight: 500; 
    animation: slideDown 0.4s ease-out;
  }
  .alert-success { background: #E8F5EE; color: #1A7A4F; border: 1px solid #C4E0D2; }
  .alert-danger { background: #F4ECEC; color: #B23A48; border: 1px solid #E8C8CC; }
  @keyframes slideDown {
    from { opacity: 0; transform: translateY(-10px); }
    to { opacity: 1; transform: translateY(0); }
  }

  /* ========== GRID LAYOUTS ========== */
  .row-2col { 
    display: grid; 
    grid-template-columns: 1.4fr 1fr; 
    gap: 20px; 
    margin-bottom: 24px; 
  }
  
  /* ========== BALANCE CARD ========== */
  .balance-card { 
    background: linear-gradient(145deg, #0B1A2E, #13273F); 
    border-radius: 20px; 
    padding: 28px 30px; 
    color: #FFFFFF; 
    position: relative; 
    overflow: hidden; 
    box-shadow: 0 8px 30px rgba(11, 26, 46, 0.15);
  }
  .balance-card::after { 
    content: ""; 
    position: absolute; 
    top: -40px; 
    right: -40px; 
    width: 180px; 
    height: 180px; 
    border-radius: 50%; 
    background: rgba(201, 162, 39, 0.08); 
  }
  .balance-top { display: flex; justify-content: space-between; align-items: flex-start; position: relative; }
  .balance-label { font-size: 13px; color: #93A2C0; margin: 0; letter-spacing: 0.4px; font-weight: 400; }
  .balance-value-row { display: flex; align-items: baseline; gap: 12px; margin-top: 8px; }
  .balance-value { 
    font-family: 'IBM Plex Mono', monospace; 
    font-size: 38px; 
    font-weight: 500; 
    letter-spacing: -0.5px;
  }
  .eye-btn { 
    background: none; 
    border: none; 
    cursor: pointer; 
    color: #93A2C0; 
    padding: 4px; 
    border-radius: 6px;
    transition: all 0.2s ease;
  }
  .eye-btn:hover { 
    background: rgba(255,255,255,0.08); 
    color: #FFFFFF;
  }
  .status-pill { 
    font-size: 11px; 
    background: rgba(201, 162, 39, 0.18); 
    color: #F4D97A; 
    padding: 5px 14px; 
    border-radius: 30px; 
    font-weight: 500;
    border: 1px solid rgba(201, 162, 39, 0.15);
  }
  .balance-actions { 
    position: relative; 
    display: flex; 
    gap: 12px; 
    margin-top: 28px; 
  }
  .balance-actions button { 
    flex: 1; 
    background: rgba(255,255,255,0.06); 
    border: 1px solid rgba(255,255,255,0.1); 
    color: #EDEFF3; 
    border-radius: 12px; 
    padding: 11px 0; 
    font-size: 13px; 
    font-weight: 500;
    display: flex; 
    align-items: center; 
    justify-content: center; 
    gap: 8px; 
    cursor: pointer; 
    transition: all 0.2s ease;
  }
  .balance-actions button:hover { 
    background: rgba(201, 162, 39, 0.15); 
    border-color: rgba(201, 162, 39, 0.3);
    transform: translateY(-1px);
  }
  
  /* ========== ACCOUNT LIST ========== */
  .acc-list { display: flex; flex-direction: column; gap: 12px; }
  .acc-item { 
    background: #FFFFFF; 
    border: 1px solid #E8E5DE; 
    border-radius: 16px; 
    padding: 16px 20px; 
    cursor: pointer; 
    display: flex; 
    justify-content: space-between; 
    align-items: center; 
    transition: all 0.2s ease;
  }
  .acc-item:hover { 
    box-shadow: 0 4px 16px rgba(0,0,0,0.04); 
    transform: translateY(-2px);
  }
  .acc-item.active { 
    border: 1.5px solid #C9A227; 
    box-shadow: 0 4px 16px rgba(201, 162, 39, 0.08);
  }
  .acc-item p { margin: 0; }
  .acc-name { font-size: 14px; font-weight: 600; color: #1A2639; }
  .acc-number { font-size: 12px; color: #8A93A6; margin-top: 4px !important; font-family: 'IBM Plex Mono', monospace; }
  .acc-balance { font-family: 'IBM Plex Mono', monospace; font-size: 16px; font-weight: 600; color: #0B1A2E; }
  
  /* ========== KPI ROW ========== */
  .kpi-row { 
    display: grid; 
    grid-template-columns: repeat(3, 1fr); 
    gap: 18px; 
    margin-bottom: 28px; 
  }
  .kpi-card { 
    background: #FFFFFF; 
    border: 1px solid #E8E5DE; 
    border-radius: 16px; 
    padding: 18px 22px; 
    transition: all 0.2s ease;
  }
  .kpi-card:hover { 
    box-shadow: 0 4px 16px rgba(0,0,0,0.04); 
    transform: translateY(-2px);
  }
  .kpi-top { display: flex; justify-content: space-between; align-items: center; }
  .kpi-top p { font-size: 12px; color: #8A93A6; margin: 0; font-weight: 500; }
  .kpi-val { 
    font-family: 'IBM Plex Mono', monospace; 
    font-size: 24px; 
    font-weight: 600; 
    margin: 8px 0 0; 
  }
  
  /* ========== CHART ROW ========== */
  .chart-row { 
    display: grid; 
    grid-template-columns: 1.4fr 1fr; 
    gap: 20px; 
    margin-bottom: 28px; 
  }
  .panel { 
    background: #FFFFFF; 
    border: 1px solid #E8E5DE; 
    border-radius: 16px; 
    padding: 20px 24px; 
    transition: all 0.2s ease;
  }
  .panel:hover { 
    box-shadow: 0 4px 16px rgba(0,0,0,0.04); 
  }
  .panel-title { 
    font-size: 15px; 
    font-weight: 600; 
    margin: 0 0 16px; 
    color: #1A2639;
  }
  .legend-row { display: flex; flex-wrap: wrap; gap: 12px; margin-top: 16px; justify-content: center; }
  .legend-item { display: flex; align-items: center; gap: 6px; font-size: 12px; color: #6B7A99; font-weight: 500; }
  .legend-swatch { width: 10px; height: 10px; border-radius: 4px; }
  
  /* ========== LEDGER & GOALS ========== */
  .ledger-goals-row { 
    display: grid; 
    grid-template-columns: 1.4fr 1fr; 
    gap: 20px; 
  }
  .ledger-header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 16px; }
  .ledger-header p { font-size: 15px; font-weight: 600; margin: 0; color: #1A2639; }
  .ledger-header span { font-size: 12px; color: #C9A227; cursor: pointer; font-weight: 500; transition: color 0.2s; }
  .ledger-header span:hover { color: #A8871F; }
  .txn-row { 
    display: flex; 
    align-items: center; 
    justify-content: space-between; 
    padding: 12px 0; 
    border-bottom: 1px solid #F0EDE7; 
    transition: background 0.2s;
  }
  .txn-row:hover { background: #F8F7F4; margin: 0 -12px; padding: 12px 12px; border-radius: 8px; }
  .txn-row:last-child { border-bottom: none; }
  .txn-left { display: flex; align-items: center; gap: 14px; }
  .txn-icon { 
    width: 38px; 
    height: 38px; 
    border-radius: 12px; 
    display: flex; 
    align-items: center; 
    justify-content: center; 
    font-size: 16px; 
    font-weight: 600;
    flex-shrink: 0;
  }
  .txn-name { font-size: 14px; font-weight: 600; margin: 0; color: #1A2639; }
  .txn-meta { font-size: 12px; color: #8A93A6; margin: 2px 0 0; }
  .txn-amt { font-family: 'IBM Plex Mono', monospace; font-size: 14px; font-weight: 600; }
  
  .goals-panel { 
    background: #FFFFFF; 
    border: 1px solid #E8E5DE; 
    border-radius: 16px; 
    padding: 20px 24px; 
    margin-bottom: 16px; 
    transition: all 0.2s ease;
  }
  .goals-panel:hover { box-shadow: 0 4px 16px rgba(0,0,0,0.04); }
  .goal-block { margin-bottom: 18px; }
  .goal-block:last-child { margin-bottom: 0; }
  .goal-top { display: flex; justify-content: space-between; margin-bottom: 8px; }
  .goal-name { font-size: 13px; font-weight: 600; color: #1A2639; }
  .goal-nums { font-size: 12px; color: #8A93A6; font-family: 'IBM Plex Mono', monospace; }
  .goal-track { 
    height: 8px; 
    border-radius: 20px; 
    background: #F0EDE7; 
    overflow: hidden;
  }
  .goal-fill { height: 8px; border-radius: 20px; transition: width 0.6s ease; }
  
  .fd-card { 
    background: linear-gradient(145deg, #0B1A2E, #13273F); 
    border-radius: 16px; 
    padding: 20px 24px; 
    color: #FFFFFF; 
    box-shadow: 0 8px 30px rgba(11, 26, 46, 0.1);
  }
  .fd-card p { margin: 0; }
  .fd-label { font-size: 13px; color: #93A2C0; font-weight: 400; }
  .fd-val { font-family: 'IBM Plex Mono', monospace; font-size: 24px; font-weight: 600; margin: 6px 0 4px !important; }
  .fd-meta { font-size: 12px; color: #8FA0BE; }
  
  /* ========== ICON STYLES ========== */
  svg.icon { width: 18px; height: 18px; stroke: currentColor; fill: none; stroke-width: 1.8; stroke-linecap: round; stroke-linejoin: round; vertical-align: middle; }
  
  /* ========== MODAL ========== */
  .modal-overlay { 
    position: fixed; 
    inset: 0; 
    background: rgba(11, 26, 46, 0.7); 
    backdrop-filter: blur(6px);
    display: none; 
    place-items: center; 
    z-index: 100; 
    animation: fadeIn 0.3s ease;
  }
  .modal-box { 
    background: #FFFFFF; 
    border-radius: 20px; 
    padding: 32px; 
    width: 360px; 
    box-shadow: 0 24px 60px rgba(0,0,0,0.25);
    animation: slideUp 0.4s ease;
  }
  @keyframes fadeIn { from { opacity: 0; } to { opacity: 1; } }
  @keyframes slideUp { from { opacity: 0; transform: translateY(20px); } to { opacity: 1; transform: translateY(0); } }
  .modal-box input { 
    width: 100%; 
    padding: 14px 16px; 
    border: 1px solid #E8E5DE; 
    border-radius: 12px; 
    margin: 16px 0; 
    font-size: 16px; 
    font-family: 'IBM Plex Mono', monospace; 
    outline: none; 
    transition: all 0.2s ease;
    background: #F8F7F4;
  }
  .modal-box input:focus { 
    border-color: #C9A227; 
    box-shadow: 0 0 0 3px rgba(201, 162, 39, 0.1);
    background: #FFFFFF;
  }
  .btn-submit { 
    width: 100%; 
    padding: 14px; 
    background: #0B1A2E; 
    color: #FFFFFF; 
    border: none; 
    border-radius: 12px; 
    font-weight: 600; 
    cursor: pointer; 
    font-size: 15px;
    transition: all 0.2s ease;
  }
  .btn-submit:hover { 
    background: #13273F; 
    transform: translateY(-2px);
    box-shadow: 0 8px 20px rgba(11, 26, 46, 0.2);
  }
</style>
</head>
<body>
<div class="layout">

  <!-- Sidebar -->
  <aside>
    <div class="brand">
      <div class="brand-badge">
        <svg class="icon" style="color:#0B1A2E; stroke-width:2.2;" viewBox="0 0 24 24">
          <path d="M3 21h18M4 10h16M6 10V6l6-3 6 3v4M9 14v4M15 14v4"/>
        </svg>
      </div>
      <span class="brand-name">Setu Bank</span>
    </div>
    <nav class="side-nav">
      <% for (NavItem item : nav) { %>
        <div class="nav-item<%= item.active ? " active" : "" %>"><span><%= item.label %></span></div>
      <% } %>
      
      <a href="${pageContext.request.contextPath}/logoutServlet" class="nav-item logout">
        <svg class="icon" viewBox="0 0 24 24"><path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4"/><polyline points="16 17 21 12 16 7"/><line x1="21" y1="12" x2="9" y2="12"/></svg>
        <span>Logout</span>
      </a>
    </nav>
    <div class="help-box">
      <p>Need assistance?</p>
      <p class="phone">1800-123-4567</p>
    </div>
  </aside>

  <!-- Main Content -->
  <main>
    <!-- Header -->
    <div class="header-row">
      <div>
        <h1>Hello, <%= user.getFullName() %> 👋</h1>
        <p class="subdate">Account #ACC-00<%= user.getId() %> · Active</p>
      </div>
      <div class="header-actions">
        <div class="search-box"><span>Search transactions...</span></div>
        <div class="icon-btn">
          <svg class="icon" viewBox="0 0 24 24"><path d="M18 8a6 6 0 10-12 0c0 7-3 9-3 9h18s-3-2-3-9"/><path d="M13.73 21a2 2 0 01-3.46 0"/></svg>
          <span class="dot"></span>
        </div>
        <div class="avatar"><%= user.getFullName().substring(0, 1).toUpperCase() %></div>
      </div>
    </div>

    <!-- Alert Banners -->
    <% 
      String msg = (String) request.getAttribute("message");
      String err = (String) request.getAttribute("error");
      if (msg != null) { 
    %>
      <div class="alert-banner alert-success">✔ <%= msg %></div>
    <% } else if (err != null) { %>
      <div class="alert-banner alert-danger">✖ <%= err %></div>
    <% } %>

    <!-- Balance Card & Account List -->
    <div class="row-2col">
      <div class="balance-card">
        <div class="balance-top">
          <div>
            <p class="balance-label">Total Available Balance</p>
            <div class="balance-value-row">
              <span class="balance-value" id="balanceValue"><%= fmt(currentBalance) %></span>
              <button class="eye-btn" id="toggleBalance" onclick="toggleBalance()">
                <svg class="icon" viewBox="0 0 24 24"><path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"/><circle cx="12" cy="12" r="3"/></svg>
              </button>
            </div>
          </div>
          <span class="status-pill">Active</span>
        </div>
        
        <div class="balance-actions">
          <button onclick="openModal('WITHDRAW')">
            <svg class="icon" viewBox="0 0 24 24"><path d="M4 12h16M14 6l6 6-6 6"/></svg> Withdraw
          </button>
          <button onclick="openModal('DEPOSIT')">
            <svg class="icon" viewBox="0 0 24 24"><path d="M12 3v14M6 11l6 6 6-6M4 21h16"/></svg> Deposit
          </button>
          <button>
            <svg class="icon" viewBox="0 0 24 24"><path d="M12 5v14M5 12h14"/></svg> More
          </button>
        </div>
      </div>

      <div class="acc-list">
        <div class="acc-item active" onclick="selectAccount(this)">
          <div>
            <p class="acc-name">Primary Savings Account</p>
            <p class="acc-number">XXXX <%= 4400 + user.getId() %></p>
          </div>
          <span class="acc-balance"><%= fmt(currentBalance) %></span>
        </div>
        <div class="acc-item" onclick="selectAccount(this)">
          <div>
            <p class="acc-name">Business Current Account</p>
            <p class="acc-number">XXXX 9902</p>
          </div>
          <span class="acc-balance">₹0.00</span>
        </div>
      </div>
    </div>

    <!-- KPI Row -->
    <div class="kpi-row">
      <div class="kpi-card">
        <div class="kpi-top"><p>Monthly Income</p>
          <svg class="icon" style="color:#1F7A54" viewBox="0 0 24 24"><path d="M7 17L17 7M7 7h10v10"/></svg>
        </div>
        <p class="kpi-val" style="color:#1F7A54"><%= fmt(monthIncome) %></p>
      </div>
      <div class="kpi-card">
        <div class="kpi-top"><p>Monthly Spending</p>
          <svg class="icon" style="color:#B23A48" viewBox="0 0 24 24"><path d="M17 7L7 17M17 17H7V7"/></svg>
        </div>
        <p class="kpi-val" style="color:#B23A48"><%= fmt(monthSpend) %></p>
      </div>
      <div class="kpi-card">
        <div class="kpi-top"><p>Savings Rate</p>
          <svg class="icon" style="color:#C9A227" viewBox="0 0 24 24"><circle cx="12" cy="12" r="9"/><path d="M12 7v5l3 3"/></svg>
        </div>
        <p class="kpi-val" style="color:#C9A227">62.8%</p>
      </div>
    </div>

    <!-- Charts Row -->
    <div class="chart-row">
      <div class="panel">
        <p class="panel-title">Weekly Spending Trend</p>
        <svg id="areaChart" viewBox="0 0 560 180" style="width:100%; height:180px; overflow:visible;"></svg>
      </div>
      <div class="panel">
        <p class="panel-title">Spending by Category</p>
        <svg id="pieChart" viewBox="0 0 140 140" style="width:100%; height:140px;"></svg>
        <div class="legend-row">
          <% for (CatSlice c : catData) { %>
            <div class="legend-item"><span class="legend-swatch" style="background:<%= c.color %>"></span><%= c.name %></div>
          <% } %>
        </div>
      </div>
    </div>

    <!-- Recent Transactions & Goals -->
    <div class="ledger-goals-row">
      <div class="panel" style="padding:20px 24px;">
        <div class="ledger-header">
          <p>Recent Transactions — Passbook</p>
          <span>View All →</span>
        </div>
        <div>
          <% if (history == null || history.isEmpty()) { %>
            <p style="font-size: 13px; color: #8A93A6; padding: 10px 0;">No Transaction Available Here.</p>
          <% } else {
               for (Transaction t : history) {
                 boolean isDeposit = "DEPOSIT".equalsIgnoreCase(t.getType());
                 String badgeBg = isDeposit ? "#E9F4EE" : "#F3ECEC";
                 String badgeColor = isDeposit ? "#1F7A54" : "#B23A48";
                 String sign = isDeposit ? "+" : "−";
          %>
            <div class="txn-row">
              <div class="txn-left">
                <div class="txn-icon" style="background:<%= badgeBg %>; color:<%= badgeColor %>">
                  <%= isDeposit ? "↓" : "↑" %>
                </div>
                <div>
                  <p class="txn-name"><%= isDeposit ? "Deposit" : "Withdrawal" %></p>
                  <p class="txn-meta"><%= t.getTimestamp() %></p>
                </div>
              </div>
              <span class="txn-amt" style="color:<%= badgeColor %>"><%= sign %><%= fmt(t.getAmount()) %></span>
            </div>
          <%   }
             } %>
        </div>
      </div>

      <div>
        <div class="goals-panel">
          <p class="panel-title">Savings Goals</p>
          <% for (Goal g : goals) {
               double pct = (g.saved / g.target) * 100;
          %>
            <div class="goal-block">
              <div class="goal-top">
                <span class="goal-name"><%= g.name %></span>
                <span class="goal-nums"><%= fmt(g.saved) %> / <%= fmt(g.target) %></span>
              </div>
              <div class="goal-track"><div class="goal-fill" style="width:<%= pct %>%; background:<%= g.color %>"></div></div>
            </div>
          <% } %>
        </div>
        <div class="fd-card">
          <p class="fd-label">Active FD</p>
          <p class="fd-val">₹1,50,000</p>
          <p class="fd-meta">7.1% p.a. · Maturity 12 Mar 2028</p>
        </div>
      </div>
    </div>
  </main>
</div>

<!-- Modal -->
<div class="modal-overlay" id="txModal">
  <div class="modal-box">
    <div style="display: flex; justify-content: space-between; align-items: center;">
      <h3 id="modalTitle" style="font-size: 20px; margin: 0; color: #0B1A2E;">Transaction</h3>
      <span onclick="closeModal()" style="cursor: pointer; font-size: 28px; line-height: 1; color: #8A93A6;">&times;</span>
    </div>
    <form action="${pageContext.request.contextPath}/transactionServlet" method="post">
      <input type="hidden" name="type" id="txType" value="DEPOSIT" />
      <label style="font-size: 13px; color: #6B7A99; display: block; margin-top: 16px; font-weight: 500;">Enter Amount (INR):</label>
      <input type="number" name="amount" placeholder="0.00" min="1" step="any" required />
      <button type="submit" class="btn-submit">Confirm Transaction</button>
    </form>
  </div>
</div>

<script>
  var totalBalance = <%= currentBalance %>;
  var showBalance = true;

  function fmtINR(n) {
    var abs = Math.abs(n);
    return "₹" + abs.toLocaleString("en-IN", { minimumFractionDigits: 2, maximumFractionDigits: 2 });
  }

  function toggleBalance() {
    showBalance = !showBalance;
    document.getElementById("balanceValue").textContent = showBalance ? fmtINR(totalBalance) : "₹ •••••••";
  }

  function selectAccount(el) {
    document.querySelectorAll(".acc-item").forEach(function(n){ n.classList.remove("active"); });
    el.classList.add("active");
  }

  function openModal(type) {
    document.getElementById('txType').value = type;
    document.getElementById('modalTitle').innerText = (type === 'DEPOSIT') ? 'Deposit Funds' : 'Withdraw Funds';
    document.getElementById('txModal').style.display = 'grid';
  }
  function closeModal() {
    document.getElementById('txModal').style.display = 'none';
  }
  document.getElementById('txModal').addEventListener('click', function(e) {
    if (e.target === this) closeModal();
  });

  // Weekly Spend Chart
  var spendData = [
    <% for (int i = 0; i < spendData.length; i++) { %>
    { day: "<%= spendData[i].day %>", amt: <%= spendData[i].amt %> }<%= i < spendData.length - 1 ? "," : "" %>
    <% } %>
  ];

  (function drawAreaChart() {
    var svg = document.getElementById("areaChart");
    var w = 560, h = 180, padX = 20, padY = 14;
    var max = Math.max.apply(null, spendData.map(function(d){ return d.amt; }));
    var stepX = (w - padX * 2) / (spendData.length - 1);
    var pts = spendData.map(function(d, i) {
      var x = padX + i * stepX;
      var y = h - padY - (d.amt / max) * (h - padY * 2);
      return [x, y];
    });
    var linePath = "M " + pts.map(function(p){ return p[0] + "," + p[1]; }).join(" L ");
    var areaPath = linePath + " L " + pts[pts.length-1][0] + "," + (h-padY) + " L " + pts[0][0] + "," + (h-padY) + " Z";

    var ns = "http://www.w3.org/2000/svg";
    var defs = document.createElementNS(ns, "defs");
    defs.innerHTML = '<linearGradient id="spendFill" x1="0" y1="0" x2="0" y2="1">' +
      '<stop offset="0%" stop-color="#C9A227" stop-opacity="0.35"/>' +
      '<stop offset="100%" stop-color="#C9A227" stop-opacity="0"/></linearGradient>';
    svg.appendChild(defs);

    var area = document.createElementNS(ns, "path");
    area.setAttribute("d", areaPath);
    area.setAttribute("fill", "url(#spendFill)");
    svg.appendChild(area);

    var line = document.createElementNS(ns, "path");
    line.setAttribute("d", linePath);
    line.setAttribute("fill", "none");
    line.setAttribute("stroke", "#C9A227");
    line.setAttribute("stroke-width", "2.5");
    line.setAttribute("stroke-linecap", "round");
    svg.appendChild(line);

    spendData.forEach(function(d, i) {
      var t = document.createElementNS(ns, "text");
      t.setAttribute("x", pts[i][0]);
      t.setAttribute("y", h - 1);
      t.setAttribute("text-anchor", "middle");
      t.setAttribute("font-size", "11");
      t.setAttribute("fill", "#8A93A6");
      t.textContent = d.day;
      svg.appendChild(t);

      var dot = document.createElementNS(ns, "circle");
      dot.setAttribute("cx", pts[i][0]);
      dot.setAttribute("cy", pts[i][1]);
      dot.setAttribute("r", "4");
      dot.setAttribute("fill", "#C9A227");
      dot.setAttribute("stroke", "#FFFFFF");
      dot.setAttribute("stroke-width", "2");
      dot.innerHTML = "<title>" + fmtINR(d.amt) + "</title>";
      svg.appendChild(dot);
    });
  })();

  // Pie Chart
  var catData = [
    <% for (int i = 0; i < catData.length; i++) { %>
    { name: "<%= catData[i].name %>", value: <%= catData[i].value %>, color: "<%= catData[i].color %>" }<%= i < catData.length - 1 ? "," : "" %>
    <% } %>
  ];

  (function drawPieChart() {
    var svg = document.getElementById("pieChart");
    var cx = 70, cy = 70, rOuter = 58, rInner = 38;
    var total = catData.reduce(function(s, c){ return s + c.value; }, 0);
    var angle = -Math.PI / 2;
    var ns = "http://www.w3.org/2000/svg";

    function point(r, a) { return [cx + r * Math.cos(a), cy + r * Math.sin(a)]; }

    catData.forEach(function(c) {
      var slice = (c.value / total) * Math.PI * 2;
      var a0 = angle, a1 = angle + slice;
      angle = a1;
      var large = slice > Math.PI ? 1 : 0;
      var p0o = point(rOuter, a0), p1o = point(rOuter, a1);
      var p0i = point(rInner, a1), p1i = point(rInner, a0);
      var d = "M " + p0o[0] + "," + p0o[1] +
        " A " + rOuter + "," + rOuter + " 0 " + large + " 1 " + p1o[0] + "," + p1o[1] +
        " L " + p0i[0] + "," + p0i[1] +
        " A " + rInner + "," + rInner + " 0 " + large + " 0 " + p1i[0] + "," + p1i[1] + " Z";
      var path = document.createElementNS(ns, "path");
      path.setAttribute("d", d);
      path.setAttribute("fill", c.color);
      path.setAttribute("stroke", "#FFFFFF");
      path.setAttribute("stroke-width", "2");
      path.innerHTML = "<title>" + c.name + ": " + fmtINR(c.value) + "</title>";
      svg.appendChild(path);
    });
  })();
</script>
</body>
</html>