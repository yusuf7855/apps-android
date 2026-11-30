#!/usr/bin/env node
// Store screenshots for every app: demo web build → raw phone screenshots
// (Playwright) → framed marketing images with a caption, for the App Store
// and Google Play.
//
//   node tools/store_shots/shoot.cjs                 # all apps, tr + en
//   node tools/store_shots/shoot.cjs habit --locales tr --skip-build
//
// Output (git-ignored): build/store_shots/<app>/<locale>/<size>/NN.png, a
// contact sheet <app>/<locale>/overview.png, the Play feature graphic
// <app>/<locale>/play_feature_1024x500.png and <app>/play_icon_512.png.
//   appstore = 1290×2796 (iPhone 6.9"/6.7")   play = 1080×2160 (Play, ≤ 2:1)
'use strict';

const { chromium } = require('playwright');
const { execFileSync } = require('child_process');
const fs = require('fs');
const http = require('http');
const path = require('path');
const zlib = require('zlib');

const ROOT = path.resolve(__dirname, '../..');
const SPEC = JSON.parse(fs.readFileSync(path.join(__dirname, 'shots.json'), 'utf8'));
const PHONE = { width: 390, height: 844 }; // logical phone viewport
const SIZES = [
  { name: 'appstore', w: 1290, h: 2796 },
  { name: 'play', w: 1080, h: 2160 },
];
const BROWSER_LOCALE = { tr: 'tr-TR', en: 'en-US', de: 'de-DE', es: 'es-ES', fr: 'fr-FR', pt: 'pt-BR', id: 'id-ID' };

function parseArgs(argv) {
  const opts = { apps: [], locales: ['tr', 'en'], skipBuild: false, out: path.join(ROOT, 'build/store_shots') };
  for (let i = 0; i < argv.length; i++) {
    const a = argv[i];
    if (a === '--skip-build') opts.skipBuild = true;
    else if (a === '--locales') opts.locales = argv[++i].split(',');
    else if (a === '--out') opts.out = path.resolve(argv[++i]);
    else opts.apps.push(a);
  }
  if (opts.apps.length === 0) opts.apps = Object.keys(SPEC).filter((k) => !k.startsWith('_'));
  return opts;
}

// A shot may carry extra dart-defines (`"defines": {"DEMO_NOW": "…"}`, e.g.
// a fixed date for Ramadan screens): each distinct set gets its own build,
// in build/web (none) or build/web_<n>.
function defineGroups(app) {
  const groups = new Map();
  SPEC[app].shots.forEach((s, i) => {
    const key = JSON.stringify(s.defines || {});
    if (!groups.has(key)) groups.set(key, { defines: s.defines || {}, shots: new Set(), dir: '' });
    groups.get(key).shots.add(i);
  });
  [...groups.values()].forEach((g, n) => {
    g.dir = Object.keys(g.defines).length === 0 ? 'build/web' : `build/web_${n}`;
  });
  return [...groups.values()];
}

function buildWeb(app, defines = {}, out = 'build/web') {
  console.log(`[${app}] flutter build web (demo data, offline) ${JSON.stringify(defines)}…`);
  execFileSync(
    'flutter',
    // DEMO_PREMIUM: screenshots show the full app (premium features unlocked).
    ['build', 'web', '--release', '--no-web-resources-cdn', '--dart-define=DEMO_DATA=true',
      '--dart-define=DEMO_PREMIUM=true', '--dart-define=API_BASE_URL=none',
      ...Object.entries(defines).map(([k, v]) => `--dart-define=${k}=${v}`), '-o', out],
    { cwd: path.join(ROOT, 'apps', app), stdio: ['ignore', 'ignore', 'inherit'] },
  );
}

const MIME = { '.html': 'text/html', '.js': 'text/javascript', '.mjs': 'text/javascript', '.json': 'application/json', '.wasm': 'application/wasm', '.png': 'image/png', '.webp': 'image/webp', '.ttf': 'font/ttf', '.otf': 'font/otf', '.css': 'text/css', '.svg': 'image/svg+xml', '.wav': 'audio/wav', '.mp3': 'audio/mpeg' };

function serve(dir) {
  const server = http.createServer((req, res) => {
    let p = decodeURIComponent(req.url.split('?')[0]);
    if (p.endsWith('/')) p += 'index.html';
    const file = path.join(dir, p);
    if (!file.startsWith(dir) || !fs.existsSync(file)) {
      res.writeHead(404);
      return res.end();
    }
    res.writeHead(200, { 'content-type': MIME[path.extname(file)] || 'application/octet-stream' });
    fs.createReadStream(file).pipe(res);
  });
  return new Promise((resolve) => server.listen(0, '127.0.0.1', () => resolve(server)));
}

