#!/usr/bin/env bash
# =====================================================================
# UA4 - MongoDB | Backup e restauracao (demonstracao)
# Pre-requisito: MongoDB Database Tools (mongodump/mongorestore)
#   https://www.mongodb.com/try/download/database-tools
#
# SEGURANCA: nao exponha a connection string em prints/relatorio.
#   Use variavel de ambiente:  export MONGO_URI="mongodb+srv://..."
# =====================================================================
set -euo pipefail

DB="ua4_pratica"
STAMP=$(date +%Y%m%d)
OUT="backup_ua4_${STAMP}"

# --- Backup ----------------------------------------------------------
mongodump --uri "$MONGO_URI" --db "$DB" --out "$OUT"
echo "Backup concluido em: $OUT"

# --- Teste de restauracao (apenas a colecao reviews) -----------------
# mongorestore --uri "$MONGO_URI" \
#   --nsInclude="${DB}.reviews" "${OUT}"

# Observacao: no Atlas M0 (free) nao ha backup automatico na nuvem.
# Alternativa equivalente usada nesta pratica: export EJSON da colecao
# (arquivo evidencias/backup_reviews_ua4.json).
