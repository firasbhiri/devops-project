'use strict';
const test = require('node:test');
const assert = require('node:assert');
const http = require('http');
const { createServer } = require('../app/server');

function get(port, path) {
  return new Promise((resolve, reject) => {
    http.get({ port, path, host: '127.0.0.1' }, (res) => {
      let data = '';
      res.on('data', (c) => (data += c));
      res.on('end', () => resolve({ status: res.statusCode, body: JSON.parse(data) }));
    }).on('error', reject);
  });
}

test('API endpoints', async (t) => {
  const server = createServer();
  await new Promise((r) => server.listen(0, r));
  const port = server.address().port;
  t.after(() => server.close());

  await t.test('/health -> 200 ok', async () => {
    const r = await get(port, '/health');
    assert.strictEqual(r.status, 200);
    assert.strictEqual(r.body.status, 'ok');
  });
  await t.test('/version -> 200', async () => {
    const r = await get(port, '/version');
    assert.strictEqual(r.status, 200);
    assert.ok(r.body.version);
  });
  await t.test('/inconnu -> 404', async () => {
    const r = await get(port, '/inconnu');
    assert.strictEqual(r.status, 404);
  });
});
