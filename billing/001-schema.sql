--liquibase formatted sql

--changeset fumiga:billing-001-schema
-- Dominio billing (ADR-004): facturas mensuales por contrato y pagos. Dueno: fumiga-plagas-billing-service.
-- RN-BIL-03: no es factura electronica DIAN (fase posterior); es la cuenta de cobro interna.
CREATE SCHEMA IF NOT EXISTS billing;

CREATE SEQUENCE billing.invoice_seq;

-- RN-BIL-01: una factura por cliente y mes (periodo = primer dia del mes)
CREATE TABLE billing.invoice (
    id              UUID PRIMARY KEY,
    number          VARCHAR(20)  NOT NULL UNIQUE,
    customer_id     UUID         NOT NULL,
    customer_name   VARCHAR(200) NOT NULL,
    customer_nit    VARCHAR(20)  NOT NULL,
    plan_name       VARCHAR(100),
    period          DATE         NOT NULL CHECK (EXTRACT(DAY FROM period) = 1),
    issued_on       DATE         NOT NULL,
    due_on          DATE         NOT NULL,
    subtotal_cop    BIGINT       NOT NULL CHECK (subtotal_cop > 0),
    tax_cop         BIGINT       NOT NULL CHECK (tax_cop >= 0),
    total_cop       BIGINT       NOT NULL,
    status          VARCHAR(10)  NOT NULL DEFAULT 'issued' CHECK (status IN ('issued', 'paid', 'void')),
    void_reason     VARCHAR(300),
    created_at      TIMESTAMPTZ  NOT NULL DEFAULT now(),
    CONSTRAINT one_invoice_per_month UNIQUE (customer_id, period)
);
CREATE INDEX invoice_period_idx ON billing.invoice (period DESC, status);

CREATE TABLE billing.payment (
    id          UUID PRIMARY KEY,
    invoice_id  UUID        NOT NULL REFERENCES billing.invoice (id),
    amount_cop  BIGINT      NOT NULL CHECK (amount_cop > 0),
    paid_on     DATE        NOT NULL,
    method      VARCHAR(20) NOT NULL CHECK (method IN ('transfer', 'cash', 'check', 'card')),
    reference   VARCHAR(100),
    created_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX payment_invoice_idx ON billing.payment (invoice_id);

CREATE TABLE billing.outbox (
    id            UUID PRIMARY KEY,
    type          VARCHAR(100) NOT NULL,
    version       INT NOT NULL DEFAULT 1,
    payload       JSONB NOT NULL,
    occurred_at   TIMESTAMPTZ NOT NULL DEFAULT now(),
    published_at  TIMESTAMPTZ
);
--rollback DROP SCHEMA billing CASCADE;
