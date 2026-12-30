const path = require('node:path');

// Dibaca dari backend/.env, dari folder mana pun server dijalankan.
require('dotenv').config({
  path: path.join(__dirname, '..', '.env'),
  quiet: true,
});

module.exports = {
  port: Number(process.env.PORT) || 3000,
  jwtSecret: process.env.JWT_SECRET || '',
  db: {
    host: process.env.DB_HOST || '127.0.0.1',
    port: Number(process.env.DB_PORT) || 3306,
    user: process.env.DB_USER || 'root',
    password: process.env.DB_PASSWORD || '',
    database: process.env.DB_NAME || 'dompetkos',
  },
};
