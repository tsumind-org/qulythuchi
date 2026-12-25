// Kiểm bản build (ECOSYSTEM_IDENTITY.md mục 2.2 và 4): title đúng khuôn, og:site_name = TsuMIND, canonical,
// description 120-160 ký tự, KHÔNG script/CSS nội tuyến (CSP script-src/style-src 'self'), theme.js nạp chặn trước
// stylesheet, bộ chọn giao diện đúng hợp đồng, liên kết mở tab mới có rel đủ, không em-dash/en-dash, liên kết nội bộ không gãy.
import { existsSync, readdirSync, readFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const dist = join(dirname(fileURLToPath(import.meta.url)), '../dist');
const loi = [];
const lienKet = [];
function duyet(thuMuc) {
  for (const e of readdirSync(thuMuc, { withFileTypes: true })) {
    const p = join(thuMuc, e.name);
    if (e.isDirectory()) { if (p !== join(dist, 'app')) duyet(p); }
    else if (e.name.endsWith('.html')) kiemTra(p, readFileSync(p, 'utf8'));
  }
}
function kiemTra(tep, html) {
  const ten = tep.slice(dist.length);
  const title = html.match(/<title>([^<]*)<\/title>/)?.[1] ?? '';
  if (!/^(.+ - )?Quly Thu Chi \| TsuMIND$/.test(title)) loi.push(`${ten}: title sai khuôn: ${title}`);
  if (!html.includes('<meta property="og:site_name" content="TsuMIND">')) loi.push(`${ten}: thiếu og:site_name TsuMIND`);
  if (!/<link rel="canonical" href="https:\/\/qulythuchi\.tsumind\.com\//.test(html)) loi.push(`${ten}: thiếu canonical`);
  const mota = html.match(/<meta name="description" content="([^"]*)"/)?.[1] ?? '';
  const dai = [...mota.replace(/&[a-z#0-9]+;/g, 'x')].length;
  if (dai < 120 || dai > 160) loi.push(`${ten}: description ${dai} ký tự (cần 120-160)`);
  const scripts = [...html.matchAll(/<script\b([^>]*)>([\s\S]*?)<\/script[^>]*>/gi)];
  for (const [, attrs, body] of scripts) {
    // Khối dữ liệu JSON-LD không chạy mã (CSP script-src không áp) - cho phép khi thuộc tính DUY NHẤT là đúng
    // type="application/ld+json" (chặn `data-type=`, thêm src/on*), thân là đối tượng JSON hợp lệ và không chứa `<`
    // (JSON-LD do repo sinh phải thoát `<` thành \u003c - chặn `</script` / `<!--` thoát khỏi khối).
    if (/type=/i.test(attrs) && /ld\+json/i.test(attrs)) {
      if (!/^\s+type="application\/ld\+json"\s*$/.test(attrs)) { loi.push(`${ten}: JSON-LD có thuộc tính lạ: ${attrs}`); continue; }
      if (body.includes('<')) { loi.push(`${ten}: JSON-LD chứa ký tự < chưa thoát`); continue; }
      let duLieu;
      try { duLieu = JSON.parse(body); } catch { loi.push(`${ten}: JSON-LD hỏng`); continue; }
      if (duLieu === null || typeof duLieu !== 'object') loi.push(`${ten}: JSON-LD phải là đối tượng/mảng`);
      continue;
    }
    if (!/\bsrc="\//.test(attrs) || body.trim()) loi.push(`${ten}: script nội tuyến (CSP chặn): ${attrs}`);
  }
  const viTriTheme = html.indexOf('<script src="/theme.js">');
  const viTriCss = html.search(/<link[^>]*rel="stylesheet"/);
  if (viTriTheme < 0 || viTriTheme > html.indexOf('</head>') || (viTriCss >= 0 && viTriTheme > viTriCss)) loi.push(`${ten}: theme.js phải nằm trong <head>, trước stylesheet`);
  const luaChon = [...html.matchAll(/data-chon-giao-dien="([a-z]+)"/g)].map((m) => m[1]).join(',');
  if (luaChon !== 'light,dark,system') loi.push(`${ten}: bộ chọn giao diện cần light,dark,system: ${luaChon}`);
  if (html.indexOf('id="giao-dien"') < html.indexOf('<footer')) loi.push(`${ten}: bộ chọn giao diện phải ở chân trang`);
  if (!/<html lang="vi" data-theme="dark" data-product="qulythuchi">/.test(html)) loi.push(`${ten}: <html> cần data-theme="dark" + data-product="qulythuchi"`);
  if (/<style[\s>]/.test(html) || / style="/.test(html)) loi.push(`${ten}: có CSS nội tuyến (CSP chặn)`);
  for (const a of html.matchAll(/<a [^>]*target="_blank"[^>]*>/g)) {
    if (!a[0].includes('rel="noopener noreferrer"')) loi.push(`${ten}: thiếu rel noopener noreferrer`);
  }
  // Chỉ để đếm dấu gạch trong chữ hiển thị của HTML do chính repo sinh (không phải lọc an toàn): bỏ khối rồi bỏ thẻ,
  // lặp tới khi ổn định.
  let chu = html;
  for (let truoc = ''; truoc !== chu; ) {
    truoc = chu;
    chu = chu.replace(/<(pre|script|style)\b[\s\S]*?<\/\1[^>]*>/gi, ' ').replace(/<[^>]*>/g, ' ');
  }
  if (/[\u2013\u2014]/.test(chu)) loi.push(`${ten}: có em-dash/en-dash trong chữ hiển thị`);
  // Giải mã %2F, %3A trước khi so: địa chỉ có thể nằm trong tham số của trang khác.
  const giaiMa = html.replace(/%2F/gi, '/').replace(/%3A/gi, ':');
  if (/github(?:usercontent)?\.com\/tsumind-org|(?:href|content)="[^"]*\/\/(?:[\w-]+\.)?github(?:usercontent)?\.com/i.test(giaiMa)) loi.push(`${ten}: còn địa chỉ github.com (HD-0248)`);
  for (const m of html.matchAll(/(?:href|src)="(\/[^"#?]*)/g)) lienKet.push([ten, m[1]]);
}
duyet(dist);
const headers = readFileSync(join(dist, '_headers'), 'utf8');
if (!/\/app\/\*\n  ! Content-Security-Policy\n/.test(headers)) loi.push('_headers: /app/* phải gỡ CSP chung (app dùng CSP <meta> riêng)');
const csp = headers.match(/Content-Security-Policy:\s*(.+)/)?.[1] ?? '';
if (!/script-src 'self'(;| )/.test(csp)) loi.push(`_headers: CSP cần script-src 'self': ${csp}`);
if (/'unsafe-(inline|eval)'/.test(csp)) loi.push(`_headers: CSP không được có 'unsafe-inline'/'unsafe-eval'`);
for (const f of ['theme.js', 'favicon.ico', 'manifest.webmanifest', 'android-chrome-192x192.png', 'android-chrome-maskable-512x512.png', 'favicon-96x96.png', 'apple-touch-icon.png', 'og-image.png', '.well-known/security.txt']) {
  if (!existsSync(join(dist, f))) loi.push(`thiếu dist/${f}`);
}
// security.txt (RFC 9116, phiếu SEC2 E4): Contact đầu tiên là security@tsumind.com, Expires còn hạn và <= 1 năm, Policy trỏ /security/.
const stxt = readFileSync(join(dist, '.well-known/security.txt'), 'utf8');
if (stxt.match(/^Contact: (.+)$/m)?.[1] !== 'mailto:security@tsumind.com') loi.push('security.txt: Contact đầu tiên phải là mailto:security@tsumind.com');
const hetHan = Date.parse(stxt.match(/^Expires: (.+)$/m)?.[1] ?? '');
const conNgay = (hetHan - Date.now()) / 86_400_000;
if (!(conNgay > 0 && conNgay <= 366)) loi.push(`security.txt: Expires phải còn hạn và không quá 1 năm (còn ${Math.round(conNgay)} ngày)`);
if (!/^Policy: https:\/\/qulythuchi\.tsumind\.com\/security\/$/m.test(stxt)) loi.push('security.txt: Policy phải trỏ https://qulythuchi.tsumind.com/security/');
// /security/ phải là trang thật (SPA trả 200 cho mọi đường dẫn - kiểm nội dung, phiếu SEC2 mục 2).
const trangSec = existsSync(join(dist, 'security/index.html')) ? readFileSync(join(dist, 'security/index.html'), 'utf8') : '';
if (!trangSec.includes('Báo lỗ hổng') || !trangSec.includes('Kiểm chứng')) loi.push('security/index.html: thiếu mục Báo lỗ hổng hoặc bảng Kiểm chứng');
// Trang nhật ký phải có đúng bản đang cho tải (site.ts), để phát hành bản mới không quên ghi.
const banTai = readFileSync(join(dist, '../src/lib/site.ts'), 'utf8').match(/PHIEN_BAN = '([^']+)'/)?.[1];
const trangNhatKy = existsSync(join(dist, 'changelog/index.html')) ? readFileSync(join(dist, 'changelog/index.html'), 'utf8') : '';
if (!banTai || !trangNhatKy.includes(`id="v${banTai}"`)) loi.push(`changelog/index.html: thiếu bản đang cho tải ${banTai}`);
const DONG = ['/auth/', '/api/', '/app/']; // /app/ gom riêng (gom-app.mjs), có thể vắng khi CI chỉ kiểm site
// Tệp cài đi qua /tai/ (public/_redirects chuyển tiếp), không có tệp thật trong dist.
const coTai = readFileSync(join(dist, '_redirects'), 'utf8').split('\n').some((d) => d.startsWith('/tai/:the/:tep '));
if (!coTai) loi.push('_redirects: thiếu luật /tai/:the/:tep');
for (const [ten, duong] of lienKet) {
  if (DONG.some((d) => duong.startsWith(d))) continue;
  if (coTai && /^\/tai\/v[\d.]+(?:-[a-z]+\.\d+)?\/(?:qulythuchi_[\w.-]+|SHA256SUMS\.txt)$/.test(duong)) continue;
  const dich = join(dist, duong);
  if (!existsSync(dich) && !existsSync(join(dich, 'index.html'))) loi.push(`${ten}: liên kết gãy ${duong}`);
}
// Đường dẫn cũ phải chuyển 301 thẳng tới trang có thật (HD-0245).
{
  const cu = {'bao-mat': 'security', 'tai-ve': 'download', 'tinh-nang': 'features'};
  const rd = readFileSync(join(dist, '_redirects'), 'utf8').split('\n');
  for (const [a, b] of Object.entries(cu)) {
    for (const d of [`/${a}/ /${b}/ 301`, `/${a} /${b}/ 301`]) if (!rd.includes(d)) loi.push(`_redirects: thiếu dòng "${d}"`);
    if (!existsSync(join(dist, b, 'index.html'))) loi.push(`301 trỏ tới trang không có: /${b}/`);
    if (existsSync(join(dist, a, 'index.html'))) loi.push(`còn trang ở đường dẫn cũ: /${a}/`);
  }
}
if (loi.length) {
  console.error(`check-dist: ${loi.length} lỗi\n  ${loi.join('\n  ')}`);
  process.exit(1);
}
console.log('check-dist: đạt.');