const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

async function rawShots(browser, base, app, locale, only = null, out = null) {
  const all = SPEC[app].shots;
  // Shots outside [only] (another build's) are skipped like nulls.
  const shots = all.map((s, i) => (only && !only.has(i) ? null : s));
  out = out || new Array(all.length);
  for (const theme of [...new Set(shots.filter(Boolean).map((s) => s.theme))]) {
    // One app session per theme: navigating by hash keeps it a single
    // session, so no launch paywall or rating prompt gets in the way.
    const ctx = await browser.newContext({
      viewport: PHONE,
      deviceScaleFactor: 3,
      locale: BROWSER_LOCALE[locale] || locale,
      colorScheme: theme,
      hasTouch: true,
      isMobile: true,
    });
    const page = await ctx.newPage();
    page.on('pageerror', (e) => console.warn(`[${app}/${locale}] page error: ${e.message}`));
    await page.goto(`${base}/#/`);
    await page.waitForSelector('flutter-view, flt-glass-pane', { timeout: 60000 });
    await sleep(7000); // demo seeding + fonts + first frames
    // Shots that click (open sheets, flip cards…) go last in their session;
    // `fresh` ones get a session of their own (opened straight at the route).
    const order = shots
      .map((_, i) => i)
      .filter((i) => shots[i] && shots[i].theme === theme && !shots[i].fresh)
      .sort((a, b) => Number(!!shots[a].clicks) - Number(!!shots[b].clicks));
    for (const i of order) {
      const s = shots[i];
      await page.evaluate((r) => {
        location.hash = '#' + r;
      }, s.route);
      await sleep(s.wait || 3500);
      for (const [x, y] of s.clicks || []) {
        // Mouse clicks (Flutter web ignores synthetic touch taps here).
        await page.mouse.click(x, y, { delay: 90 });
        await sleep(s.clickGap || 450);
      }
      if (s.scroll) {
        // Flutter web scrolls on wheel events over the scrollable; small
        // steps, as a single huge delta is clamped.
        await page.mouse.move(PHONE.width / 2, PHONE.height * 0.3);
        for (let left = s.scroll; left > 0; left -= 200) {
          await page.mouse.wheel(0, Math.min(200, left));
          await sleep(120);
        }
        await sleep(1500);
      }
      out[i] = await page.screenshot();
      if (s.clicks) {
        await page.keyboard.press('Escape'); // close a sheet/dialog it opened
        await sleep(800);
      }
    }
    await ctx.close();
  }
  for (let i = 0; i < shots.length; i++) {
    const s = shots[i];
    if (!s || !s.fresh) continue;
    const ctx = await browser.newContext({
      viewport: PHONE,
      deviceScaleFactor: 3,
      locale: BROWSER_LOCALE[locale] || locale,
      colorScheme: s.theme,
      hasTouch: true,
      isMobile: true,
    });
    const page = await ctx.newPage();
    // `verify: [x, y]` names a point that must turn light once the clicks
    // worked (e.g. a card face); otherwise reload and try again.
    for (let attempt = 1; attempt <= 10; attempt++) {
      await page.goto(`${base}/#${s.route}`);
      if (attempt > 1) await page.reload();
      await page.waitForSelector('flutter-view, flt-glass-pane', { timeout: 60000 });
      await sleep(s.wait || 8000);
      for (const [x, y] of s.clicks || []) {
        await page.mouse.click(x, y, { delay: 90 });
        await sleep(s.clickGap || 450);
      }
      if (!s.verify || lightness(await pixelAt(page, ...s.verify)) > 0.75) break;
      console.warn(`[${app}/${locale}] shot ${i + 1}: clicks did not take, retrying (${attempt})`);
    }
    out[i] = await page.screenshot();
    await ctx.close();
  }
  return out;
}


// Colour of one CSS pixel of the page: a 1×1 PNG clip, decoded by hand
// (for a single pixel every PNG row filter leaves the bytes unchanged).
async function pixelAt(page, x, y) {
  const png = await page.screenshot({ clip: { x, y, width: 1, height: 1 }, scale: 'css' });
  const chunks = [];
  let colorType = 6;
  for (let o = 8; o < png.length; ) {
    const len = png.readUInt32BE(o);
    const type = png.toString('ascii', o + 4, o + 8);
    const data = png.subarray(o + 8, o + 8 + len);
    if (type === 'IHDR') colorType = data[9];
    if (type === 'IDAT') chunks.push(data);
    o += 12 + len;
  }
  const raw = zlib.inflateSync(Buffer.concat(chunks));
  return [raw[1], raw[2], raw[3], colorType === 6 ? raw[4] : 255];
}
const lightness = ([r, g, b]) => (0.2126 * r + 0.7152 * g + 0.0722 * b) / 255;

