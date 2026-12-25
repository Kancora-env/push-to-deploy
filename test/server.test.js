'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');
const { createServer } = require('../src/server');

let server;
let base;

test.before(async () => {
  server = createServer();
  await new Promise((resolve) => server.listen(0, '127.0.0.1', resolve));
  base = `http://127.0.0.1:${server.address().port}`;
});

test.after(() => server.close());

test('GET /health reports ok', async () => {
  const res = await fetch(`${base}/health`);
  assert.equal(res.status, 200);
  assert.deepEqual(await res.json(), { status: 'ok' });
});

test('GET /version reports version, commit and environment', async () => {
  process.env.GIT_SHA = 'abc123';
  process.env.APP_ENV = 'staging';
  const body = await (await fetch(`${base}/version`)).json();
  delete process.env.GIT_SHA;
  delete process.env.APP_ENV;
  assert.equal(body.commit, 'abc123');
  assert.equal(body.environment, 'staging');
  assert.match(body.version, /^\d+\.\d+\.\d+$/);
});

test('unknown routes return 404', async () => {
  const res = await fetch(`${base}/nope`);
  assert.equal(res.status, 404);
});

test('non-GET methods return 405', async () => {
  const res = await fetch(`${base}/health`, { method: 'POST' });
  assert.equal(res.status, 405);
});

test('responses disable MIME sniffing', async () => {
  const res = await fetch(`${base}/`);
  assert.equal(res.headers.get('x-content-type-options'), 'nosniff');
});
