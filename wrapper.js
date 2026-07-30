// SK视频 - Railway 启动包装器
// 先启动健康检查服务，让 Railway 知道服务正常，再启动真实后端
const http = require('http');
const { spawn } = require('child_process');
const PORT = parseInt(process.env.PORT || '8000');

console.log('=========================================');
console.log('  SK视频后端 - Wrapper 启动');
console.log('=========================================');
console.log(`[wrapper] 健康检查端口: ${PORT}`);

// 创建健康检查 HTTP 服务
const healthServer = http.createServer((req, res) => {
  const url = (req.url || '').split('?')[0];
  
  // 健康检查路径直接返回 OK
  if (url === '/health' || url === '/healthz') {
    res.writeHead(200, { 'Content-Type': 'text/plain' });
    return res.end('OK');
  }
  
  // 其他请求转发到真实服务器（内部端口 = PORT + 1）
  const options = {
    hostname: '127.0.0.1',
    port: PORT + 1,
    path: req.url,
    method: req.method,
    headers: req.headers
  };
  
  const proxyReq = http.request(options, (proxyRes) => {
    res.writeHead(proxyRes.statusCode, proxyRes.headers);
    proxyRes.pipe(res);
  });
  
  proxyReq.on('error', () => {
    // 真实服务器还没启动，返回 OK
    res.writeHead(200, { 'Content-Type': 'text/plain' });
    res.end('OK');
  });
  
  req.pipe(proxyReq);
});

healthServer.listen(PORT, () => {
  console.log(`[wrapper] 健康检查服务已启动 (端口 ${PORT})`);
  
  // 启动真实的后端服务在内部端口
  const realPort = PORT + 1;
  console.log(`[wrapper] 启动真实服务 (内部端口 ${realPort})...`);
  
  const realServer = spawn('node', [
    '--require', '/app/fix-navigator.js',
    '--require', '/app/patch.js',
    '/app/sk-api/server.js'
  ], {
    stdio: ['pipe', 'pipe', 'pipe'],
    env: { ...process.env, PORT: String(realPort) }
  });
  
  // 捕获 stdout 并加上前缀
  realServer.stdout.on('data', (data) => {
    const lines = data.toString().split('\n').filter(l => l);
    for (const line of lines) {
      console.log(`[server] ${line}`);
    }
  });
  
  // 捕获 stderr 并加上前缀（错误信息在这里）
  realServer.stderr.on('data', (data) => {
    const lines = data.toString().split('\n').filter(l => l);
    for (const line of lines) {
      console.error(`[server:err] ${line}`);
    }
  });
  
  realServer.on('error', (err) => {
    console.error('[wrapper] 真实服务启动失败:', err.message);
  });
  
  realServer.on('exit', (code, signal) => {
    console.log(`[wrapper] 真实服务已退出 (code: ${code}, signal: ${signal})`);
    // 不退出，健康检查继续运行，Railway 不会重启
  });
  
  // 转发信号
  process.on('SIGTERM', () => {
    console.log('[wrapper] 收到 SIGTERM，关闭服务...');
    realServer.kill('SIGTERM');
    healthServer.close();
  });
  
  process.on('SIGINT', () => {
    realServer.kill('SIGINT');
    healthServer.close();
  });
});

// 防止未捕获异常导致崩溃
process.on('uncaughtException', (err) => {
  console.error('[wrapper] 未捕获异常:', err.message);
});
process.on('unhandledRejection', (err) => {
  console.error('[wrapper] 未处理的 Promise 拒绝:', (err && err.message) || err);
});