# fumiga-plagas-billing-db

Migraciones **Liquibase** del esquema `billing` de PostgreSQL. Dueño: [`fumiga-plagas-billing-service`](https://github.com/Kevin-Stiven-Lopez-Amaya404/fumiga-plagas-billing-service) (ADR-004). Ningún otro servicio lee ni escribe este esquema.

- `changelog-master.yaml`: lista ordenada de cambios.
- `billing/0xx-*.sql`: estructura (corre en todos los entornos).

Reglas: un changeset aplicado **no se edita**; se agrega uno nuevo. Cada changeset lleva su `--rollback`.

Se ejecuta desde [`fumiga-plagas-infra`](https://github.com/Kevin-Stiven-Lopez-Amaya404/fumiga-plagas-infra): `docker compose run --rm liquibase-billing`.
