const assert = require('node:assert/strict');
const { after, before, test } = require('node:test');
const jwt = require('jsonwebtoken');

const { createApp } = require('../src/app');

const secret = 'kunci-khusus-tes-yang-cukup-panjang-123';
const ani = jwt.sign({}, secret, { subject: '1' });
const budi = jwt.sign({}, secret, { subject: '2' });
const data = JSON.stringify({ app: 'dompetkos', version: 1, tables: {} });

// Tabel backups tiruan di memori.
let rows = [];
let nextId = 1;
const db = {
  async query(sql, params) {
    if (sql.startsWith('INSERT')) {
      const [userId, name, content] = params;
      rows.push({ id: nextId, userId, name, data: content });
      return [{ insertId: nextId++ }];
    }
    // Dua parameter terakhir selalu id dan user_id, kecuali daftar.
    const own = (r) =>
      sql.includes('WHERE id = ?')
        ? r.id === Number(params.at(-2)) && r.userId === params.at(-1)
        : r.userId === params[0];
    const found = rows.filter(own);
    if (sql.startsWith('SELECT')) return [found];
    if (sql.startsWith('UPDATE')) found.forEach((r) => (r.name = params[0]));
    if (sql.startsWith('DELETE')) rows = rows.filter((r) => !own(r));
    return [{ affectedRows: found.length }];
  },
};

let server;
let base;

before(async () => {
  server = createApp({ db, jwtSecret: secret }).listen(0);
  await new Promise((resolve) => server.once('listening', resolve));
  base = `http://127.0.0.1:${server.address().port}/api/backups`;
});

after(() => server.close());

async function send(method, path, token, body) {
  const response = await fetch(base + path, {
    method,
    headers: {
      authorization: `Bearer ${token}`,
      ...(body && { 'content-type': 'application/json' }),
    },
    body: body && JSON.stringify(body),
  });
  const content = await response.text();
  return { status: response.status, body: content && JSON.parse(content) };
}

test('unggah, daftar, ambil, ganti nama, hapus', async () => {
  const created = await send('POST', '', ani, { name: ' Juli ', data });
  assert.equal(created.status, 201);
  assert.deepEqual(created.body, { id: 1, name: 'Juli' });

  assert.equal((await send('GET', '', ani)).body.length, 1);
  assert.equal((await send('GET', '/1', ani)).body.data, data);

  const renamed = await send('PUT', '/1', ani, { name: 'Agustus' });
  assert.deepEqual(renamed.body, { id: 1, name: 'Agustus' });

  assert.equal((await send('DELETE', '/1', ani)).status, 204);
  assert.equal((await send('GET', '/1', ani)).status, 404);
});

test('pengguna lain tidak bisa melihat atau mengubah', async () => {
  const { body } = await send('POST', '', ani, { name: 'Punya Ani', data });
  const url = `/${body.id}`;

  assert.deepEqual((await send('GET', '', budi)).body, []);
  assert.equal((await send('GET', url, budi)).status, 404);
  assert.equal((await send('PUT', url, budi, { name: 'X' })).status, 404);
  assert.equal((await send('DELETE', url, budi)).status, 404);
  assert.equal((await send('GET', url, ani)).body.name, 'Punya Ani');
});

test('isian yang salah ditolak', async () => {
  for (const wrong of [
    { name: '' },
    { name: 'x'.repeat(101) },
    { data: undefined },
    { data: 'bukan json' },
    { data: 'null' },
    { data: '{"app":"lain","version":1,"tables":{}}' },
  ]) {
    const result = await send('POST', '', ani, { name: 'A', data, ...wrong });
    assert.equal(result.status, 400, JSON.stringify(wrong));
  }
  assert.equal((await send('GET', '/abc', ani)).status, 404);
});

test('cadangan lebih dari 5 MB ditolak', async () => {
  const big = JSON.stringify({
    app: 'dompetkos',
    version: 1,
    tables: { isi: 'x'.repeat(5 * 1024 * 1024) },
  });
  const result = await send('POST', '', ani, { name: 'Besar', data: big });
  assert.equal(result.status, 413);
});
