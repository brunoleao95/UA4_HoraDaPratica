# UA4 — Hora da Prática 2: IA e bancos de dados

Plano técnico de um sistema de recomendação que usa **PostgreSQL** (transacional),
**MongoDB** (avaliações) e **Qdrant** (busca semântica / RAG). Foco: desempenho no
SQL, segurança/backup no NoSQL e integração vetorial funcionando.

> **LGPD:** todos os dados são simulados. Nenhum dado pessoal real.
> **Segurança:** nenhuma connection string com usuário/senha é versionada aqui.

## Estrutura
```
UA4_HoraDaPratica/
├── UA4_HoraDaPratica_BrunoLeao.pdf   # relatório final (4 parágrafos + 3 prompts + evidências)
├── sql/
│   ├── schema.sql          # tabelas (customers, products, orders, order_items)
│   ├── test_data.sql       # dados simulados (exemplos + carga em volume)
│   ├── query_before.sql    # EXPLAIN ANALYZE antes (Seq Scan)
│   └── query_after.sql     # índices + materialized view + EXPLAIN depois (Index Scan)
├── mongo/
│   ├── seed_reviews.js      # cria DB/coleção e insere avaliações
│   ├── indexes.js           # índice composto + índice de texto
│   ├── users_roles.js       # usuários com menor privilégio (read / readWrite)
│   └── backup.sh            # mongodump/mongorestore
├── qdrant/
│   ├── qdrant_setup.py      # cria coleção (384 dims) e insere embeddings
│   ├── qdrant_search.py     # consulta semântica
│   └── requirements.txt
├── evidencias/
│   ├── EVIDENCIAS.md         # saídas reais das execuções
│   ├── backup_reviews_ua4.json
│   └── figuras/              # prints (Fig. 1 a 5)
└── README.md
```

## Como rodar

### 1. PostgreSQL (Supabase ou local 13+)
No SQL Editor (Supabase) ou DBeaver, execute na ordem:
```sql
\i sql/schema.sql
\i sql/test_data.sql
\i sql/query_before.sql   -- capture o plano (Seq Scan, Rows Removed by Filter)
\i sql/query_after.sql    -- capture o plano (Index Scan) e a MV (~0.14 ms)
```

### 2. MongoDB (Atlas ou local)
```bash
mongosh "<connection_string>" mongo/seed_reviews.js
mongosh "<connection_string>" mongo/indexes.js
# Usuários (Atlas M0: criar pelo painel Database Access; ver users_roles.js)
export MONGO_URI="mongodb+srv://..."   # nao versionar
bash mongo/backup.sh
```

### 3. Qdrant (Docker local ou Cloud)
```bash
docker run -p 6333:6333 -p 6334:6334 \
  -v $(pwd)/qdrant_storage:/qdrant/storage qdrant/qdrant
pip install -r qdrant/requirements.txt
python qdrant/qdrant_setup.py    # cria coleção 384 dims + ingestão
python qdrant/qdrant_search.py   # busca semântica (capture o retorno)
```

## Evidências (Passo 9)
1. **PostgreSQL:** EXPLAIN ANALYZE antes/depois da mesma query.
2. **MongoDB:** coleção com 5 documentos + índices `READY` + backup (`backup_reviews_ua4.json`).
3. **Qdrant:** retorno da busca semântica ordenado por similaridade.

Resumo numérico das três em `evidencias/EVIDENCIAS.md`.

## Resultados-chave
- **SQL:** índice composto `(status, order_date DESC)` elimina o descarte de 18.648 linhas
  (Seq Scan → Index Scan); materialized view leva o relatório recorrente a ~0,14 ms (SLA 500 ms folgado).
- **MongoDB:** índice composto + índice de texto; acesso por `IXSCAN` (sem COLLSCAN);
  menor privilégio (read/readWrite) e backup testável.
- **Qdrant:** recuperação por significado (embeddings), payload padronizado e versão do
  modelo registrada para reprodutibilidade.
