# =====================================================================
# UA4 - Qdrant | Consulta semantica (busca por similaridade)
# Requisitos: pip install qdrant-client sentence-transformers
#
# EVIDENCIA OBSERVADA (via MCP Qdrant Cloud sa-east-1):
#   query "problemas de bateria e aquecimento"
#     -> 1o: "A bateria acaba rapido e o aquecimento incomoda." (r3)
#   query "vale a pena o custo beneficio do produto"
#     -> 1o: "Gostei do desempenho, mas o preco e alto." (r2)
#   (recupera por SIGNIFICADO, nao por palavra-chave igual)
# =====================================================================
from qdrant_client import QdrantClient
from sentence_transformers import SentenceTransformer

COLLECTION = "ua4_reviews_semantic"
EMBEDDING_MODEL = "sentence-transformers/all-MiniLM-L6-v2"  # MESMO modelo/dim da ingestao

client = QdrantClient(host="localhost", port=6333)
model = SentenceTransformer(EMBEDDING_MODEL)

query = "problemas de bateria e aquecimento"
vec = model.encode(query).tolist()

hits = client.search(
    collection_name=COLLECTION,
    query_vector=vec,
    limit=3,
)

print(f"Consulta: {query!r}\nTop {len(hits)} resultados por similaridade:")
for h in hits:
    print(f"  score={h.score:.4f}  {h.payload['text']}  "
          f"(produto={h.payload['product_id']}, sent={h.payload['sentiment_hint']})")
