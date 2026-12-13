--liquibase formatted sql

--changeset fumiga:billing-002-service-invoice
-- COBRO POR SERVICIO (dueño, 2026-12-13): una cuenta de cobro por orden finalizada con su valor; se apaga el cobro mensual.
-- period queda como el primer dia del mes del servicio (para filtrar por mes). Las cuentas mensuales viejas no tienen orden.
ALTER TABLE billing.invoice DROP CONSTRAINT one_invoice_per_month;
ALTER TABLE billing.invoice ADD COLUMN customer_kind VARCHAR(10) NOT NULL DEFAULT 'company' CHECK (customer_kind IN ('company', 'person'));
ALTER TABLE billing.invoice ADD COLUMN order_id UUID;
-- una sola cuenta viva por orden (el evento puede llegar dos veces); anulada, la orden se puede cobrar de nuevo con otro valor
CREATE UNIQUE INDEX invoice_one_live_per_order ON billing.invoice (order_id) WHERE status <> 'void';
ALTER TABLE billing.invoice ADD COLUMN order_code VARCHAR(20);
ALTER TABLE billing.invoice ADD COLUMN site_name VARCHAR(150);
ALTER TABLE billing.invoice ADD COLUMN service_date DATE;
CREATE INDEX payment_paid_on_idx ON billing.payment (paid_on);
--rollback DROP INDEX billing.payment_paid_on_idx;
--rollback DROP INDEX billing.invoice_one_live_per_order;
--rollback ALTER TABLE billing.invoice DROP COLUMN service_date, DROP COLUMN site_name, DROP COLUMN order_code, DROP COLUMN order_id, DROP COLUMN customer_kind;
--rollback ALTER TABLE billing.invoice ADD CONSTRAINT one_invoice_per_month UNIQUE (customer_id, period);
