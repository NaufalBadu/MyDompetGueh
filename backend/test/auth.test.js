const assert = require('node:assert/strict');
const { after, before, test } = require('node:test');
const jwt = require('jsonwebtoken');

const { createApp } = require('../src/app');

const secret = 'kunci-khusus-tes-yang-cukup-panjang-123';

// Tabel users tiruan di memori.
const users = [];
const db = {
  async query(sql, [first, email, hash]) {
    if (sql.startsWith('SELECT')) {
      return [users.filter((u) => u.email === first)];
    }
    if (users.some((u) => u.email === email)) {
      throw Object.assign(new Error('kembar'), { code: 'ER_DUP_ENTRY' });
    }
    const id = users.length + 1;
    users.push({ id, name: first, email, password_hash: hash });
    return [{ insertId: id }];
  },
};

let server;
let base;

before(async () => {
  server = createApp({ db, jwtSecret: secret }).listen(0);
  await new Promise((resolve) => server.once('listening', resolve));
  base = `http://127.0.0.1:${server.address().port}`;
});

after(() => server.close());

async function send(url, { body, token } = {}) {
  const response = await fetch(base + url, {
    method: body ? 'POST' : 'GET',
    headers: {
      ...(body && { 'content-type': 'application/json' }),
      ...(token && { authorization: `Bearer ${token}` }),
    },
    body: body && JSON.stringify(body),
  });
  return { status: response.status, body: await response.json() };
}

const account = { name: 'Ani', email: 'ani@contoh.com', password: 'rahasia123' };

test('daftar menyimpan hash, bukan kata sandi', async () => {
  const result = await send('/api/auth/register', { body: account });
  assert.equal(result.status, 201);
  assert.ok(result.body.token);
  assert.deepEqual(result.body.user, {
    id: 1,
    name: 'Ani',
    email: 'ani@contoh.com',
  });
  assert.notEqual(users[0].password_hash, account.password);
  assert.match(users[0].password_hash, /^\$2[aby]\$12\$/);
});

test('email kembar ditolak walau beda huruf besar', async () => {
  const result = await send('/api/auth/register', {
    body: { ...account, email: 'ANI@contoh.com' },
  });
  assert.equal(result.status, 409);
});

test('isian daftar yang salah ditolak', async () => {
  for (const wrong of [
    { name: '' },
    { email: 'bukan-email' },
    { password: 'pendek' },
    { password: 'x'.repeat(73) },
  ]) {
    const result = await send('/api/auth/register', {
      body: { ...account, email: 'budi@contoh.com', ...wrong },
    });
    assert.equal(result.status, 400, JSON.stringify(wrong));
  }
});

test('login benar dapat token, salah ditolak dengan pesan sama', async () => {
  const login = (body) => send('/api/auth/login', { body });

  const ok = await login(account);
  assert.equal(ok.status, 200);
  assert.ok(ok.body.token);

  const wrongPassword = await login({ ...account, password: 'salah12345' });
  const unknown = await login({ ...account, email: 'siapa@contoh.com' });
  assert.equal(wrongPassword.status, 401);
  assert.deepEqual(unknown, wrongPassword);
});

test('cadangan tidak bisa diakses tanpa token sah', async () => {
  const forged = jwt.sign({}, 'kunci-lain', { subject: '1' });
  const expired = jwt.sign({ exp: 1 }, secret, { subject: '1' });
  for (const token of [undefined, 'asal', forged, expired]) {
    assert.equal((await send('/api/backups', { token })).status, 401);
  }

  // Token sah lolos pemeriksaan. 404 karena isinya baru ada di tahap 35.
  const { body } = await send('/api/auth/login', { body: account });
  assert.equal((await send('/api/backups', { token: body.token })).status, 404);
});
