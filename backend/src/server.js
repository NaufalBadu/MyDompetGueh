const { createApp } = require('./app');
const config = require('./config');
const db = require('./db');

createApp({ db }).listen(config.port, async (error) => {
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
