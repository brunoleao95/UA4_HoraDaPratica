# Evidências de execução — UA4 Hora da Prática 2

Ambiente: **PostgreSQL** (Supabase, PG 17) · **MongoDB** (Atlas, 8.0) · **Qdrant** (Qdrant Cloud, sa-east-1).
Dados 100% simulados (LGPD).

---

## 1) PostgreSQL — EXPLAIN ANALYZE antes/depois

Consulta-alvo: top 5 produtos por receita nos últimos 30 dias (`status='paid'`).
Volume: 1.003 clientes · 53 produtos · 20.004 pedidos · 42.199 itens.

### ANTES (sem índices de apoio)
```
Limit  (cost=1395.35..1395.36 rows=5) (actual time=17.897..17.902 rows=5)
  -> HashAggregate ...
     -> Hash Join (oi.order_id = o.order_id)
        -> Seq Scan on order_items oi  (rows=42199)
        -> Seq Scan on orders o
              Filter: status='paid' AND order_date >= now()-30d
              Rows Removed by Filter: 18648          <-- DESPERDÍCIO
Execution Time: 18.051 ms
```

### DEPOIS (com idx_orders_status_date)
```
Limit  (cost=1035.50..1035.51 rows=5) (actual time=12.456..12.461 rows=5)
  -> HashAggregate ...
     -> Hash Join (oi.order_id = o.order_id)
        -> Seq Scan on order_items oi  (rows=42199)
        -> Index Scan using idx_orders_status_date on orders o
              Index Cond: status='paid' AND order_date >= now()-30d
              (Rows Removed by Filter: 0)            <-- SEM DESPERDÍCIO
Execution Time: 12.639 ms
```

### Materialized view (relatório pré-computado)
```
Seq Scan on mv_revenue_30d (rows=53)
Execution Time: 0.144 ms                              <-- ~125x mais rápido
```

| Métrica            | Antes    | Depois (índice) | MV        |
|--------------------|----------|-----------------|-----------|
| Acesso a `orders`  | Seq Scan | Index Scan      | —         |
| Rows Removed Filter| 18.648   | 0               | —         |
| Custo nó `orders`  | 536.08   | 176.23          | —         |
| Custo total        | 1395.36  | 1035.51         | 2.42      |
| Execution Time     | 18,05 ms | 12,64 ms        | 0,14 ms   |

> Prints sugeridos: saída dos dois EXPLAIN (antes/depois) no SQL Editor do Supabase.

---

## 2) MongoDB — índices + busca + backup

### Índices (db.reviews.getIndexes / aba Indexes do Atlas)
- `_id_` (REGULAR, UNIQUE)
- `idx_product_created` → `{ product_id: 1, created_at: -1 }` (COMPOUND)
- `idx_text_pt` → índice de texto (`_fts`, `_ftsx`)

### explain("executionStats") de find por product_id + sort por data
```
winningPlan: LIMIT -> FETCH -> IXSCAN (idx_product_created)
nReturned: 3 | totalKeysExamined: 3 | totalDocsExamined: 3   (sem COLLSCAN)
executionTimeMillis: 1
```

### Busca textual `{$text:{$search:"bateria"}}`
Retornou 2 avaliações contendo "bateria" (positiva e negativa).

### Backup
Arquivo `backup_reviews_ua4.json` (export EJSON canônico da coleção `ua4_pratica.reviews`, 5 documentos).
> No Atlas M0 não há backup automático; o export EJSON é o equivalente para a prática.

> Prints capturados: Data Explorer (5 documentos) e aba Indexes (3 índices READY).

---

## 3) Qdrant — busca semântica (vetorial / RAG)

Coleção com 5 avaliações vetorizadas. Busca por **significado** (não por palavra-chave):

**Query: "problemas de bateria e aquecimento"**
1. "A bateria acaba rápido e o aquecimento incomoda." (r3, negativo) ← match exato de sentido
2. "A bateria dura muito e a câmera é ótima!" (r1)

**Query: "vale a pena o custo benefício do produto"** (a palavra "custo" não existe nos textos)
1. "Gostei do desempenho, mas o preço é alto." (r2) ← "preço" ≈ "custo benefício"
2. "Produto excelente, recomendo! Chegou rápido." (r4)

> Print sugerido: saída do `qdrant_search.py` (ou do retorno da busca) mostrando os textos ordenados por similaridade.
