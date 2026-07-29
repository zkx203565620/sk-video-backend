// preload: intercept /skapp/sk.txt and return backend base url
const http = require('http');
const SK_BASE = 'http://124.174.1.45:8000';
const origEmit = http.Server.prototype.emit;
http.Server.prototype.emit = function (event, ...args) {
  if (event === 'request') {
    try {
      const [req, res] = args;
      const u = (req.url || '').split('?')[0];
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
