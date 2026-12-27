#!/usr/bin/env node
/**
 * FinWise Automated Presentation Screenshot Capture (AIO-268)
 *
 * Captures high-resolution Light & Dark mode screenshots across both
 * mobile (390x844) and desktop (1280x720) viewports for all 6 key flows:
 *   1. Sign In (login.html)
 *   2. Home / Dashboard (dashboard.html)
 *   3. Goals / Financial Summary (summary.html)
 *   4. Insights — Cash Flow Forecast & AI Chat (insights.html)
 *   5. Quick AI Receipt Scan & Split Bill (dashboard.html + Split Bill modal)
 *   6. Profile — Collapsed Accordions & Theme Switch (profile.html)
 *
 * Usage:
 *   node scripts/capture-screenshots.mjs
 *   node scripts/capture-screenshots.mjs --base-url=https://www.finwise-app.xyz
 *   node scripts/capture-screenshots.mjs --only=light --viewport=mobile
 *   node scripts/capture-screenshots.mjs --dry-run
 */

import fs from 'node:fs';
import path from 'node:path';
import http from 'node:http';
import { fileURLToPath } from 'node:url';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);
const REPO_ROOT = path.resolve(__dirname, '..');
const PUBLIC_DIR = path.join(REPO_ROOT, 'public');
const OUTPUT_DIR = path.join(REPO_ROOT, 'docs', 'screenshots');

const MIME_TYPES = {
  '.html': 'text/html; charset=utf-8',
  '.js': 'application/javascript; charset=utf-8',
  '.mjs': 'application/javascript; charset=utf-8',
  '.css': 'text/css; charset=utf-8',
  '.json': 'application/json; charset=utf-8',
  '.svg': 'image/svg+xml',
  '.png': 'image/png',
  '.jpg': 'image/jpeg',
  '.jpeg': 'image/jpeg',
  '.webp': 'image/webp',
  '.ico': 'image/x-icon'
};

const VIEWPORTS = {
  mobile: { name: 'mobile', width: 390, height: 844, deviceScaleFactor: 2, isMobile: true, hasTouch: true },
  desktop: { name: 'desktop', width: 1280, height: 720, deviceScaleFactor: 2, isMobile: false, hasTouch: false }
};

const THEMES = ['light', 'dark'];

const FLOWS = [
  {
    id: '01-signin',
    label: 'Sign In',
    route: '/login.html',
    authenticated: false,
    fullPage: false
  },
  {
    id: '02-dashboard',
    label: 'Home / Dashboard',
    route: '/dashboard.html',
    authenticated: true,
    fullPage: false
  },
  {
    id: '03-goals-summary',
    label: 'Goals / Financial Summary',
    route: '/summary.html',
    authenticated: true,
    fullPage: false
  },
  {
    id: '04-insights-ai',
    label: 'Insights (Cash Flow Forecast + AI Chat)',
    route: '/insights.html',
    authenticated: true,
    fullPage: false
  },
  {
    id: '05-quick-ai-split-bill',
    label: 'Quick AI Receipt Scan & Split Bill',
    route: '/dashboard.html',
    authenticated: true,
    fullPage: false,
    beforeCapture: async (page) => {
      await page.evaluate(() => {
        if (window.FinWiseSplitBill && typeof window.FinWiseSplitBill.open === 'function') {
          window.FinWiseSplitBill.open({
            merchant: 'UTM Arked Cengal',
            category: 'Food & Dining',
            date: new Date().toISOString().slice(0, 10),
            total: 48.0,
            items: [
              { name: 'Nasi Ayam Penyet (x2)', price: 18.0 },
              { name: 'Mee Goreng Mamak', price: 9.5 },
              { name: 'Teh Tarik Ais (x3)', price: 9.0 },
              { name: 'Roti Canai & Kuih Platter', price: 11.5 }
            ]
          });
        }
      });
      await page.waitForTimeout(450);
    }
  },
  {
    id: '06-profile-settings',
    label: 'Profile (Collapsed Accordions + Theme Switch)',
    route: '/profile.html',
    authenticated: true,
    fullPage: false
  }
];

