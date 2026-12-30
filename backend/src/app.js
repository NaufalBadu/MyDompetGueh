const express = require('express');

const { requireAuth } = require('./middleware/auth');
const { authRouter } = require('./routes/auth');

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
  // Semua alamat cadangan wajib login. Isinya menyusul di tahap 35.
  app.use('/api/backups', requireAuth(jwtSecret));

  app.use((req, res) => {
    res.status(404).json({ message: 'Alamat tidak ditemukan' });
  });

  // Rincian error hanya dicatat di server, tidak dikirim ke pengguna.
  app.use((error, req, res, next) => {
    console.error(error);
    if (res.headersSent) return next(error);
    const status = error.status || 500;
    res.status(status).json({
      message: status < 500 ? 'Permintaan tidak valid' : 'Kesalahan server',
    });
  });

  return app;
}

module.exports = { createApp };
