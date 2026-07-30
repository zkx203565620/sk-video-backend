// SK视频 - 数据库初始化脚本
// 在 Railway 上首次部署时自动创建数据库表结构
// 如果数据库不可用，静默失败，不阻塞启动

const mysql = require('mysql2/promise');
const fs = require('fs');
const path = require('path');

async function main() {
  const host = process.env.MYSQLHOST || '127.0.0.1';
  const port = parseInt(process.env.MYSQLPORT || '3306');
  const user = process.env.MYSQLUSER || 'root';
  const password = process.env.MYSQLPASSWORD || '';
  const database = process.env.MYSQLDATABASE || 'railway';

  console.log(`[init-db] 尝试连接数据库: ${host}:${port}/${database}`);

  let conn;
  try {
    conn = await mysql.createConnection({ 
      host, port, user, password, database,
      connectTimeout: 5000
    });
  } catch (e) {
    console.log(`[init-db] 数据库连接失败 (${e.message})，跳过初始化`);
    console.log('[init-db] 等MySQL服务准备好后，重新部署即可自动初始化');
    return;
  }

  try {
    // 检查是否已有表
    const [tables] = await conn.query('SHOW TABLES');
    if (tables.length > 0) {
      console.log(`[init-db] 数据库已有 ${tables.length} 个表，跳过初始化`);
      await conn.end();
      return;
    }

    console.log('[init-db] 数据库为空，开始初始化...');

    // 执行 install.sql
    const installSqlPath = path.join(__dirname, 'sql', 'install.sql');
    if (fs.existsSync(installSqlPath)) {
      const installSql = fs.readFileSync(installSqlPath, 'utf8');
      const installStatements = installSql
        .split(';')
        .map(s => s.trim())
        .filter(s => s.length > 0 && !s.startsWith('--'));

      let count = 0;
      for (const stmt of installStatements) {
        try {
          await conn.query(stmt);
          count++;
        } catch (e) {
          // 忽略重复创建等错误
        }
      }
      console.log(`[init-db] install.sql 执行完成 (${count} 条语句)`);
    } else {
      console.log('[init-db] install.sql 不存在，跳过');
    }

    // 执行 initdata.sql
    const initSqlPath = path.join(__dirname, 'sql', 'initdata.sql');
    if (fs.existsSync(initSqlPath)) {
      const initSql = fs.readFileSync(initSqlPath, 'utf8');
      const initStatements = initSql
        .split(';')
        .map(s => s.trim())
        .filter(s => s.length > 0 && !s.startsWith('--'));

      let count = 0;
      for (const stmt of initStatements) {
        try {
          await conn.query(stmt);
          count++;
        } catch (e) {
          // 忽略重复插入等错误
        }
      }
      console.log(`[init-db] initdata.sql 执行完成 (${count} 条语句)`);
    } else {
      console.log('[init-db] initdata.sql 不存在，跳过');
    }

    const [finalTables] = await conn.query('SHOW TABLES');
    console.log(`[init-db] 初始化完成，当前 ${finalTables.length} 个表`);
  } catch (e) {
    console.log(`[init-db] 初始化过程出错: ${e.message}`);
  }

  try {
    await conn.end();
  } catch (e) {
    // ignore
  }
}

main();