function parseCliArgs(argv) {
  const opts = {
    baseUrl: process.env.BASE_URL || '',
    onlyTheme: null,
    onlyViewport: null,
    dryRun: false
  };
  for (const arg of argv) {
    if (arg === '--dry-run') opts.dryRun = true;
    else if (arg === '--prod') opts.baseUrl = 'https://www.finwise-app.xyz';
    else if (arg.startsWith('--base-url=')) opts.baseUrl = arg.slice('--base-url='.length).replace(/\/$/, '');
    else if (arg.startsWith('--only=')) opts.onlyTheme = arg.slice('--only='.length).toLowerCase();
    else if (arg.startsWith('--viewport=')) opts.onlyViewport = arg.slice('--viewport='.length).toLowerCase();
  }
  return opts;
}

function startLocalStaticServer(rootDir) {
  return new Promise((resolve, reject) => {
    const server = http.createServer((req, res) => {
      const reqUrl = new URL(req.url || '/', 'http://127.0.0.1');
      let safePath = decodeURIComponent(reqUrl.pathname);
      if (safePath === '/') safePath = '/dashboard.html';
      const resolved = path.resolve(rootDir, '.' + safePath);
      if (!resolved.startsWith(rootDir)) {
        res.writeHead(403);
        res.end('Forbidden');
        return;
      }
      fs.readFile(resolved, (err, data) => {
        if (err) {
          res.writeHead(404);
          res.end('Not Found');
          return;
        }
        const ext = path.extname(resolved).toLowerCase();
        res.writeHead(200, { 'Content-Type': MIME_TYPES[ext] || 'application/octet-stream' });
        res.end(data);
      });
    });
    server.on('error', reject);
    server.listen(0, '127.0.0.1', () => {
      const addr = server.address();
      resolve({ server, url: `http://127.0.0.1:${addr.port}` });
    });
  });
}

async function seedBrowserState(page, { theme, authenticated }) {
  await page.addInitScript(({ themeMode, isAuthed }) => {
    try {
      localStorage.setItem('finwise_theme_mode', themeMode);
      localStorage.setItem('theme', themeMode);
      if (themeMode === 'dark') {
        document.documentElement.classList.add('dark');
      } else {
        document.documentElement.classList.remove('dark');
      }
      if (isAuthed) {
        const demoSession = {
          user: {
            id: '00000000-0000-4000-8000-000000000001',
            email: 'demo@finwise-app.xyz',
            user_metadata: { full_name: 'Demo Finwise' }
          },
          isDemo: true
        };
        localStorage.setItem('finwise_session', JSON.stringify(demoSession));
        localStorage.setItem('finwise_demo_mode', 'true');
        localStorage.setItem('finwise_user_email', 'demo@finwise-app.xyz');
        localStorage.setItem('finwise_user_name', 'Demo Finwise');
        localStorage.setItem('finwise_monthly_budget', '2500');
      } else {
        localStorage.removeItem('finwise_session');
        localStorage.removeItem('finwise_demo_mode');
      }
    } catch (_) {
      // Ignore storage errors on restricted origins
    }
  }, { themeMode: theme, isAuthed: authenticated });
}

