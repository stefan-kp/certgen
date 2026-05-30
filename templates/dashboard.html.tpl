<!DOCTYPE html>
<html lang="de">
<head>
  <meta charset="UTF-8">
  <title>{{DOMAIN}} — Services</title>
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <link rel="preconnect" href="https://fonts.googleapis.com">
  <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
  <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
  <style>
    * {
      margin: 0;
      padding: 0;
      box-sizing: border-box;
    }

    :root {
      --glass-bg: rgba(255, 255, 255, 0.1);
      --glass-border: rgba(255, 255, 255, 0.2);
      --glass-shadow: 0 8px 32px rgba(0, 0, 0, 0.2);
      --text-primary: #ffffff;
      --text-secondary: rgba(255, 255, 255, 0.8);
      --accent: #60a5fa;
      --accent-hover: #93c5fd;
    }

    body {
      font-family: 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif;
      min-height: 100vh;
      background: linear-gradient(135deg, #1e1b4b 0%, #312e81 25%, #4c1d95 50%, #581c87 75%, #831843 100%);
      background-attachment: fixed;
      color: var(--text-primary);
      overflow-x: hidden;
    }

    body::before {
      content: '';
      position: fixed;
      top: 0;
      left: 0;
      width: 100%;
      height: 100%;
      background:
        radial-gradient(circle at 20% 20%, rgba(120, 119, 198, 0.3) 0%, transparent 50%),
        radial-gradient(circle at 80% 80%, rgba(255, 119, 198, 0.2) 0%, transparent 50%),
        radial-gradient(circle at 40% 60%, rgba(99, 102, 241, 0.2) 0%, transparent 40%);
      pointer-events: none;
      z-index: 0;
    }

    .container {
      position: relative;
      z-index: 1;
      max-width: 1400px;
      margin: 0 auto;
      padding: 2rem 1.5rem;
    }

    header {
      text-align: center;
      margin-bottom: 3rem;
      padding: 2.5rem 2rem;
      background: var(--glass-bg);
      backdrop-filter: blur(20px);
      -webkit-backdrop-filter: blur(20px);
      border: 1px solid var(--glass-border);
      border-radius: 24px;
      box-shadow: var(--glass-shadow);
    }

    .logo {
      font-size: 3rem;
      margin-bottom: 0.5rem;
    }

    h1 {
      font-size: 2.5rem;
      font-weight: 700;
      letter-spacing: -0.02em;
      margin-bottom: 0.5rem;
      background: linear-gradient(135deg, #fff 0%, #a5b4fc 100%);
      -webkit-background-clip: text;
      -webkit-text-fill-color: transparent;
      background-clip: text;
    }

    header p {
      color: var(--text-secondary);
      font-size: 1.1rem;
      font-weight: 400;
    }

    .grid {
      display: grid;
      grid-template-columns: repeat(auto-fill, minmax(320px, 1fr));
      gap: 1.5rem;
    }

    .card {
      background: var(--glass-bg);
      backdrop-filter: blur(20px);
      -webkit-backdrop-filter: blur(20px);
      border: 1px solid var(--glass-border);
      border-radius: 20px;
      padding: 2rem;
      box-shadow: var(--glass-shadow);
      transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
      display: flex;
      flex-direction: column;
      position: relative;
      overflow: hidden;
    }

    .card::before {
      content: '';
      position: absolute;
      top: 0;
      left: 0;
      right: 0;
      height: 1px;
      background: linear-gradient(90deg, transparent, rgba(255,255,255,0.4), transparent);
    }

    .card:hover {
      transform: translateY(-8px);
      box-shadow: 0 20px 40px rgba(0, 0, 0, 0.3);
      border-color: rgba(255, 255, 255, 0.3);
      background: rgba(255, 255, 255, 0.15);
    }

    .card-icon {
      font-size: 2.5rem;
      margin-bottom: 1rem;
      display: inline-block;
    }

    .card-header {
      display: flex;
      align-items: center;
      gap: 1rem;
      margin-bottom: 1rem;
    }

    .card-title {
      font-size: 1.4rem;
      font-weight: 600;
      color: var(--text-primary);
    }

    .card-desc {
      color: var(--text-secondary);
      font-size: 0.95rem;
      line-height: 1.6;
      margin-bottom: 1.5rem;
      flex-grow: 1;
    }

    .card-tag {
      display: inline-block;
      padding: 0.25rem 0.75rem;
      background: rgba(96, 165, 250, 0.2);
      border: 1px solid rgba(96, 165, 250, 0.3);
      border-radius: 20px;
      font-size: 0.75rem;
      font-weight: 500;
      color: var(--accent);
      margin-bottom: 1rem;
    }

    .link-btn {
      display: inline-flex;
      align-items: center;
      justify-content: center;
      gap: 0.5rem;
      padding: 0.875rem 1.75rem;
      font-size: 0.95rem;
      font-weight: 500;
      background: linear-gradient(135deg, rgba(96, 165, 250, 0.3) 0%, rgba(147, 197, 253, 0.2) 100%);
      color: var(--text-primary);
      border: 1px solid rgba(96, 165, 250, 0.4);
      border-radius: 12px;
      text-decoration: none;
      transition: all 0.25s ease;
      backdrop-filter: blur(10px);
    }

    .link-btn:hover {
      background: linear-gradient(135deg, rgba(96, 165, 250, 0.5) 0%, rgba(147, 197, 253, 0.4) 100%);
      border-color: var(--accent);
      transform: scale(1.02);
      box-shadow: 0 4px 20px rgba(96, 165, 250, 0.3);
    }

    .link-btn svg {
      width: 16px;
      height: 16px;
      transition: transform 0.25s ease;
    }

    .link-btn:hover svg {
      transform: translateX(3px);
    }

    footer {
      text-align: center;
      padding: 3rem 1rem 2rem;
      color: var(--text-secondary);
      font-size: 0.9rem;
    }

    footer a {
      color: var(--accent);
      text-decoration: none;
    }

    footer a:hover {
      text-decoration: underline;
    }

    @media (max-width: 768px) {
      .container {
        padding: 1rem;
      }

      header {
        padding: 1.5rem 1rem;
        margin-bottom: 2rem;
      }

      h1 {
        font-size: 1.75rem;
      }

      .logo {
        font-size: 2.5rem;
      }

      .grid {
        grid-template-columns: 1fr;
        gap: 1rem;
      }

      .card {
        padding: 1.5rem;
      }

      .card-title {
        font-size: 1.2rem;
      }
    }

    @keyframes float {
      0%, 100% { transform: translateY(0px); }
      50% { transform: translateY(-10px); }
    }

    .floating {
      animation: float 6s ease-in-out infinite;
    }

    /* --- system stats bar --- */
    .stats-bar {
      display: grid;
      grid-template-columns: repeat(auto-fit, minmax(150px, 1fr));
      gap: 1rem;
      padding: 1.25rem 1.5rem;
      margin-bottom: 2rem;
      background: var(--glass-bg);
      backdrop-filter: blur(20px);
      -webkit-backdrop-filter: blur(20px);
      border: 1px solid var(--glass-border);
      border-radius: 20px;
      box-shadow: var(--glass-shadow);
      position: relative;
      overflow: hidden;
    }

    .stats-bar::before {
      content: '';
      position: absolute;
      top: 0; left: 0; right: 0;
      height: 1px;
      background: linear-gradient(90deg, transparent, rgba(255,255,255,0.4), transparent);
    }

    .stat {
      display: flex;
      flex-direction: column;
      align-items: center;
      gap: 0.35rem;
      padding: 0.5rem;
    }

    .stat-label {
      font-size: 0.7rem;
      font-weight: 500;
      letter-spacing: 0.08em;
      text-transform: uppercase;
      color: var(--text-secondary);
      display: flex;
      align-items: center;
      gap: 0.4rem;
    }

    .stat-value {
      font-size: 1.5rem;
      font-weight: 600;
      color: var(--text-primary);
      font-variant-numeric: tabular-nums;
      letter-spacing: -0.01em;
    }

    .stat-sub {
      font-size: 0.7rem;
      color: var(--text-secondary);
      font-variant-numeric: tabular-nums;
    }

    .stat-bar {
      width: 100%;
      height: 4px;
      border-radius: 2px;
      background: rgba(255, 255, 255, 0.08);
      overflow: hidden;
      margin-top: 0.2rem;
    }

    .stat-bar > span {
      display: block;
      height: 100%;
      width: 0%;
      background: linear-gradient(90deg, #60a5fa, #a78bfa);
      transition: width 0.6s ease, background 0.6s ease;
    }

    .stat.warn .stat-value { color: #fbbf24; }
    .stat.warn .stat-bar > span { background: linear-gradient(90deg, #fbbf24, #f59e0b); }
    .stat.crit .stat-value { color: #f87171; }
    .stat.crit .stat-bar > span { background: linear-gradient(90deg, #f87171, #ef4444); }

    .stats-meta {
      grid-column: 1 / -1;
      display: flex;
      justify-content: space-between;
      align-items: center;
      font-size: 0.72rem;
      color: var(--text-secondary);
      padding-top: 0.4rem;
      border-top: 1px solid rgba(255,255,255,0.08);
    }

    .stats-dot {
      display: inline-block;
      width: 7px;
      height: 7px;
      border-radius: 50%;
      background: #10b981;
      margin-right: 0.4rem;
      box-shadow: 0 0 6px rgba(16,185,129,0.7);
    }

    .stats-dot.stale { background: #f87171; box-shadow: 0 0 6px rgba(248,113,113,0.7); }

    @media (max-width: 768px) {
      .stats-bar { padding: 1rem; }
      .stat-value { font-size: 1.2rem; }
    }
  </style>
</head>
<body>
  <div class="container">
    <header>
      <div class="logo floating">&#127867;</div>
      <h1>{{DOMAIN}}</h1>
      <p style="opacity:.7;margin-top:.5rem">Home services dashboard</p>
      <p>Deine private Service-Zentrale</p>
    </header>

    <section class="stats-bar" id="stats-bar" aria-label="System-Status">
      <div class="stat" id="stat-cpu">
        <span class="stat-label">&#129504; CPU</span>
        <span class="stat-value" data-field="cpu">–</span>
        <div class="stat-bar"><span data-bar="cpu"></span></div>
        <span class="stat-sub" data-field="cpu-sub">&nbsp;</span>
      </div>
      <div class="stat" id="stat-temp">
        <span class="stat-label">&#127777;&#65039; Temp</span>
        <span class="stat-value" data-field="temp">–</span>
        <div class="stat-bar"><span data-bar="temp"></span></div>
        <span class="stat-sub" data-field="temp-sub">&nbsp;</span>
      </div>
      <div class="stat" id="stat-mem">
        <span class="stat-label">&#129518; RAM</span>
        <span class="stat-value" data-field="mem">–</span>
        <div class="stat-bar"><span data-bar="mem"></span></div>
        <span class="stat-sub" data-field="mem-sub">&nbsp;</span>
      </div>
      <div class="stat" id="stat-disk">
        <span class="stat-label">&#128190; Disk</span>
        <span class="stat-value" data-field="disk">–</span>
        <div class="stat-bar"><span data-bar="disk"></span></div>
        <span class="stat-sub" data-field="disk-sub">&nbsp;</span>
      </div>
      <div class="stat" id="stat-uptime">
        <span class="stat-label">&#9201;&#65039; Uptime</span>
        <span class="stat-value" data-field="uptime" style="font-size:1.1rem;">–</span>
        <span class="stat-sub" data-field="load">load –</span>
      </div>
      <div class="stats-meta">
        <span><span class="stats-dot" id="stats-dot"></span><span id="stats-status">Lade…</span></span>
        <span id="stats-time">–</span>
      </div>
    </section>

    <div class="grid">
{{CARDS}}
    </div>

    <footer>
      <p>&copy; 2026 {{DOMAIN}} &middot; {{COUNT}} Services</p>
    </footer>
  </div>
  <script>
    // If this dashboard is opened via the external (e.g. Tailscale) domain,
    // rewrite every service link to that domain so the links stay reachable
    // from outside the LAN. No-op when EXT_DOMAIN is not configured or when
    // viewed on the base domain.
    (function () {
      var base = "{{DOMAIN}}", ext = "{{EXT_DOMAIN}}";
      if (!ext) return;
      var host = location.hostname;
      if (host !== ext && !host.endsWith("." + ext)) return;
      document.querySelectorAll('a.link-btn').forEach(function (a) {
        a.href = a.href.replace("." + base + "/", "." + ext + "/");
      });
    })();
  </script>
  <script>
    // Poll /stats.json (refreshed by pi-stats.timer every 5s).
    // Uses cache:no-store so the browser doesn't pin a stale copy.
    (function () {
      const $ = (sel) => document.querySelector(sel);
      const setText = (field, value) => {
        document.querySelectorAll('[data-field="' + field + '"]').forEach((el) => {
          el.textContent = value;
        });
      };
      const setBar = (key, pct, warn = 75, crit = 90) => {
        const bar = document.querySelector('[data-bar="' + key + '"]');
        if (!bar) return;
        const stat = bar.closest('.stat');
        bar.style.width = Math.max(0, Math.min(100, pct)) + '%';
        stat.classList.toggle('warn', pct >= warn && pct < crit);
        stat.classList.toggle('crit', pct >= crit);
      };
      const fmtTime = (ts) => {
        const d = new Date(ts * 1000);
        return d.toLocaleTimeString('de-DE');
      };

      let lastTs = 0;
      async function tick() {
        try {
          const r = await fetch('/stats.json?_=' + Date.now(), { cache: 'no-store' });
          if (!r.ok) throw new Error('HTTP ' + r.status);
          const s = await r.json();

          setText('cpu', s.cpu_percent.toFixed(1) + '%');
          setText('cpu-sub', s.cores + ' Kerne');
          setBar('cpu', s.cpu_percent);

          if (s.temp_c == null) {
            setText('temp', '—');
            setText('temp-sub', 'kein Sensor');
            setBar('temp', 0);
          } else {
            setText('temp', s.temp_c.toFixed(1) + '°C');
            setText('temp-sub', ' ');
            // 40°C → 0%, 85°C → 100% mapping for the bar
            setBar('temp', ((s.temp_c - 40) / 45) * 100, 60, 80);
          }

          setText('mem', s.mem_percent.toFixed(0) + '%');
          setText('mem-sub', s.mem_used_gb.toFixed(1) + ' / ' + s.mem_total_gb.toFixed(1) + ' GB');
          setBar('mem', s.mem_percent);

          setText('disk', s.disk_percent.toFixed(0) + '%');
          setText('disk-sub', s.disk_used_gb.toFixed(0) + ' / ' + s.disk_total_gb.toFixed(0) + ' GB');
          setBar('disk', s.disk_percent);

          setText('uptime', s.uptime_human);
          setText('load', 'load ' + s.load.join(' / '));

          $('#stats-time').textContent = 'aktualisiert ' + fmtTime(s.ts);
          $('#stats-status').textContent = 'Live';
          $('#stats-dot').classList.toggle('stale', (Date.now() / 1000 - s.ts) > 30);
          lastTs = s.ts;
        } catch (e) {
          $('#stats-status').textContent = 'Fehler: ' + e.message;
          $('#stats-dot').classList.add('stale');
        }
      }

      tick();
      setInterval(tick, 5000);
    })();
  </script>
</body>
</html>
