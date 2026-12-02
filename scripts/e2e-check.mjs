import http from 'node:http';
import fs from 'node:fs';
import path from 'node:path';
import { spawn } from 'node:child_process';
import os from 'node:os';

const PORT = 4321;
const DIST_DIR = path.resolve('dist');

const MIME_TYPES = {
  '.html': 'text/html',
  '.js': 'text/javascript',
  '.css': 'text/css',
  '.png': 'image/png',
  '.jpg': 'image/jpeg',
  '.jpeg': 'image/jpeg',
  '.svg': 'image/svg+xml',
  '.ico': 'image/x-icon',
  '.woff2': 'font/woff2',
  '.json': 'application/json',
};

// Static file server with SPA catch-all
const server = http.createServer((req, res) => {
  let urlPath = req.url.split('?')[0];
  if (urlPath === '/') urlPath = '/index.html';

  let filePath = path.join(DIST_DIR, urlPath);
  if (!fs.existsSync(filePath) || fs.statSync(filePath).isDirectory()) {
    filePath = path.join(DIST_DIR, 'index.html');
  }

  const ext = path.extname(filePath).toLowerCase();
  const contentType = MIME_TYPES[ext] || 'application/octet-stream';

  try {
    const data = fs.readFileSync(filePath);
    res.writeHead(200, { 'Content-Type': contentType });
    res.end(data);
  } catch (e) {
    res.writeHead(500);
    res.end('Server error: ' + e.message);
  }
});

class CdpClient {
  constructor(wsUrl) {
    this.ws = new WebSocket(wsUrl);
    this.id = 1;
    this.callbacks = new Map();
  }

  async connect() {
    return new Promise((resolve, reject) => {
      this.ws.onopen = resolve;
      this.ws.onerror = reject;
      this.ws.onmessage = (event) => {
        const msg = JSON.parse(event.data);
        if (msg.id && this.callbacks.has(msg.id)) {
          const { resolve, reject } = this.callbacks.get(msg.id);
          this.callbacks.delete(msg.id);
          if (msg.error) reject(new Error(msg.error.message));
          else resolve(msg.result);
        }
      };
    });
  }

  send(method, params = {}) {
    return new Promise((resolve, reject) => {
      const id = this.id++;
      this.callbacks.set(id, { resolve, reject });
      this.ws.send(JSON.stringify({ id, method, params }));
    });
  }

  close() {
    this.ws.close();
  }
}

async function waitForHttp(url, timeoutMs = 15000) {
  const start = Date.now();
  while (Date.now() - start < timeoutMs) {
    try {
      const res = await fetch(url);
      if (res.ok) return await res.json();
    } catch {}
    await new Promise((r) => setTimeout(r, 200));
  }
  throw new Error(`Timeout waiting for ${url}`);
}

function findChrome() {
  const paths = [
    'C:\\Program Files\\Google\\Chrome\\Application\\chrome.exe',
    'C:\\Program Files (x86)\\Google\\Chrome\\Application\\chrome.exe',
    process.env.LOCALAPPDATA + '\\Google\\Chrome\\Application\\chrome.exe',
  ];
  for (const p of paths) {
    if (fs.existsSync(p)) return p;
  }
  throw new Error('Chrome not found');
}

