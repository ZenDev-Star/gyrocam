const http = require('http'), fs = require('fs'), path = require('path');
const { WebSocketServer } = require('ws');
const rooms = {};
const room = c => rooms[c] || (rooms[c] = { state: null, t: 0 });

const server = http.createServer((req, res) => {
  if (req.method === 'POST' && req.url === '/poll') {   // Roblox asks for phone input
    let body = '';
    req.on('data', d => { body += d; if (body.length > 4000) req.destroy(); });
    req.on('end', () => {
      let codes = [];
      try { codes = JSON.parse(body).codes || []; } catch {}
      const out = {};
      for (const c of codes) {
        const r = rooms[c];
        if (r && r.state && Date.now() - r.t < 1000) out[c] = r.state;
      }
      res.end(JSON.stringify(out));
    });
    return;
  }
  const file = req.url.startsWith('/host') ? 'host.html' : 'phone.html';
  res.setHeader('Content-Type', 'text/html; charset=utf-8');
  fs.createReadStream(path.join(__dirname, 'public', file)).pipe(res);
});

new WebSocketServer({ server }).on('connection', ws => {
  let code, role;
  ws.on('message', raw => {
    let m; try { m = JSON.parse(raw); } catch { return; }
    if (m.join) { code = String(m.join); role = m.role; room(code)[role] = ws; }
    if (!code) return;
    const r = room(code);
    if (m.state) { r.state = m.state; r.t = Date.now(); return; }
    const other = role === 'phone' ? r.host : r.phone;   // video signalling
    if (other && other.readyState === 1) other.send(JSON.stringify(m));
  });
});
server.listen(process.env.PORT || 3000);
