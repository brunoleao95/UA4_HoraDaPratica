-- =====================================================================
-- UA4 - Consulta-alvo ANTES da otimizacao (sem indices de apoio)
-- Relatorio: top 5 produtos por receita nos ultimos 30 dias (status=paid)
--
-- EVIDENCIA OBSERVADA (Supabase, PostgreSQL 17):
--   -> Seq Scan on orders   (Rows Removed by Filter: 18648)
--   -> Seq Scan on order_items (42199 linhas)
--   Custo total estimado: 1395.36 | Execution Time: ~18.05 ms
-- =====================================================================
SET search_path TO ua4;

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