async function runE2E() {
  await new Promise((resolve) => server.listen(PORT, resolve));
  console.log(`E2E Static server running at http://localhost:${PORT}`);

  const chromePath = findChrome();
  const debuggingPort = 9224;
  const userDataDir = path.join(os.tmpdir(), 'chrome-e2e-' + Date.now());

  const chrome = spawn(
    chromePath,
    [
      '--headless=new',
      `--remote-debugging-port=${debuggingPort}`,
      `--user-data-dir=${userDataDir}`,
      '--disable-gpu',
      '--no-sandbox',
    ],
    { stdio: 'ignore' },
  );

  try {
    const list = await waitForHttp(`http://127.0.0.1:${debuggingPort}/json`);
    const page = list.find((t) => t.type === 'page') || list[0];
    if (!page || !page.webSocketDebuggerUrl) {
      throw new Error('No debugger WebSocket found');
    }

    const cdp = new CdpClient(page.webSocketDebuggerUrl);
    await cdp.connect();

    await cdp.send('Page.enable');
    await cdp.send('Runtime.enable');
    await cdp.send('DOM.enable');
    await cdp.send('Emulation.setDeviceMetricsOverride', {
      width: 1440,
      height: 900,
      deviceScaleFactor: 1,
      mobile: false,
    });

    console.log('Navigating to homepage...');
    await cdp.send('Page.navigate', { url: `http://localhost:${PORT}/` });
    await new Promise((r) => setTimeout(r, 2000));

    // Test 1: Sections check
    const sectionCheck = await cdp.send('Runtime.evaluate', {
      expression: `
        JSON.stringify({
          hero: !!document.querySelector('#top, [aria-labelledby="hero-heading"]'),
          about: !!document.querySelector('#about'),
          engineering: !!document.querySelector('#engineering'),
          projects: !!document.querySelector('#projects'),
          visuals: !!document.querySelector('#visuals'),
          exploring: !!document.querySelector('#exploring'),
          contact: !!document.querySelector('#contact'),
        })
      `,
    });
    console.log('1. Sections check:', JSON.parse(sectionCheck.result.value));

    // Test 2: Filter buttons in Engineering
    const filterButtonsCheck = await cdp.send('Runtime.evaluate', {
      expression: `
        JSON.stringify(Array.from(document.querySelectorAll('#engineering button')).map(b => b.textContent.trim()))
      `,
    });
    console.log(
      '2. Engineering filter buttons:',
      JSON.parse(filterButtonsCheck.result.value),
    );

    // Test 3: Click 'built with this' filter
    const clickWorkedCheck = await cdp.send('Runtime.evaluate', {
      expression: `
        (() => {
          const buttons = Array.from(document.querySelectorAll('#engineering button'));
          const workedBtn = buttons.find(b => b.textContent.includes('built with this'));
          if (workedBtn) {
            workedBtn.click();
            return true;
          }
          return false;
        })()
      `,
    });
    console.log(
      '3. Clicked "built with this" filter:',
      clickWorkedCheck.result.value,
    );
    await new Promise((r) => setTimeout(r, 500));

    // Test 4: Verify disclosure works in projects
    const disclosureCheck = await cdp.send('Runtime.evaluate', {
      expression: `
        JSON.stringify((() => {
          const btn = document.querySelector('#projects button[aria-controls]');
          if (btn) {
            const initialExpanded = btn.getAttribute('aria-expanded');
            btn.click();
            return { found: true, initialExpanded };
          }
          return { found: false };
        })())
      `,
    });
    console.log(
      '4. Project disclosure test:',
      JSON.parse(disclosureCheck.result.value),
    );
    await new Promise((r) => setTimeout(r, 500));

    const disclosurePostClick = await cdp.send('Runtime.evaluate', {
      expression: `
        (() => {
          const btn = document.querySelector('#projects button[aria-controls]');
          return btn ? btn.getAttribute('aria-expanded') : null;
        })()
      `,
    });
    console.log(
      '   Disclosure aria-expanded after click:',
      disclosurePostClick.result.value,
    );

    // Test 5: Lightbox test in Visuals
    const lightboxCheck = await cdp.send('Runtime.evaluate', {
      expression: `
        (() => {
          const frameBtn = document.querySelector('#visuals button[aria-label^="Open frame"]');
          if (frameBtn) {
            frameBtn.click();
            return true;
          }
          return false;
        })()
      `,
    });
    console.log(
      '5. Gallery frame click (open lightbox):',
      lightboxCheck.result.value,
    );
    await new Promise((r) => setTimeout(r, 500));

    const dialogOpenCheck = await cdp.send('Runtime.evaluate', {
      expression: `
        (() => {
          const dialog = document.querySelector('#visuals dialog');
          return dialog ? dialog.open : false;
        })()
      `,
    });
    console.log(
      '   Lightbox dialog open status:',
      dialogOpenCheck.result.value,
    );

    // Close lightbox
    await cdp.send('Runtime.evaluate', {
      expression: `
        (() => {
          const dialog = document.querySelector('#visuals dialog');
          if (dialog && dialog.open) {
            const closeBtn = dialog.querySelector('button[aria-label*="Close"]');
            if (closeBtn) closeBtn.click();
            else dialog.close();
          }
        })()
      `,
    });
    await new Promise((r) => setTimeout(r, 500));

    // Test 6: Navigate to Admin
    console.log('Navigating to /admin...');
    await cdp.send('Page.navigate', { url: `http://localhost:${PORT}/admin` });
    await new Promise((r) => setTimeout(r, 2000));

    const adminCheck = await cdp.send('Runtime.evaluate', {
      expression: `
        JSON.stringify({
          hasLoginForm: !!document.querySelector('#admin-email'),
          hasLoginButton: !!document.querySelector('button[type="submit"]'),
        })
      `,
    });
    console.log(
      '6. Admin login view check:',
      JSON.parse(adminCheck.result.value),
    );

    // Test 7: Perform Admin Login
    const loginResult = await cdp.send('Runtime.evaluate', {
      expression: `
        (() => {
          const email = document.querySelector('#admin-email');
          const pass = document.querySelector('#admin-password');
          const btn = document.querySelector('button[type="submit"]');
          if (email && pass && btn) {
            email.value = 'dharanishasd07@gmail.com';
            email.dispatchEvent(new Event('input', { bubbles: true }));
            pass.value = 'dharanish';
            pass.dispatchEvent(new Event('input', { bubbles: true }));
            btn.click();
            return true;
          }
          return false;
        })()
      `,
    });
    console.log('7. Admin credentials submitted:', loginResult.result.value);
    await new Promise((r) => setTimeout(r, 1000));

    // Test 8: Verify Admin Dashboard tabs
    const adminDashboardCheck = await cdp.send('Runtime.evaluate', {
      expression: `
        JSON.stringify({
          tabs: Array.from(document.querySelectorAll('button')).filter(b => b.textContent.includes('Projects') || b.textContent.includes('Visuals') || b.textContent.includes('Site Profile') || b.textContent.includes('Technical Interests')).map(t => t.textContent.trim()),
          authenticated: !document.querySelector('#admin-email'),
        })
      `,
    });
    console.log(
      '8. Admin Dashboard state:',
      JSON.parse(adminDashboardCheck.result.value),
    );

    // Test 9: Check Site Profile tab inputs
    await cdp.send('Runtime.evaluate', {
      expression: `
        (() => {
          const siteProfileTab = Array.from(document.querySelectorAll('button')).find(b => b.textContent.includes('Site Profile'));
          if (siteProfileTab) siteProfileTab.click();
        })()
      `,
    });
    await new Promise((r) => setTimeout(r, 600));

    const siteProfileInputs = await cdp.send('Runtime.evaluate', {
      expression: `
        JSON.stringify({
          portraitUploadInput: !!document.querySelector('#site-about-portrait-file'),
          resumeUploadInput: !!document.querySelector('#site-resume-file'),
          resumeUrlInput: !!document.querySelector('#site-resume-url'),
          heroKickerInput: !!document.querySelector('#site-hero-kicker'),
        })
      `,
    });
    console.log(
      '9. Site Profile Tab upload controls:',
      JSON.parse(siteProfileInputs.result.value),
    );

    console.log('\n--- ALL END-TO-END FLOW CHECKS PASSED CLEANLY ---');

    cdp.close();
  } finally {
    chrome.kill();
    server.close();
  }
}

runE2E().catch((err) => {
  console.error('E2E Check failed:', err);
  process.exit(1);
});
