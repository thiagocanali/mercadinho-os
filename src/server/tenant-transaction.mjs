import { assertTenantId } from '../domain/tenant.mjs';

const POSTGRES_UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[1-8][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i;

/**
 * A dedicated connection from a trusted backend pool is required.
 * The tenant setting is LOCAL to the transaction, never session-global.
 * The caller must supply tenantId from verified server-side context.
 * Do not expose this API to untrusted SQL clients.
 */
export async function withTenantTransaction(pool, tenantId, operation) {
  assertTenantId(tenantId);
  if (!POSTGRES_UUID.test(tenantId)) throw new TypeError('PostgreSQL tenantId must be a UUID');
  if (typeof pool?.connect !== 'function' || typeof operation !== 'function') {
    throw new TypeError('pool.connect and operation callback required');
  }
  const client = await pool.connect();
  if (typeof client?.query !== 'function' || typeof client?.release !== 'function') {
    if (typeof client?.release === 'function') client.release();
    throw new TypeError('invalid dedicated PostgreSQL connection');
  }
  let begun = false;
  let committing = false;
  let discard = false;
  try {
    await client.query('BEGIN');
    begun = true;
    await client.query("SELECT set_config('app.tenant_id', $1, true)", [tenantId]);
    const result = await operation(client);
    committing = true;
    await client.query('COMMIT');
    committing = false;
    begun = false;
    return result;
  } catch (error) {
    // A failed COMMIT has an unknown outcome; never return this connection to the pool.
    if (committing) discard = true;
    if (begun) {
      try { await client.query('ROLLBACK'); } catch { discard = true; }
    } else {
      // BEGIN may have failed after the server received it.
      discard = true;
    }
    throw error;
  } finally {
    // node-postgres release(true) destroys an unsafe pooled connection.
    client.release(discard ? true : undefined);
  }
}
