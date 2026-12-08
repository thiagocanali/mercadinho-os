import test from 'node:test';
import assert from 'node:assert/strict';
import { withTenantTransaction } from '../src/server/tenant-transaction.mjs';

test('uses transaction-local parameterized tenant context', async () => {
  const queries = [];
  let released = false;
  const pool = { connect: async () => ({
    query: async (...args) => { queries.push(args); return { rows: [] }; },
    release: () => { released = true; },
  }) };
  const value = await withTenantTransaction(pool, '11111111-1111-4111-8111-111111111111', async client => {
    await client.query('SELECT 1');
    return 42;
  });
  assert.equal(value, 42);
  assert.deepEqual(queries.map(q => q[0]), ['BEGIN', "SELECT set_config('app.tenant_id', $1, true)", 'SELECT 1', 'COMMIT']);
  assert.deepEqual(queries[1][1], ['11111111-1111-4111-8111-111111111111']);
  assert.equal(released, true);
});
test('rolls back and releases on error', async () => {
  const queries = [];
  let released = false;
  const pool = { connect: async () => ({
    query: async sql => { queries.push(sql); },
    release: () => { released = true; },
  }) };
  await assert.rejects(withTenantTransaction(pool, '11111111-1111-4111-8111-111111111111', async () => { throw Error('boom'); }), /boom/);
  assert.ok(queries.includes('ROLLBACK'));
  assert.ok(!queries.includes('COMMIT'));
  assert.equal(released, true);
});
test('rejects invalid context before connecting', async () => {
  let connected = false;
  await assert.rejects(withTenantTransaction({ connect: async () => { connected = true; } }, '../bad', async () => null));
  assert.equal(connected, false);
});

test('releases malformed client with release method', async () => {
  let released = false;
  await assert.rejects(withTenantTransaction({ connect: async () => ({
    release: () => { released = true; },
  }) }, '11111111-1111-4111-8111-111111111111', async () => null), /invalid dedicated PostgreSQL connection/);
  assert.equal(released, true);
});
test('rolls back when commit fails and preserves error', async () => {
  const queries = [];
  const releases = [];
  const pool = { connect: async () => ({
    query: async sql => {
      queries.push(sql);
      if (sql === 'COMMIT') throw Error('commit failed');
    },
    release: flag => releases.push(flag),
  }) };
  await assert.rejects(withTenantTransaction(pool, '11111111-1111-4111-8111-111111111111', async () => 'ok'), /commit failed/);
  assert.ok(queries.includes('ROLLBACK'));
  assert.deepEqual(releases, [true]);
});

test('rejects non-UUID tenant identifier before acquiring connection', async () => {
  let connected = false;
  await assert.rejects(withTenantTransaction({
    connect: async () => { connected = true; },
  }, 'tenant_01', async () => null), /must be a UUID/);
  assert.equal(connected, false);
});

test('discards connection when rollback fails and preserves operation error', async () => {
  const original = new Error('operation failed');
  const releases = [];
  const pool = { connect: async () => ({
    query: async sql => { if (sql === 'ROLLBACK') throw Error('connection lost'); },
    release: flag => releases.push(flag),
  }) };
  await assert.rejects(withTenantTransaction(pool, '11111111-1111-4111-8111-111111111111', async () => { throw original; }), error => error === original);
  assert.deepEqual(releases, [true]);
});

test('discards connection when BEGIN fails without running operation', async () => {
  const releases = [];
  let called = false;
  const pool = { connect: async () => ({
    query: async () => { throw Error('BEGIN failed'); },
    release: flag => releases.push(flag),
  }) };
  await assert.rejects(withTenantTransaction(pool, '11111111-1111-4111-8111-111111111111', async () => { called = true; }), /BEGIN failed/);
  assert.equal(called, false);
  assert.deepEqual(releases, [true]);
});

test('reuses connection only after successful rollback', async () => {
  const releases = [];
  const pool = { connect: async () => ({
    query: async () => {},
    release: flag => releases.push(flag),
  }) };
  await assert.rejects(withTenantTransaction(pool, '11111111-1111-4111-8111-111111111111', async () => { throw Error('failed'); }), /failed/);
  assert.deepEqual(releases, [undefined]);
});
