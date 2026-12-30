const bcrypt = require('bcryptjs');
const express = require('express');
const { rateLimit } = require('express-rate-limit');
const jwt = require('jsonwebtoken');

const rounds = 12;

// Dibandingkan saat email tidak terdaftar, supaya lama balasannya sama.
const dummyHash = bcrypt.hashSync('tidak-dipakai', rounds);

const text = (value) => (typeof value === 'string' ? value.trim() : '');

const readEmail = (value) => text(value).toLowerCase();

/** Pesan kesalahan isian daftar, atau null kalau semua benar. */
function registerError({ name, email, password }) {
  if (!name) return 'Nama wajib diisi';
  if (name.length > 30) return 'Nama maksimal 30 huruf';
  if (email.length > 190 || !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) {
    return 'Email tidak valid';
  }
  if (password.length < 8) return 'Kata sandi minimal 8 karakter';
  // bcrypt hanya membaca 72 byte pertama.
  if (Buffer.byteLength(password) > 72) return 'Kata sandi terlalu panjang';
  return null;
}

function authRouter({ db, jwtSecret }) {
  const router = express.Router();

  // Menahan percobaan tebak kata sandi. Yang berhasil tidak dihitung.
  router.use(
    rateLimit({
      windowMs: 15 * 60 * 1000,
      limit: 20,
      skipSuccessfulRequests: true,
      standardHeaders: 'draft-8',
      legacyHeaders: false,
      message: { message: 'Terlalu banyak percobaan, coba lagi nanti' },
    }),
  );
  router.use(express.json({ limit: '10kb' }));

  const session = (user) => ({
    token: jwt.sign({}, jwtSecret, {
      subject: String(user.id),
      expiresIn: '30d',
    }),
    user: { id: user.id, name: user.name, email: user.email },
  });

  router.post('/register', async (req, res) => {
    const body = req.body ?? {};
    const input = {
      name: text(body.name),
      email: readEmail(body.email),
      // Spasi di kata sandi tidak dibuang.
      password: typeof body.password === 'string' ? body.password : '',
    };
    const message = registerError(input);
    if (message) return res.status(400).json({ message });

    const hash = await bcrypt.hash(input.password, rounds);
    let result;
    try {
      [result] = await db.query(
        'INSERT INTO users (name, email, password_hash) VALUES (?, ?, ?)',
        [input.name, input.email, hash],
      );
    } catch (error) {
      if (error.code !== 'ER_DUP_ENTRY') throw error;
      return res.status(409).json({ message: 'Email sudah terdaftar' });
    }
    res.status(201).json(session({ id: result.insertId, ...input }));
  });

  router.post('/login', async (req, res) => {
    const body = req.body ?? {};
    const email = readEmail(body.email);
    const password = typeof body.password === 'string' ? body.password : '';
    if (!email || !password) {
      return res.status(400).json({ message: 'Email dan kata sandi wajib diisi' });
    }

    const [rows] = await db.query(
      'SELECT id, name, email, password_hash FROM users WHERE email = ?',
      [email],
    );
    const user = rows[0];
    const match = await bcrypt.compare(
      password,
      user ? user.password_hash : dummyHash,
    );
    if (!user || !match) {
      return res.status(401).json({ message: 'Email atau kata sandi salah' });
    }
    res.json(session(user));
  });

  return router;
}

module.exports = { authRouter };
