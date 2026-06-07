// =====================================================================
// UA4 - MongoDB | Indices de desempenho e de texto
// EVIDENCIA OBSERVADA (Atlas, MongoDB 8.0):
//   db.reviews.find({product_id:"p1001"}).sort({created_at:-1}).explain()
//   -> winningPlan: IXSCAN usando idx_product_created
//      totalKeysExamined: 3 | totalDocsExamined: 3 (sem COLLSCAN)
// =====================================================================
use ua4_pratica;

// Desempenho: filtra por produto e ordena por data
db.reviews.createIndex({ product_id: 1, created_at: -1 }, { name: "idx_product_created" });

// Busca textual (portugues + pesos opcionais)
db.reviews.createIndex(
  { review_text: "text", tags: "text" },
  {
    name: "idx_text_pt",
    default_language: "portuguese",
    weights: { review_text: 10, tags: 3 }
  }
);

// Verificacao
printjson(db.reviews.getIndexes());

// Exemplos de uso / evidencia:
// 1) Busca textual
db.reviews.find({ $text: { $search: "bateria" } },
                { review_text: 1, rating: 1, sentiment_hint: 1, _id: 0 });
// 2) Plano de execucao usando o indice composto
db.reviews.find({ product_id: "p1001" }).sort({ created_at: -1 }).explain("executionStats");
