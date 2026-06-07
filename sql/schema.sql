-- =====================================================================
-- UA4 - Hora da Pratica 2 | PostgreSQL (Supabase) - Schema transacional
-- Executado em: Supabase (PostgreSQL 17)
-- =====================================================================

CREATE SCHEMA IF NOT EXISTS ua4;
SET search_path TO ua4;

CREATE TABLE IF NOT EXISTS ua4.customers (
  customer_id SERIAL PRIMARY KEY,
  full_name   VARCHAR(150) NOT NULL,
  email       VARCHAR(150) UNIQUE NOT NULL,
  created_at  TIMESTAMP NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS ua4.products (
  product_id  SERIAL PRIMARY KEY,
  name        VARCHAR(150) NOT NULL,
  category    VARCHAR(80),
  price       NUMERIC(12,2) NOT NULL CHECK (price >= 0),
  created_at  TIMESTAMP NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS ua4.orders (
  order_id    SERIAL PRIMARY KEY,
  customer_id INT NOT NULL REFERENCES ua4.customers(customer_id),
  status      VARCHAR(30) NOT NULL CHECK (status IN ('pending','paid','shipped','canceled','refunded')),
  order_date  TIMESTAMP NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS ua4.order_items (
  order_item_id SERIAL PRIMARY KEY,
  order_id      INT NOT NULL REFERENCES ua4.orders(order_id),
  product_id    INT NOT NULL REFERENCES ua4.products(product_id),
  quantity      INT NOT NULL CHECK (quantity > 0),
  unit_price    NUMERIC(12,2) NOT NULL CHECK (unit_price >= 0)
);
