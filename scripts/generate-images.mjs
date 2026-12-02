import { spawn } from 'node:child_process';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const rootDir = path.resolve(__dirname, '..');
const publicDir = path.join(rootDir, 'public');

const CHROME_PATH =
  'C:\\Program Files\\Google\\Chrome\\Application\\chrome.exe';

async function waitForHttp(url, timeoutMs = 15000) {
  const start = Date.now();
  while (Date.now() - start < timeoutMs) {
    try {
      const res = await fetch(url);
      if (res.ok) return await res.json();
    } catch {
      // wait
    }
    await new Promise((r) => setTimeout(r, 200));
  }
  throw new Error(`Timeout waiting for ${url}`);
}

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

async function capture(cdp, filePath, width, height, outputPath) {
  await cdp.send('Emulation.setDeviceMetricsOverride', {
    width,
    height,
    deviceScaleFactor: 1,
    mobile: false,
  });

  const fileUrl = `file:///${filePath.replace(/\\/g, '/')}`;
  await cdp.send('Page.navigate', { url: fileUrl });
  // Wait a short bit for rendering and font layout
  await new Promise((r) => setTimeout(r, 600));

  const result = await cdp.send('Page.captureScreenshot', {
    format: 'png',
    clip: {
      x: 0,
      y: 0,
      width,
      height,
      scale: 1,
    },
  });

  const buf = Buffer.from(result.data, 'base64');
  fs.writeFileSync(outputPath, buf);
  console.log(`Wrote ${outputPath} (${width}x${height}, ${buf.length} bytes)`);
}

async function main() {
  const port = 9333;
  const chromeProcess = spawn(
    CHROME_PATH,
    [
      '--headless=new',
      `--remote-debugging-port=${port}`,
      '--disable-gpu',
      '--no-first-run',
      '--no-default-browser-check',
      '--user-data-dir=' +
        path.join(os.tmpdir(), 'chrome-user-data-' + Date.now()),
    ],
    { stdio: 'ignore' },
  );

  try {
    const list = await waitForHttp(`http://127.0.0.1:${port}/json`);
    const page = list.find((t) => t.type === 'page') || list[0];
    if (!page || !page.webSocketDebuggerUrl) {
      throw new Error('No debugger WebSocket found');
    }

    const cdp = new CdpClient(page.webSocketDebuggerUrl);
    await cdp.connect();
    await cdp.send('Page.enable');

    // 1. OG Image (1200 x 630)
    await capture(
      cdp,
      path.join(publicDir, 'og-image.svg'),
      1200,
      630,
      path.join(publicDir, 'og-image.png'),
    );

    // 2. Apple Touch Icon (180 x 180)
    await capture(
      cdp,
      path.join(publicDir, 'favicon.svg'),
      180,
      180,
      path.join(publicDir, 'apple-touch-icon.png'),
    );

    // 3. Favicon 32x32
    await capture(
      cdp,
      path.join(publicDir, 'favicon.svg'),
      32,
      32,
      path.join(publicDir, 'favicon-32x32.png'),
    );

    // 4. Favicon 16x16
    await capture(
      cdp,
      path.join(publicDir, 'favicon.svg'),
      16,
      16,
      path.join(publicDir, 'favicon-16x16.png'),
    );

    // Also copy 32x32 as favicon.ico (most browsers accept PNG-encoded ICO directly)
    fs.copyFileSync(
      path.join(publicDir, 'favicon-32x32.png'),
      path.join(publicDir, 'favicon.ico'),
    );
    console.log('Copied favicon-32x32.png to favicon.ico');

    cdp.close();
  } finally {
    chromeProcess.kill('SIGKILL');
  }
}

main().catch((err) => {
  console.error(err);
  process.exit(1);
});
