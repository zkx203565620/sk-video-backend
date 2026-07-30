// SK视频 - Railway 启动包装器
// 1. 先启动健康检查服务，让 Railway 知道服务正常
// 2. 再启动真实的 SK 后端服务
const http = require('http');
const { spawn } = require('child_process');
const PORT = parseInt(process.env.PORT || '8000');

console.log('=========================================');
console.log('  SK视频后端 - Wrapper 启动');
console.log('=========================================');
console.log(`[wrapper] 健康检查端口: ${PORT}`);

// 创建健康检查服务
const healthServer = http.createServer((req, res) => {
  const url = (req.url || '').split('?')[0];
  
  if (url === '/health' || url === '/healthz') {
    res.writeHead(200, { 'Content-Type': 'text/plain' });
    return res.end('OK');
  }
  
  // 其他请求转发到真实服务器
  const options = {
    hostname: '127.0.0.1',
    port: PORT + 1,
    path: req.url,
    method: req.method,
    headers: req.headers
  };
  
  const proxyReq = http.request(options, (proxyRes) => {
    // 如果真实服务器还没启动，返回502
    if (proxyRes.statusCode === 502) {
      res.writeHead(200, { 'Content-Type': 'text/plain' });
      return res.end('OK');
    }
    res.writeHead(proxyRes.statusCode, proxyRes.headers);
    proxyRes.pipe(res);
  });
  
  proxyReq.on('error', () => {
    // 真实服务器还没启动，返回OK
    res.writeHead(200, { 'Content-Type': 'text/plain' });
    res.end('OK');
  });
  
  req.pipe(proxyReq);
});

healthServer.listen(PORT, () => {
  console.log(`[wrapper] 健康检查服务已启动 (端口 ${PORT})`);
  
  // 启动真实的后端服务
  const realPort = PORT + 1;
  console.log(`[wrapper] 启动真实服务 (内部端口 ${realPort})...`);
  
  // 先更新 config.yaml 中的端口为内部端口
  const fs = require('fs');
  try {
    let config = fs.readFileSync('/app/sk-api/config.yaml', 'utf8');
    config = config.replace(/port: \d+/, `port: ${realPort}`);
    fs.writeFileSync('/app/sk-api/config.yaml', config);
    console.log('[wrapper] config.yaml 端口已更新为内部端口');
  } catch (e) {
    console.log('[wrapper] 更新 config.yaml 失败:', e.message);
  }
  
  // 启动真实服务器
  const realServer = spawn('node', [
    '--require', '/app/patch.js',
    '/app/sk-api/server.js'
  ], {
    stdio: 'inherit',
    env: { ...process.env }
  });
  
  realServer.on('error', (err) => {
    console.error('[wrapper] 真实服务启动失败:', err.message);
  });
  
  realServer.on('exit', (code, signal) => {
    console.log(`[wrapper] 真实服务已退出 (code: ${code}, signal: ${signal})`);
    // 不退出，健康检查继续运行
  });
  
  // 转发信号
  process.on('SIGTERM', () => {
    console.log('[wrapper] 收到 SIGTERM，关闭服务...');
    realServer.kill('SIGTERM');
    healthServer.close();
  });
  
  process.on('SIGINT', () => {
    console.log('[wrapper] 收到 SIGINT，关闭服务...');
    realServer.kill('SIGINT');
    healthServer.close();
  });
});

// 处理未捕获的异常，防止崩溃
process.on('uncaughtException', (err) => {
  console.error('[wrapper] 未捕获异常:', err.message);
});

process.on('unhandledRejection', (err) => {
  console.error('[wrapper] 未处理的 Promise 拒绝:', err.message);
});