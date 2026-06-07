-- =====================================================================
-- UA4 - Otimizacao + consulta-alvo DEPOIS
-- 1) Cria indices de apoio   2) (opcional) materialized view
-- 3) Reexecuta o mesmo EXPLAIN ANALYZE para comparar
--
-- EVIDENCIA OBSERVADA (Supabase, PostgreSQL 17):
--   -> Index Scan using idx_orders_status_date on orders
--      (Rows Removed by Filter: 0  -- antes era 18648)
--   Custo do no orders: 536.08 -> 176.23
--   Custo total: 1395.36 -> 1035.51 | Execution Time: ~18.05 ms -> ~12.64 ms
--   Materialized view (relatorio pre-computado): Execution Time ~0.14 ms
-- =====================================================================
SET search_path TO ua4;

-- --- Indices de apoio -------------------------------------------------
CREATE INDEX IF NOT EXISTS idx_orders_status_date
  ON ua4.orders (status, order_date DESC);
CREATE INDEX IF NOT EXISTS idx_order_items_order
  ON ua4.order_items (order_id);
CREATE INDEX IF NOT EXISTS idx_order_items_product
  ON ua4.order_items (product_id);

-- --- (Opcional) Materialized view para relatorio recorrente ----------
CREATE MATERIALIZED VIEW IF NOT EXISTS ua4.mv_revenue_30d AS
SELECT
  p.product_id, p.name,
  SUM(oi.quantity * oi.unit_price) AS revenue_30d,
  NOW() AS refreshed_at
FROM ua4.orders o
JOIN ua4.order_items oi ON oi.order_id = o.order_id
JOIN ua4.products p     ON p.product_id = oi.product_id
WHERE o.status = 'paid'
  AND o.order_date >= NOW() - INTERVAL '30 days'
GROUP BY p.product_id, p.name;

-- Atualiza estatisticas antes de medir
VACUUM (ANALYZE) ua4.orders;
VACUUM (ANALYZE) ua4.order_items;

-- --- Mesma consulta, agora usando indice -----------------------------
EXPLAIN (ANALYZE, BUFFERS, COSTS)
SELECT
  p.product_id, p.name,
  SUM(oi.quantity * oi.unit_price) AS revenue_30d
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
JOIN products p     ON p.product_id = oi.product_id
WHERE o.status = 'paid'
  AND o.order_date >= NOW() - INTERVAL '30 days'
GROUP BY p.product_id, p.name
ORDER BY revenue_30d DESC
LIMIT 5;

-- --- Leitura instantanea pela materialized view ----------------------
-- REFRESH MATERIALIZED VIEW ua4.mv_revenue_30d;  -- atualizar quando necessario
EXPLAIN (ANALYZE, BUFFERS)
SELECT product_id, name, revenue_30d
FROM ua4.mv_revenue_30d
ORDER BY revenue_30d DESC
LIMIT 5;
