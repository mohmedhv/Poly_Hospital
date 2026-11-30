-- ============================================================================
-- Advanced Databases · Chapter 1 · TP seed schema
-- Transactions, concurrency anomalies, isolation levels, deadlocks
-- Auto-loaded by PostgreSQL on FIRST container start (empty data directory).
-- To reload after changes:  docker compose down -v  &&  docker compose --profile sql up -d
-- ============================================================================

CREATE SCHEMA IF NOT EXISTS lab;

-- --- Accounts: used for atomicity, lost update, dirty/non-repeatable reads ----
DROP TABLE IF EXISTS lab.accounts;
CREATE TABLE lab.accounts (
    id      INT PRIMARY KEY,
    owner   TEXT           NOT NULL,
    balance NUMERIC(10, 2) NOT NULL CHECK (balance >= 0)
);

INSERT INTO lab.accounts (id, owner, balance) VALUES
    (1, 'Amina', 1000.00),
    (2, 'Karim',  500.00),
    (3, 'Lina',   750.00);

-- --- Products: used for the phantom-read experiment --------------------------
DROP TABLE IF EXISTS lab.products;
CREATE TABLE lab.products (
    id    INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name  TEXT          NOT NULL,
    price NUMERIC(8, 2) NOT NULL
);

INSERT INTO lab.products (name, price) VALUES
    ('Keyboard',  45.00),
    ('Mouse',     25.00),
    ('Monitor',  180.00);

-- --- Convenience: quick reset procedure students can call between parts -------
CREATE OR REPLACE PROCEDURE lab.reset()
LANGUAGE plpgsql AS $$
BEGIN
    UPDATE lab.accounts SET balance = 1000.00 WHERE id = 1;
    UPDATE lab.accounts SET balance =  500.00 WHERE id = 2;
    UPDATE lab.accounts SET balance =  750.00 WHERE id = 3;
    DELETE FROM lab.products WHERE name NOT IN ('Keyboard', 'Mouse', 'Monitor');
END;
$$;

-- Sanity check (visible in the container start-up log)
SELECT 'Chapter 1 lab schema loaded: ' || count(*) || ' accounts' AS status
FROM lab.accounts;
