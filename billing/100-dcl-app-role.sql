--liquibase formatted sql

-- DCL (2026-12-13): el servicio billing se conecta con su propio rol, billing_app, que solo puede leer y escribir datos
-- de su esquema. No crea ni cambia tablas (eso lo hace Liquibase con el usuario dueno) ni ve los otros esquemas.
-- La clave del rol NO va aqui: la pone infra (deploy/db-roles.sh) desde el .env del servidor.

--changeset fumiga:billing-100-app-role splitStatements:false
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'billing_app') THEN
        CREATE ROLE billing_app NOLOGIN;
    END IF;
    EXECUTE format('GRANT CONNECT ON DATABASE %I TO billing_app', current_database());
END
$$;
--rollback DROP OWNED BY billing_app; DROP ROLE IF EXISTS billing_app;

--changeset fumiga:billing-100-app-grants runOnChange:true
GRANT USAGE ON SCHEMA billing TO billing_app;
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA billing TO billing_app;
GRANT USAGE, SELECT, UPDATE ON ALL SEQUENCES IN SCHEMA billing TO billing_app;
-- Las tablas y secuencias que Liquibase cree despues en este esquema quedan con los mismos permisos.
ALTER DEFAULT PRIVILEGES IN SCHEMA billing GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO billing_app;
ALTER DEFAULT PRIVILEGES IN SCHEMA billing GRANT USAGE, SELECT, UPDATE ON SEQUENCES TO billing_app;
--rollback REVOKE ALL ON ALL TABLES IN SCHEMA billing FROM billing_app; REVOKE ALL ON ALL SEQUENCES IN SCHEMA billing FROM billing_app; REVOKE USAGE ON SCHEMA billing FROM billing_app;