// The captured page has no status bar or home indicator, so content runs
// into the frame's rounded corners. Add both (iPhone-style, 9:41) in colours
// sampled from the screenshot's own top and bottom rows.
const STATUS_PT = 50; // status bar height in phone points
const HOME_PT = 34; // home indicator strip

function statusBar(s) {
  const px = (v) => Math.round(v * s);
  return `<div class="sb" style="height:${px(STATUS_PT)}px">
<span class="clock" style="left:${px(34)}px;top:${px(17)}px;font-size:${px(16.5)}px">9:41</span>
<span class="island" style="width:${px(122)}px;height:${px(35)}px;top:${px(11)}px;border-radius:${px(18)}px"></span>
<svg class="icons" style="right:${px(26)}px;top:${px(19)}px;height:${px(12)}px" viewBox="0 0 74 12" fill="currentColor">
  <rect x="0" y="8" width="3" height="4" rx="1"/><rect x="5" y="5.5" width="3" height="6.5" rx="1"/>
  <rect x="10" y="3" width="3" height="9" rx="1"/><rect x="15" y="0" width="3" height="12" rx="1"/>
  <path d="M30.5 2.2a12 12 0 0 1 16 0l-1.6 1.7a9.6 9.6 0 0 0-12.8 0zM33.2 5a8 8 0 0 1 10.6 0l-1.7 1.7a5.6 5.6 0 0 0-7.2 0zM36 7.8a4 4 0 0 1 5 0L38.5 10.4z"/>
  <rect x="49.5" y="0.5" width="21" height="11" rx="3.2" fill="none" stroke="currentColor" stroke-opacity=".45"/>
  <rect x="51.5" y="2.5" width="17" height="7" rx="1.8"/><rect x="71.5" y="4" width="1.8" height="4" rx="0.9" fill-opacity=".45"/>
</svg></div>`;
}

