const express = require('express');

// Batas ukuran satu file cadangan.
const maxBytes = 5 * 1024 * 1024;

const text = (value) => (typeof value === 'string' ? value.trim() : '');

function nameError(name) {
  if (!name) return 'Nama cadangan wajib diisi';
  if (name.length > 100) return 'Nama cadangan maksimal 100 huruf';
  return null;
}

/** True kalau [data] adalah teks hasil ekspor DompetKos. */
function isDompetkosBackup(data) {
  if (typeof data !== 'string') return false;
  try {
    const root = JSON.parse(data);
    return (
      root?.app === 'dompetkos' &&
      root.version === 1 &&
      typeof root.tables === 'object' &&
      root.tables !== null
    );
  } catch {
    return false;
  }
}

/**
 * CRUD cadangan. Dipasang setelah requireAuth, dan setiap query dibatasi
 * req.userId supaya pengguna hanya menyentuh datanya sendiri.
 */
function backupsRouter({ db }) {
  const router = express.Router();
  // Lebih besar dari maxBytes karena tanda kutip di dalam `data` di-escape.
  router.use(express.json({ limit: '10mb' }));

  // Milik orang lain dibalas sama dengan yang tidak ada.
  const notFound = (res) =>
    res.status(404).json({ message: 'Cadangan tidak ditemukan' });

  router.param('id', (req, res, next, id) => {
    if (!/^[1-9]\d{0,9}$/.test(id)) return notFound(res);
    next();
  });

  router.post('/', async (req, res) => {
    const name = text(req.body?.name);
    const data = req.body?.data;
    const message = nameError(name);
    if (message) return res.status(400).json({ message });
    if (!isDompetkosBackup(data)) {
      return res.status(400).json({ message: 'Bukan cadangan DompetKos' });
    }
    if (Buffer.byteLength(data) > maxBytes) {
      return res.status(413).json({ message: 'Cadangan terlalu besar' });
    }

    const [result] = await db.query(
      'INSERT INTO backups (user_id, name, data) VALUES (?, ?, ?)',
      [req.userId, name, data],
    );
    res.status(201).json({ id: result.insertId, name });
  });

  // Tanpa isi data supaya daftarnya ringan. Terbaru lebih dulu.
  router.get('/', async (req, res) => {
    const [rows] = await db.query(
      'SELECT id, name, LENGTH(data) AS size, created_at AS createdAt ' +
        'FROM backups WHERE user_id = ? ORDER BY created_at DESC, id DESC',
      [req.userId],
    );
    res.json(rows);
  });

  router.get('/:id', async (req, res) => {
    const [rows] = await db.query(
      'SELECT id, name, data, created_at AS createdAt ' +
        'FROM backups WHERE id = ? AND user_id = ?',
      [req.params.id, req.userId],
    );
    if (rows.length === 0) return notFound(res);
    res.json(rows[0]);
  });

  router.put('/:id', async (req, res) => {
    const name = text(req.body?.name);
    const message = nameError(name);
    if (message) return res.status(400).json({ message });

    const [result] = await db.query(
      'UPDATE backups SET name = ? WHERE id = ? AND user_id = ?',
      [name, req.params.id, req.userId],
    );
    // affectedRows menghitung baris yang cocok, walau namanya tidak berubah.
    if (result.affectedRows === 0) return notFound(res);
    res.json({ id: Number(req.params.id), name });
  });

  router.delete('/:id', async (req, res) => {
    const [result] = await db.query(
      'DELETE FROM backups WHERE id = ? AND user_id = ?',
      [req.params.id, req.userId],
    );
    if (result.affectedRows === 0) return notFound(res);
    res.status(204).end();
  });

  return router;
}

module.exports = { backupsRouter };
