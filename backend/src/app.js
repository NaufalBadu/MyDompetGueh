const express = require('express');

const { requireAuth } = require('./middleware/auth');
const { authRouter } = require('./routes/auth');
const { backupsRouter } = require('./routes/backups');

/**
 * Aplikasi Express tanpa membuka port. [db] diberikan dari luar supaya bisa
 * diganti saat testing.
 */
function createApp({ db, jwtSecret }) {
  const app = express();
  app.disable('x-powered-by');

  app.get('/api/health', async (req, res) => {
    try {
      await db.query('SELECT 1');
      res.json({ status: 'ok', database: 'connected' });
    } catch (error) {
      console.error('Database tidak tersambung:', error.code || error.message);
      res.status(503).json({ status: 'error', database: 'disconnected' });
    }
  });

  app.use('/api/auth', authRouter({ db, jwtSecret }));
  // Token diperiksa dulu, baru isi permintaan dibaca.
  app.use('/api/backups', requireAuth(jwtSecret), backupsRouter({ db }));

  app.use((req, res) => {
    res.status(404).json({ message: 'Alamat tidak ditemukan' });
  });

  // Rincian error hanya dicatat di server, tidak dikirim ke pengguna.
  app.use((error, req, res, next) => {
    console.error(error);
    if (res.headersSent) return next(error);
    // MySQL menolak data yang melebihi max_allowed_packet.
    const tooLarge =
      error.status === 413 || error.code === 'ER_NET_PACKET_TOO_LARGE';
    const status = tooLarge ? 413 : error.status || 500;
    let message = status < 500 ? 'Permintaan tidak valid' : 'Kesalahan server';
    if (tooLarge) message = 'Cadangan terlalu besar';
    res.status(status).json({ message });
  });

  return app;
}

module.exports = { createApp };
