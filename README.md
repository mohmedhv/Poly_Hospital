# Poly_Hospital - Polyglot Persistence Capstone
Advanced Databases (UEF11) - Université Constantine 2

Domain: medical clinic. PostgreSQL (object-relational core, DB `clinic`) + MongoDB (consultation documents, DB `hospital`).

## Team
- Member 1
- Member 2

## How to run (from a clean state)
```bash
docker compose --profile sql --profile doc down -v
docker compose --profile sql --profile doc up -d
# wait until postgres is healthy (docker compose ps), then:
bash scripts/rebuild.sh            # Linux / macOS / Git-Bash
# or on Windows PowerShell:  .\scripts\rebuild.ps1
```
`rebuild.sh` does: create DB `clinic` -> run `sql/01..06` in order -> export 30,000 visits
from PostgreSQL as NDJSON -> `mongoimport` -> run `mongo/queries.js`.

## Layout
- `sql/01_schema.sql` tables, composite types, arrays, inheritance (staff -> doctor/nurse)
- `sql/02_seed_reference.sql` hand-written reference rows
- `sql/03_logic.sql` functions, triggers, procedures (booking = critical operation)
- `sql/04_views.sql` view + materialized view
- `sql/05_security.sql` roles, GRANT/REVOKE, row-level security
- `sql/06_volume.sql` generate_series volume (100,000 visits)
- `mongo/` export script + 6 queries (Component B), `report/B_justification.md`
