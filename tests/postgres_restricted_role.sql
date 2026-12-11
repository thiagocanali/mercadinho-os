\set ON_ERROR_STOP on
-- Run after postgres_rls.sql on the isolated PostgreSQL 16 CI database.
-- Install the production-shaped function owner after FORCE RLS and fixtures.
\ir ../database/migrations/0005_stock_function_writer.sql
INSERT INTO app_users(id,external_auth_id) VALUES
  ('55555555-5555-4555-8555-555555555555','rls-stock-cashier');
INSERT INTO tenant_memberships(tenant_id,user_id,role) VALUES
  ('11111111-1111-4111-8111-111111111111','55555555-5555-4555-8555-555555555555','cashier');

-- Explicit privileges: no BYPASSRLS, no table ownership, no superuser.
CREATE ROLE mercadinho_backend_test NOLOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE NOREPLICATION NOBYPASSRLS;
GRANT USAGE ON SCHEMA public TO mercadinho_backend_test;
GRANT SELECT ON tenant_memberships TO mercadinho_backend_test;
GRANT SELECT ON products TO mercadinho_backend_test;
GRANT SELECT ON stock_balances TO mercadinho_backend_test;
GRANT SELECT ON stock_movements TO mercadinho_backend_test;
GRANT EXECUTE ON FUNCTION post_stock_movement(uuid,uuid,uuid,text,text,bigint) TO mercadinho_backend_test;

SET ROLE mercadinho_backend_test;
DO $$
BEGIN
  IF has_any_column_privilege(current_user, 'stock_balances', 'INSERT,UPDATE') OR
     has_any_column_privilege(current_user, 'stock_movements', 'INSERT,UPDATE') OR
     pg_has_role(current_user, 'mercadinho_stock_writer', 'MEMBER') OR
     EXISTS (SELECT 1 FROM pg_roles WHERE rolname = current_user AND (rolsuper OR rolbypassrls OR rolcreaterole OR rolcreatedb OR rolreplication OR rolcanlogin)) OR
     has_table_privilege(current_user, 'tenant_memberships', 'INSERT,UPDATE,DELETE,TRUNCATE,TRIGGER') OR
     has_table_privilege(current_user, 'stock_movements', 'INSERT,UPDATE,DELETE,TRUNCATE,TRIGGER') OR
     has_table_privilege(current_user, 'products', 'INSERT,UPDATE,DELETE,TRUNCATE,TRIGGER') OR
     has_table_privilege(current_user, 'stock_balances', 'INSERT,UPDATE,DELETE,TRUNCATE,TRIGGER') OR
     has_table_privilege(current_user, 'app_users', 'SELECT,INSERT,UPDATE,DELETE,TRUNCATE,TRIGGER') OR
     has_table_privilege(current_user, 'tenants', 'SELECT,INSERT,UPDATE,DELETE,TRUNCATE,TRIGGER') THEN
    RAISE EXCEPTION 'backend role has excessive privileges';
  END IF;
END $$;
BEGIN;
SELECT set_config('app.tenant_id','11111111-1111-4111-8111-111111111111',true);
DO $$
DECLARE
  posted record;
BEGIN
  BEGIN
    UPDATE stock_balances SET quantity = 0;
    RAISE EXCEPTION 'caller changed a balance directly';
  EXCEPTION WHEN insufficient_privilege THEN NULL;
  END;
  BEGIN
    INSERT INTO stock_movements DEFAULT VALUES;
    RAISE EXCEPTION 'caller inserted a movement directly';
  EXCEPTION WHEN insufficient_privilege THEN NULL;
  END;
  BEGIN
    PERFORM post_stock_movement(
      '11111111-1111-4111-8111-111111111111',
      'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa',
      '55555555-5555-4555-8555-555555555555',
      'restricted-role-cashier', 'in', 3);
    RAISE EXCEPTION 'cashier stock write was accepted';
  EXCEPTION WHEN raise_exception THEN
    IF SQLERRM <> 'stock write permission denied' THEN RAISE; END IF;
  END;
  SELECT * INTO posted FROM post_stock_movement(
    '11111111-1111-4111-8111-111111111111',
    'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa',
    '33333333-3333-4333-8333-333333333333',
    'restricted-role-stock-1', 'in', 3);
  IF posted.replayed OR posted.resulting_quantity <> 8 THEN
    RAISE EXCEPTION 'restricted role stock posting failed';
  END IF;
  SELECT * INTO posted FROM post_stock_movement(
    '11111111-1111-4111-8111-111111111111',
    'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa',
    '33333333-3333-4333-8333-333333333333',
    'restricted-role-stock-1', 'in', 3);
  IF NOT posted.replayed OR posted.resulting_quantity <> 8 THEN
    RAISE EXCEPTION 'restricted role idempotency failed';
  END IF;
END $$;
COMMIT;

-- A transaction-local tenant GUC must not leak into the next transaction.
DO $$
BEGIN
  IF (SELECT count(*) FROM tenant_memberships) <> 0 OR
     (SELECT count(*) FROM stock_balances) <> 0 OR
     (SELECT count(*) FROM stock_movements) <> 0 THEN
    RAISE EXCEPTION 'tenant context leaked after COMMIT';
  END IF;
END $$;

BEGIN;
SELECT set_config('app.tenant_id','11111111-1111-4111-8111-111111111111',true);
DO $$
BEGIN
  BEGIN
    PERFORM post_stock_movement(
      '22222222-2222-4222-8222-222222222222',
      'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb',
      '44444444-4444-4444-8444-444444444444',
      'restricted-role-cross-tenant', 'in', 1);
    RAISE EXCEPTION 'cross-tenant movement was accepted';
  EXCEPTION WHEN raise_exception THEN
    IF SQLERRM <> 'stock write permission denied' THEN RAISE; END IF;
  END;
END $$;
COMMIT;
RESET ROLE;
REVOKE EXECUTE ON FUNCTION post_stock_movement(uuid,uuid,uuid,text,text,bigint) FROM mercadinho_backend_test;
REVOKE SELECT ON tenant_memberships FROM mercadinho_backend_test;
REVOKE SELECT ON products FROM mercadinho_backend_test;
REVOKE SELECT ON stock_balances FROM mercadinho_backend_test;
REVOKE SELECT ON stock_movements FROM mercadinho_backend_test;
REVOKE USAGE ON SCHEMA public FROM mercadinho_backend_test;
DROP ROLE mercadinho_backend_test;
