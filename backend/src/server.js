const { createApp } = require('./app');
const config = require('./config');
const db = require('./db');

if (config.jwtSecret.length < 32) {
  console.error(
    'JWT_SECRET belum diisi (minimal 32 huruf). Jalankan: npm run secret',
  );
  process.exit(1);
}

createApp({ db, jwtSecret: config.jwtSecret }).listen(config.port, async (error) => {
  if (error) {
    console.error('Server gagal jalan:', error.message);
    process.exit(1);
  }
  console.log(`Server jalan di http://localhost:${config.port}`);
  try {
    await db.query('SELECT 1');
    console.log(`Tersambung ke database ${config.db.database}`);
  } catch (e) {
    console.error(
      'Belum tersambung ke database:',
      e.code || e.message,
      '- cek MySQL dan file .env, lalu jalankan npm run db:setup',
    );
  }
});
