-- Thin privilege boundary for the existing stock command. The trusted backend
-- must still verify the session and establish the transaction's tenant context.
BEGIN;

-- A clean role avoids inheriting any role or object permissions from a prior setup.
CREATE ROLE mercadinho_stock_writer NOLOGIN NOINHERIT NOSUPERUSER
  NOCREATEDB NOCREATEROLE NOREPLICATION NOBYPASSRLS;

-- Definer code resolves trusted built-ins before application objects and temp objects.
-- Do not apply where untrusted roles can create objects in the application schema.
DO $$
BEGIN
  IF has_schema_privilege(0::oid, 'public', 'CREATE') THEN
    RAISE EXCEPTION 'public schema must not grant CREATE to PUBLIC';
  END IF;
END $$;

GRANT USAGE ON SCHEMA public TO mercadinho_stock_writer;
GRANT SELECT (tenant_id, user_id, role) ON public.tenant_memberships TO mercadinho_stock_writer;
GRANT SELECT (tenant_id, product_id, quantity, version),
      INSERT (tenant_id, product_id, quantity),
      UPDATE (quantity, version)
  ON public.stock_balances TO mercadinho_stock_writer;
GRANT SELECT ON public.stock_movements TO mercadinho_stock_writer;
GRANT INSERT (tenant_id, product_id, actor_user_id, idempotency_key, direction, quantity)
  ON public.stock_movements TO mercadinho_stock_writer;

ALTER FUNCTION public.post_stock_movement(uuid, uuid, uuid, text, text, bigint)
  SET search_path TO pg_catalog, public, pg_temp;
ALTER FUNCTION public.post_stock_movement(uuid, uuid, uuid, text, text, bigint)
  SECURITY DEFINER;
REVOKE ALL ON FUNCTION public.post_stock_movement(uuid, uuid, uuid, text, text, bigint) FROM PUBLIC;
GRANT CREATE ON SCHEMA public TO mercadinho_stock_writer;
ALTER FUNCTION public.post_stock_movement(uuid, uuid, uuid, text, text, bigint)
  OWNER TO mercadinho_stock_writer;
REVOKE CREATE ON SCHEMA public FROM mercadinho_stock_writer;

COMMIT;