function frameHtml({ raw, caption, colors, fontB64, w, h, captionColor, captionScale = 1 }) {
  const screenRatio = (PHONE.height + STATUS_PT + HOME_PT) / PHONE.width;
  const capTop = Math.round(0.06 * h);
  const capH = Math.round(0.19 * h);
  const fontSize = Math.round(0.066 * w * captionScale);
  const bezel = Math.round(0.017 * w);
  const bottom = Math.round(0.035 * h);
  let screenH = h - capTop - capH - bottom - 2 * bezel;
  let imgW = Math.round(screenH / screenRatio);
  const maxW = Math.round(0.76 * w) - 2 * bezel;
  if (imgW > maxW) imgW = maxW;
  const s = imgW / PHONE.width;
  const imgH = Math.round(PHONE.height * s);
  screenH = imgH + Math.round(STATUS_PT * s) + Math.round(HOME_PT * s);
  const phoneW = imgW + 2 * bezel;
  const phoneTop = capTop + capH;
  const [c1, c2] = colors;
  return `<!doctype html><html><head><meta charset="utf-8"><style>
@font-face{font-family:Cap;src:url(data:font/ttf;base64,${fontB64});font-weight:800}
:root{--top:#fff;--bot:#fff;--topfg:#111;--botfg:#111}
html,body{margin:0;width:${w}px;height:${h}px;overflow:hidden}
body{position:relative;font-family:Cap,'Noto Color Emoji',sans-serif;
  background:radial-gradient(circle at 15% 8%,rgba(255,255,255,.28),transparent 38%),
             radial-gradient(circle at 90% 85%,rgba(255,255,255,.18),transparent 35%),
             linear-gradient(160deg,${c1},${c2})}
.cap{position:absolute;left:${Math.round(0.07 * w)}px;right:${Math.round(0.07 * w)}px;top:${capTop}px;height:${capH}px;
  display:flex;align-items:center;justify-content:center;text-align:center;text-wrap:balance;color:${captionColor || '#fff'};font-weight:800;
  font-size:${fontSize}px;line-height:1.12;letter-spacing:-0.01em;text-shadow:${captionColor ? `0 0 ${Math.round(w * 0.02)}px rgba(255,255,255,.55)` : `0 ${Math.round(w * 0.004)}px ${Math.round(w * 0.02)}px rgba(0,0,0,.22)`}}
.phone{position:absolute;top:${phoneTop}px;left:${Math.round((w - phoneW) / 2)}px;width:${imgW}px;padding:${bezel}px;
  border-radius:${Math.round(phoneW * 0.12)}px;background:#0B0B12;
  box-shadow:0 ${Math.round(w * 0.04)}px ${Math.round(w * 0.09)}px rgba(0,0,0,.35),inset 0 0 0 ${Math.max(2, Math.round(w * 0.003))}px #2E2E3A}
.screen{width:${imgW}px;height:${screenH}px;overflow:hidden;border-radius:${Math.round(phoneW * 0.1)}px;background:var(--bot)}
.screen img{display:block;width:${imgW}px;height:${imgH}px}
.sb{position:relative;background:var(--top);color:var(--topfg)}
.clock{position:absolute;font:600 1px -apple-system,'Helvetica Neue',Arial,sans-serif;font-size:inherit;letter-spacing:-0.01em}
.island{position:absolute;left:50%;transform:translateX(-50%);background:#000}
.icons{position:absolute;width:auto}
.hi{position:relative;height:${Math.round(HOME_PT * s)}px;background:var(--bot)}
.hi span{position:absolute;left:50%;transform:translateX(-50%);bottom:${Math.round(8 * s)}px;width:${Math.round(134 * s)}px;
  height:${Math.max(3, Math.round(5 * s))}px;border-radius:99px;background:var(--botfg);opacity:.85}
</style></head><body><div class="cap">${caption}</div>
<div class="phone"><div class="screen">${statusBar(s)}<img src="data:image/png;base64,${raw.toString('base64')}"><div class="hi"><span></span></div></div></div>
<script>
(async () => {
  const img = document.querySelector('.screen img');
  await img.decode();
  const c = document.createElement('canvas');
  c.width = img.naturalWidth; c.height = img.naturalHeight;
  const g = c.getContext('2d');
  g.drawImage(img, 0, 0);
  const avg = (y) => {
    const xs = [0.04, 0.5, 0.96].map((f) => g.getImageData(Math.round(c.width * f), y, 1, 1).data);
    return [0, 1, 2].map((i) => Math.round(xs.reduce((s, p) => s + p[i], 0) / xs.length));
  };
  const top = avg(1), bot = avg(c.height - 2);
  const lum = (p) => (0.2126 * p[0] + 0.7152 * p[1] + 0.0722 * p[2]) / 255;
  const r = document.documentElement.style;
  r.setProperty('--top', \`rgb(\${top.join(',')})\`);
  r.setProperty('--bot', \`rgb(\${bot.join(',')})\`);
  r.setProperty('--topfg', lum(top) > 0.55 ? '#111' : '#fff');
  r.setProperty('--botfg', lum(bot) > 0.55 ? '#111' : '#fff');
  window.__ready = true;
})();
</script></body></html>`;
}

// Google Play feature graphic (1024×500): icon, name, tagline and a tilted
// phone with the first screenshot.
function featureHtml({ raw, icon, name, tagline, colors, fontB64, textColor }) {
  const [c1, c2] = colors;
  const color = textColor || '#fff';
  return `<!doctype html><html><head><meta charset="utf-8"><style>
@font-face{font-family:Cap;src:url(data:font/ttf;base64,${fontB64});font-weight:800}
html,body{margin:0;width:1024px;height:500px;overflow:hidden}
body{position:relative;font-family:Cap,'Noto Color Emoji',sans-serif;
  background:radial-gradient(circle at 12% 15%,rgba(255,255,255,.3),transparent 40%),linear-gradient(120deg,${c1},${c2})}
.icon{position:absolute;left:64px;top:92px;width:132px;height:132px;border-radius:30px;
  box-shadow:0 14px 34px rgba(0,0,0,.25)}
.name{position:absolute;left:64px;top:250px;width:520px;color:${color};font-weight:800;font-size:76px;
  line-height:1;letter-spacing:-0.02em}
.tag{position:absolute;left:66px;top:344px;width:500px;color:${color};opacity:.92;font-weight:800;
  font-size:30px;line-height:1.2;text-wrap:balance}
.phone{position:absolute;left:676px;top:42px;width:226px;padding:9px;border-radius:38px;background:#0B0B12;
  transform:rotate(-7deg);box-shadow:0 24px 60px rgba(0,0,0,.35),inset 0 0 0 2px #2E2E3A}
.phone img{display:block;width:226px;border-radius:30px}
</style></head><body>
<img class="icon" src="data:image/png;base64,${icon.toString('base64')}">
<div class="name">${name}</div><div class="tag">${tagline}</div>
<div class="phone"><img src="data:image/png;base64,${raw.toString('base64')}"></div></body></html>`;
}

