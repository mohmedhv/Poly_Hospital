-- ============================================================================
-- Advanced Databases · Chapter 3 · TP seed schema
-- Object-relational features in PostgreSQL: composite types, arrays,
-- table inheritance, functions over types.
-- (Schema name "obj" — "or" is a reserved SQL word.)
-- Reload:  docker compose down -v  &&  docker compose --profile sql up -d
-- ============================================================================

CREATE SCHEMA IF NOT EXISTS obj;

-- --- Composite (structured) types -------------------------------------------
DROP TYPE IF EXISTS obj.address_t CASCADE;
CREATE TYPE obj.address_t AS (street TEXT, city TEXT, zip TEXT);

DROP TYPE IF EXISTS obj.money_t CASCADE;
CREATE TYPE obj.money_t AS (amount NUMERIC(10, 2), currency TEXT);

-- A "method": a function that takes the composite type as its argument
CREATE OR REPLACE FUNCTION obj.label(m obj.money_t) RETURNS TEXT
LANGUAGE sql IMMUTABLE AS $$
    SELECT m.amount || ' ' || m.currency;
$$;

-- --- Table with a composite column and an array (collection) column ---------
DROP TABLE IF EXISTS obj.supplier;
CREATE TABLE obj.supplier (
    id     INT PRIMARY KEY,
    name   TEXT NOT NULL,
    addr   obj.address_t,      -- structured column
    phones TEXT[]              -- collection column
);

INSERT INTO obj.supplier (id, name, addr, phones) VALUES
    (1, 'TechDz',     ROW('12 Rue Didouche', 'Constantine', '25000')::obj.address_t, ARRAY['031-11-22','0550-00-11']),
    (2, 'BiblioPlus', ROW('5 Bd Zighout',    'Oran',        '31000')::obj.address_t, ARRAY['041-33-44']),
    (3, 'ElectroMax', ROW('9 Rue Larbi',     'Algiers',     '16000')::obj.address_t, ARRAY['021-55-66','0770-12-34','021-55-67']);

-- --- Table inheritance: a product hierarchy ---------------------------------
DROP TABLE IF EXISTS obj.book;
DROP TABLE IF EXISTS obj.electronic;
DROP TABLE IF EXISTS obj.product;

CREATE TABLE obj.product (
    sku   INT NOT NULL,
    title TEXT NOT NULL,
    price NUMERIC(10, 2) NOT NULL CHECK (price >= 0)
);

CREATE TABLE obj.book (
    author TEXT,
    pages  INT
) INHERITS (obj.product);

CREATE TABLE obj.electronic (
    warranty_months INT
) INHERITS (obj.product);

-- NOTE: in PostgreSQL a PRIMARY KEY on the parent is NOT inherited by children,
-- so sku is only declared NOT NULL here — a deliberate teaching point.
INSERT INTO obj.product (sku, title, price) VALUES
    (1, 'Generic widget', 20.00);
INSERT INTO obj.book (sku, title, price, author, pages) VALUES
    (2, 'Fundamentals of Databases', 3200.00, 'Elmasri & Navathe', 1200),
    (3, 'SQL pour Oracle',           2400.00, 'Soutou',            520);
INSERT INTO obj.electronic (sku, title, price, warranty_months) VALUES
    (4, 'USB Drive 64GB', 900.00,  24),
    (5, 'Mechanical Keyboard', 6500.00, 12);

SELECT 'Chapter 3 lab schema loaded: '
       || (SELECT count(*) FROM obj.product) || ' products (incl. children), '
       || (SELECT count(*) FROM obj.supplier) || ' suppliers' AS status;
