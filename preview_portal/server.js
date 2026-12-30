const http = require('http');
const fs = require('fs');
const path = require('path');

const PORT = process.env.PORT || 8080;
const PUBLIC_DIR = path.join(__dirname, 'public');

const MIME = {
  '.html': 'text/html; charset=utf-8',
  '.js': 'application/javascript; charset=utf-8',
  '.mjs': 'application/javascript; charset=utf-8',
  '.css': 'text/css; charset=utf-8',
  '.json': 'application/json; charset=utf-8',
  '.png': 'image/png',
  '.jpg': 'image/jpeg',
  '.svg': 'image/svg+xml',
  '.ico': 'image/x-icon',
  '.wasm': 'application/wasm',
  '.ttf': 'font/ttf',
  '.otf': 'font/otf',
  '.woff': 'font/woff',
  '.woff2': 'font/woff2',
};

const server = http.createServer((req, res) => {
  const rawUrl = (req.url || '/').split('?')[0];

  // Redirect /customer -> /customer/ etc. so relative Flutter assets resolve cleanly
  if (rawUrl === '/customer' || rawUrl === '/merchant' || rawUrl === '/admin') {
    res.writeHead(301, { Location: `${rawUrl}/` });
    res.end();
    return;
  }

  let rel = rawUrl === '/' ? 'index.html' : rawUrl.replace(/^\/+/, '');
  let filePath = path.join(PUBLIC_DIR, rel);

  if (!filePath.startsWith(PUBLIC_DIR)) {
    res.writeHead(403);
    res.end('Forbidden');
    return;
  }

  fs.stat(filePath, (err, stats) => {
    if (!err && stats.isDirectory()) {
      filePath = path.join(filePath, 'index.html');
    } else if (err || !stats.isFile()) {
      if (rawUrl.startsWith('/customer/')) {
        filePath = path.join(PUBLIC_DIR, 'customer', 'index.html');
      } else if (rawUrl.startsWith('/merchant/')) {
        filePath = path.join(PUBLIC_DIR, 'merchant', 'index.html');
      } else if (rawUrl.startsWith('/admin/')) {
        filePath = path.join(PUBLIC_DIR, 'admin', 'index.html');
      } else {
        filePath = path.join(PUBLIC_DIR, 'index.html');
      }
    }
    const ext = path.extname(filePath).toLowerCase();
    res.writeHead(200, { 'Content-Type': MIME[ext] || 'application/octet-stream' });
    fs.createReadStream(filePath).pipe(res);
  });
});

server.listen(PORT, '0.0.0.0', () => {
  console.log(`KU SHOP Ecosystem Preview listening on ${PORT}`);
});