async function compose(browser, app, locale, raws, outDir) {
  const spec = SPEC[app];
  const colors = JSON.parse(fs.readFileSync(path.join(ROOT, 'apps', app, 'factory.json'), 'utf8')).icon.colors;
  const fontB64 = fs.readFileSync(path.join(ROOT, spec.font)).toString('base64');
  const files = [];
  for (const size of SIZES) {
    const ctx = await browser.newContext({ viewport: { width: size.w, height: size.h }, deviceScaleFactor: 1 });
    const page = await ctx.newPage();
    const dir = path.join(outDir, app, locale, size.name);
    fs.mkdirSync(dir, { recursive: true });
    for (let i = 0; i < raws.length; i++) {
      if (!raws[i]) continue;
      const caption = spec.shots[i].caption[locale] || spec.shots[i].caption.en;
      await page.setContent(
        frameHtml({ raw: raws[i], caption, colors, fontB64, w: size.w, h: size.h, captionColor: spec.captionColor, captionScale: spec.captionScale }),
      );
      await page.evaluate(() => document.fonts.ready);
      await page.waitForFunction(() => window.__ready === true, null, { timeout: 15000 });
      await sleep(150);
      const file = path.join(dir, `${String(i + 1).padStart(2, '0')}.png`);
      await page.screenshot({ path: file });
      if (size.name === 'appstore') files.push(file);
    }
    await ctx.close();
  }
  // Contact sheet for a quick look.
  const thumbs = files.map((f) => `<img src="data:image/png;base64,${fs.readFileSync(f).toString('base64')}">`).join('');
  const ctx = await browser.newContext({ viewport: { width: 280 * files.length + 40, height: 650 } });
  const page = await ctx.newPage();
  await page.setContent(`<body style="margin:0;padding:20px;background:#111;display:flex;gap:20px">
    <style>img{width:260px;height:${Math.round((260 * 2796) / 1290)}px;border-radius:14px}</style>${thumbs}</body>`);
  await page.screenshot({ path: path.join(outDir, app, locale, 'overview.png') });
  await ctx.close();

  // Play feature graphic and 512×512 icon.
  const factory = JSON.parse(fs.readFileSync(path.join(ROOT, 'apps', app, 'factory.json'), 'utf8'));
  const seed = JSON.parse(fs.readFileSync(path.join(ROOT, 'backend/seed/apps.json'), 'utf8')).find((a) => a.id === app);
  const icon = fs.readFileSync(path.join(ROOT, 'apps', app, 'assets/branding/icon.png'));
  const first = raws.find(Boolean);
  const fctx = await browser.newContext({ viewport: { width: 1024, height: 500 } });
  const fpage = await fctx.newPage();
  await fpage.setContent(
    featureHtml({
      raw: first,
      icon,
      name: factory.displayName[locale] || factory.displayName.en,
      tagline: (seed && (seed.tagline[locale] || seed.tagline.en)) || '',
      colors,
      fontB64,
      textColor: spec.captionColor,
    }),
  );
  await fpage.evaluate(() => document.fonts.ready);
  await sleep(150);
  await fpage.screenshot({ path: path.join(outDir, app, locale, 'play_feature_1024x500.png') });
  await fpage.setViewportSize({ width: 512, height: 512 });
  await fpage.setContent(`<body style="margin:0"><img style="width:512px;height:512px;display:block"
    src="data:image/png;base64,${icon.toString('base64')}"></body>`);
  await fpage.screenshot({ path: path.join(outDir, app, 'play_icon_512.png') });
  await fctx.close();
}

(async () => {
  const opts = parseArgs(process.argv.slice(2));
  const browser = await chromium.launch();
  try {
    for (const app of opts.apps) {
      if (!SPEC[app]) throw new Error(`unknown app ${app}`);
      const groups = defineGroups(app);
      const servers = [];
      for (const g of groups) {
        if (!opts.skipBuild) buildWeb(app, g.defines, g.dir);
        const server = await serve(path.join(ROOT, 'apps', app, g.dir));
        servers.push([g, server, `http://127.0.0.1:${server.address().port}`]);
      }
      for (const locale of opts.locales) {
        console.log(`[${app}/${locale}] capturing…`);
        const raws = new Array(SPEC[app].shots.length);
        for (const [g, , base] of servers) {
          await rawShots(browser, base, app, locale, groups.length > 1 ? g.shots : null, raws);
        }
        await compose(browser, app, locale, raws, opts.out);
        console.log(`[${app}/${locale}] done → ${path.join(opts.out, app, locale)}`);
      }
      for (const [, server] of servers) server.close();
    }
  } finally {
    await browser.close();
  }
})().catch((e) => {
  console.error(e);
  process.exit(1);
});
