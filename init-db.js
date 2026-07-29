// SK视频 - 数据库初始化脚本
// 在 Railway 上首次部署时自动创建数据库表结构

const mysql = require('mysql2/promise');
const fs = require('fs');
const path = require('path');

async function main() {
  const host = process.env.MYSQLHOST || '127.0.0.1';
  const port = parseInt(process.env.MYSQLPORT || '3306');
  const user = process.env.MYSQLUSER || 'root';
  const password = process.env.MYSQLPASSWORD || '';
  const database = process.env.MYSQLDATABASE || 'railway';

  console.log(`[init-db] 连接数据库: ${host}:${port}/${database}`);

  try {
    const conn = await mysql.createConnection({ host, port, user, password, database });

    // 检查是否已有表
    const [tables] = await conn.query('SHOW TABLES');
    if (tables.length > 0) {
      console.log(`[init-db] 数据库已有 ${tables.length} 个表，跳过初始化`);
      await conn.end();
      return;
    }

    console.log('[init-db] 数据库为空，开始初始化...');

    // 执行 install.sql
    const installSql = fs.readFileSync(path.join(__dirname, 'sql', 'install.sql'), 'utf8');
    const installStatements = installSql
      .split(';')
      .map(s => s.trim())
      .filter(s => s.length > 0 && !s.startsWith('--'));

    for (const stmt of installStatements) {
      try {
        await conn.query(stmt);
      } catch (e) {
        console.log(`  [SKIP] ${e.message.substring(0, 60)}`);
      }
    }
    console.log('[init-db] install.sql 执行完成');

    // 执行 initdata.sql
    try {
      const initSql = fs.readFileSync(path.join(__dirname, 'sql', 'initdata.sql'), 'utf8');
      const initStatements = initSql
        .split(';')
        .map(s => s.trim())
        .filter(s => s.length > 0 && !s.startsWith('--'));

      for (const stmt of initStatements) {
        try {
          await conn.query(stmt);
        } catch (e) {
          console.log(`  [SKIP] ${e.message.substring(0, 60)}`);
        }
      }
      console.log('[init-db] initdata.sql 执行完成');
    } catch (e) {
      console.log('[init-db] initdata.sql 不存在或执行失败:', e.message);
    }

    const [finalTables] = await conn.query('SHOW TABLES');
    console.log(`[init-db] 初始化完成，当前 ${finalTables.length} 个表`);
    await conn.end();
  } catch (e) {
    console.error('[init-db] 错误:', e.message);
    process.exit(0); // 不阻塞启动流程
  }
}

main();