// preload: intercept /skapp/sk.txt and return backend base url
// Also handle Railway healthcheck
const http = require('http');
const SK_BASE = 'http://localhost:8000';
const origEmit = http.Server.prototype.emit;
http.Server.prototype.emit = function (event, ...args) {
  if (event === 'request') {
    try {
      const [req, res] = args;
      const u = (req.url || '').split('?')[0];
      
      // Handle Railway healthcheck
      if (u === '/' || u === '/health' || u === '/healthz') {
        res.writeHead(200, {
          'Content-Type': 'text/plain; charset=utf-8',
          'Access-Control-Allow-Origin': '*'
        });
        res.end('OK');
        return;
      }
      
      // Handle /skapp/sk.txt
      if (u === '/skapp/sk.txt' || u === '/skapp/sk.txt/') {
        res.writeHead(200, {
          'Content-Type': 'text/plain; charset=utf-8',
          'Access-Control-Allow-Origin': '*',
          'Cache-Control': 'no-cache'
        });
        res.end(SK_BASE);
        return;
      }
    } catch (e) { /* fallthrough */ }
  }
  return origEmit.apply(this, [event, ...args]);
};
console.log('[patch] /skapp/sk.txt -> ' + SK_BASE);
console.log('[patch] Healthcheck endpoints: / /health /healthz');