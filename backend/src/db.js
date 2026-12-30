const mysql = require('mysql2/promise');

const config = require('./config');

// Kumpulan koneksi yang dipakai bersama oleh semua permintaan.
module.exports = mysql.createPool({
  ...config.db,
  charset: 'utf8mb4',
  connectionLimit: 10,
});
