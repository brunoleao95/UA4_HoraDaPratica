// =====================================================================
// UA4 - MongoDB (Atlas) | Cria DB/colecao e insere avaliacoes
// Uso:  mongosh "<connection_string>" mongo/seed_reviews.js
//   ou  cole no mongosh apos:  use ua4_pratica
// LGPD: textos e ids sao simulados, sem dados pessoais reais.
// =====================================================================
use ua4_pratica;

db.createCollection("reviews");

db.reviews.insertMany([
  {
    user_id: "u001", product_id: "p1001",
    review_text: "A bateria dura muito e a câmera é ótima!",
    rating: 5, tags: ["bateria", "camera", "positivo"],
    created_at: ISODate("2025-09-10T10:30:00Z"), sentiment_hint: "positivo"
  },
  {
    user_id: "u002", product_id: "p1001",
    review_text: "Gostei do desempenho, mas o preço é alto.",
    rating: 4, tags: ["desempenho", "preco", "neutro"],
    created_at: ISODate("2025-09-12T14:22:00Z"), sentiment_hint: "neutro"
  },
  {
    user_id: "u003", product_id: "p2002",
    review_text: "A bateria acaba rápido e o aquecimento incomoda.",
    rating: 2, tags: ["bateria", "aquecimento", "negativo"],
    created_at: ISODate("2025-09-15T09:05:00Z"), sentiment_hint: "negativo"
  },
  {
    user_id: "u004", product_id: "p1001",
    review_text: "Produto excelente, recomendo! Chegou rápido.",
    rating: 5, tags: ["entrega", "positivo"],
    created_at: ISODate("2025-09-18T16:40:00Z"), sentiment_hint: "positivo"
  },
  {
    user_id: "u005", product_id: "p2002",
    review_text: "O som é bom mas o material parece frágil.",
    rating: 3, tags: ["audio", "qualidade", "neutro"],
    created_at: ISODate("2025-09-20T11:15:00Z"), sentiment_hint: "neutro"
  }
]);

print("Documentos na colecao reviews: " + db.reviews.countDocuments());
