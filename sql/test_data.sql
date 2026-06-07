-- =====================================================================
-- UA4 - Dados ficticios (LGPD: nenhum dado pessoal real)
-- 3 registros de exemplo do enunciado + carga em volume para que o
-- otimizador escolha index scan no "depois" (com poucos registros o
-- PostgreSQL sempre usa seq scan, e a comparacao ficaria sem efeito).
-- =====================================================================
SET search_path TO ua4;

-- --- Registros de exemplo (do enunciado) -----------------------------
INSERT INTO customers (full_name, email) VALUES
('Ana Souza','ana+demo@exemplo.com'),
('Bruno Lima','bruno+demo@exemplo.com'),
('Carla Dias','carla+demo@exemplo.com')
ON CONFLICT (email) DO NOTHING;

INSERT INTO products (name, category, price) VALUES
('Fone X200','Audio',299.90),
('Mouse Pro','Perifericos',149.90),
('Teclado Mecanico','Perifericos',499.00);

INSERT INTO orders (customer_id, status, order_date) VALUES
(1,'paid', NOW() - INTERVAL '20 days'),
(1,'paid', NOW() - INTERVAL '2 days'),
(2,'paid', NOW() - INTERVAL '35 days'),
(3,'canceled', NOW() - INTERVAL '1 day');

INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES
(1,1,1,299.90),
(1,2,2,149.90),
(2,3,1,499.00),
(3,1,1,299.90),
(4,2,1,149.90);

-- --- Carga em volume (simulada) --------------------------------------
INSERT INTO customers (full_name, email)
SELECT 'Cliente '||g, 'cliente'||g||'+demo@exemplo.com'
FROM generate_series(1,1000) g;

INSERT INTO products (name, category, price)
SELECT 'Produto '||g,
       (ARRAY['Audio','Perifericos','Games','Casa','Mobile'])[1+(g%5)],
       round((random()*900+50)::numeric,2)
FROM generate_series(1,50) g;

INSERT INTO orders (customer_id, status, order_date)
SELECT 1+floor(random()*1000)::int,
       (ARRAY['pending','paid','shipped','canceled','refunded'])[1+floor(random()*5)::int],
       NOW() - (random()*90)::int * INTERVAL '1 day'
FROM generate_series(1,20000) g;

INSERT INTO order_items (order_id, product_id, quantity, unit_price)
SELECT o.order_id,
       1+floor(random()*53)::int,
       1+floor(random()*3)::int,
       round((random()*900+50)::numeric,2)
FROM orders o
JOIN generate_series(1,3) s ON random() < 0.7
WHERE o.order_id > 4;

-- Estatisticas atualizadas (reprodutibilidade da comparacao)
ANALYZE customers; ANALYZE products; ANALYZE orders; ANALYZE order_items;