async function main() {
  const opts = parseCliArgs(process.argv.slice(2));
  const selectedThemes = opts.onlyTheme ? THEMES.filter((t) => t === opts.onlyTheme) : THEMES;
  const selectedViewports = opts.onlyViewport
    ? Object.values(VIEWPORTS).filter((v) => v.name === opts.onlyViewport)
    : Object.values(VIEWPORTS);

  if (selectedThemes.length === 0 || selectedViewports.length === 0) {
    console.error('[AIO-268] Invalid --only or --viewport filter. Use --only=light|dark and --viewport=mobile|desktop.');
    process.exit(1);
  }

  const targets = [];
  for (const flow of FLOWS) {
    for (const theme of selectedThemes) {
      for (const vp of selectedViewports) {
        const filename = `${flow.id}-${theme}-${vp.name}.png`;
        targets.push({ flow, theme, vp, filename, outPath: path.join(OUTPUT_DIR, filename) });
      }
    }
  }

  if (opts.dryRun) {
    console.log(`[AIO-268] Dry run: ${targets.length} presentation screenshots planned -> docs/screenshots/`);
    for (const t of targets) {
      console.log(`  - ${t.filename} (${t.flow.label} | ${t.theme} | ${t.vp.width}x${t.vp.height})`);
    }
    return;
  }

  let playwright;
  try {
    playwright = await import('playwright');
  } catch (err) {
    console.error('[AIO-268] Playwright is not installed in this environment.');
    console.error('Install it once with: npm i -D playwright && npx playwright install chromium');
    process.exit(1);
  }

  fs.mkdirSync(OUTPUT_DIR, { recursive: true });

  let localServer = null;
  let baseUrl = opts.baseUrl;
  if (!baseUrl) {
    const serveDir = fs.existsSync(PUBLIC_DIR) ? PUBLIC_DIR : REPO_ROOT;
    localServer = await startLocalStaticServer(serveDir);
    baseUrl = localServer.url;
    console.log(`[AIO-268] Serving static FinWise build from ${serveDir} at ${baseUrl}`);
  } else {
    console.log(`[AIO-268] Capturing screenshots from ${baseUrl}`);
  }

  const browser = await playwright.chromium.launch({ headless: true });
  try {
    for (const t of targets) {
      const context = await browser.newContext({
        viewport: { width: t.vp.width, height: t.vp.height },
        deviceScaleFactor: t.vp.deviceScaleFactor,
        isMobile: t.vp.isMobile,
        hasTouch: t.vp.hasTouch,
        colorScheme: t.theme
      });
      const page = await context.newPage();
      await seedBrowserState(page, { theme: t.theme, authenticated: t.flow.authenticated });

      const targetUrl = `${baseUrl}${t.flow.route}`;
      await page.goto(targetUrl, { waitUntil: 'networkidle', timeout: 30000 }).catch(() => {});

      // Seed realistic MYR demo dataset once Demo Mode page loads
      if (t.flow.authenticated) {
        await page.evaluate(async () => {
          if (window.FinWiseDemoDataset && typeof window.FinWiseDemoDataset.resetDemoData === 'function') {
            await window.FinWiseDemoDataset.resetDemoData({ skipCloud: true });
          }
          if (window.FinWiseTheme && typeof window.FinWiseTheme.setMode === 'function') {
            const desired = localStorage.getItem('finwise_theme_mode') || 'light';
            window.FinWiseTheme.setMode(desired, { animate: false });
          }
        });
        await page.reload({ waitUntil: 'networkidle', timeout: 30000 }).catch(() => {});
      } else {
        await page.evaluate(() => {
          if (window.FinWiseTheme && typeof window.FinWiseTheme.setMode === 'function') {
            const desired = localStorage.getItem('finwise_theme_mode') || 'light';
            window.FinWiseTheme.setMode(desired, { animate: false });
          }
        });
      }

      // Let Tailwind CDN & entrance animations settle cleanly
      await page.waitForTimeout(700);
      if (typeof t.flow.beforeCapture === 'function') {
        await t.flow.beforeCapture(page);
      }

      await page.screenshot({ path: t.outPath, fullPage: Boolean(t.flow.fullPage) });
      console.log(`[AIO-268] Captured docs/screenshots/${t.filename}`);
      await context.close();
    }
  } finally {
    await browser.close();
    if (localServer) {
      await new Promise((resolve) => localServer.server.close(resolve));
    }
  }

  console.log(`[AIO-268] Complete: ${targets.length} screenshots saved in docs/screenshots/`);
}

main().catch((err) => {
  console.error('[AIO-268] Screenshot capture failed:', err);
  process.exit(1);
});
