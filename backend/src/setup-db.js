// Membuat database dan tabel dari schema.sql.
const fs = require('node:fs/promises');
const path = require('node:path');
const mysql = require('mysql2/promise');

const config = require('./config');

async function main() {
  const { database, ...server } = config.db;
  const connection = await mysql.createConnection({
    ...server,
    multipleStatements: true,
  });
  try {
    const name = mysql.escapeId(database);
    await connection.query(
      `CREATE DATABASE IF NOT EXISTS ${name} CHARACTER SET utf8mb4`,
    );
    await connection.query(`USE ${name}`);
    const schema = path.join(__dirname, '..', 'schema.sql');
    await connection.query(await fs.readFile(schema, 'utf8'));
    console.log(`Database ${database} siap`);
  } finally {
    await connection.end();
  }
}

main().catch((error) => {
  console.error('Gagal menyiapkan database:', error.code || error.message);
  process.exit(1);
});
