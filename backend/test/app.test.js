const assert = require('node:assert/strict');
const { test } = require('node:test');

const { createApp } = require('../src/app');

// Server dijalankan di port acak dengan database tiruan.
async function get(db, url) {
  const server = createApp({ db }).listen(0);
  await new Promise((resolve) => server.once('listening', resolve));
  try {
    const response = await fetch(
      `http://127.0.0.1:${server.address().port}${url}`,
    );
    return { status: response.status, body: await response.json() };
  } finally {
    server.close();
  }
}

test('health ok saat database tersambung', async () => {
  const result = await get({ query: async () => [] }, '/api/health');
  assert.equal(result.status, 200);
  assert.deepEqual(result.body, { status: 'ok', database: 'connected' });
});

test('health 503 saat database mati', async (t) => {
  t.mock.method(console, 'error', () => {});
  const db = {
    query: async () => {
      throw new Error('mati');
    },
  };
  const result = await get(db, '/api/health');
  assert.equal(result.status, 503);
  assert.equal(result.body.database, 'disconnected');
});

test('alamat tak dikenal dibalas 404 JSON', async () => {
  const result = await get({}, '/tidak-ada');
  assert.equal(result.status, 404);
  assert.equal(result.body.message, 'Alamat tidak ditemukan');
});
