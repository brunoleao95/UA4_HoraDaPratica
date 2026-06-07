# =====================================================================
# UA4 - Qdrant (vetorial) | Criar colecao + ingestao de embeddings
# Requisitos: pip install qdrant-client sentence-transformers
# Qdrant local:  docker run -p 6333:6333 -p 6334:6334 \
#                  -v $(pwd)/qdrant_storage:/qdrant/storage qdrant/qdrant
# (ou use Qdrant Cloud: passe url= e api_key=)
# =====================================================================
import datetime
from qdrant_client import QdrantClient
from qdrant_client.models import VectorParams, Distance, PointStruct
from sentence_transformers import SentenceTransformer

COLLECTION = "ua4_reviews_semantic"
EMBEDDING_MODEL = "sentence-transformers/all-MiniLM-L6-v2"  # 384 dims
EMBEDDING_DIM = 384

# 1) Conectar (local). Para cloud:
#    QdrantClient(url="https://<cluster>.qdrant.io:6333", api_key="<API_KEY>")
client = QdrantClient(host="localhost", port=6333)

# 2) Modelo de embeddings (mesma dimensao na ingestao e na consulta!)
model = SentenceTransformer(EMBEDDING_MODEL)

# 3) Criar colecao com dimensao FIXA e distancia COSINE
client.recreate_collection(
    collection_name=COLLECTION,
    vectors_config=VectorParams(size=EMBEDDING_DIM, distance=Distance.COSINE),
)

# 4) Avaliacoes (mesmos textos do MongoDB ua4_pratica.reviews)
reviews = [
    {"id": "r1", "product_id": "p1001", "rating": 5, "sentiment": "positivo",
     "text": "A bateria dura muito e a camera e otima!"},
    {"id": "r2", "product_id": "p1001", "rating": 4, "sentiment": "neutro",
     "text": "Gostei do desempenho, mas o preco e alto."},
    {"id": "r3", "product_id": "p2002", "rating": 2, "sentiment": "negativo",
     "text": "A bateria acaba rapido e o aquecimento incomoda."},
    {"id": "r4", "product_id": "p1001", "rating": 5, "sentiment": "positivo",
     "text": "Produto excelente, recomendo! Chegou rapido."},
    {"id": "r5", "product_id": "p2002", "rating": 3, "sentiment": "neutro",
     "text": "O som e bom mas o material parece fragil."},
]

# 5) Gerar embeddings e fazer upsert com PAYLOAD PADRONIZADO
embs = model.encode([r["text"] for r in reviews]).tolist()
points = []
for i, r in enumerate(reviews):
    points.append(PointStruct(
        id=i + 1,
        vector=embs[i],
        payload={
            "review_id": r["id"],
            "product_id": r["product_id"],
            "text": r["text"],
            "rating": r["rating"],
            "sentiment_hint": r["sentiment"],
            "source": "mongo_ua4_pratica",
            "lang": "pt-BR",
            "embedding_model": EMBEDDING_MODEL,   # rastreabilidade / versao
            "embedding_dim": EMBEDDING_DIM,
            "ts": datetime.datetime.utcnow().isoformat(),
        },
    ))

client.upsert(collection_name=COLLECTION, points=points)

# 6) Verificacao de ingestao (consistencia vetorial)
print("Pontos na colecao:", client.count(COLLECTION, exact=True).count)
print("OK: colecao criada e vetores inseridos (dim=%d)." % EMBEDDING_DIM)
