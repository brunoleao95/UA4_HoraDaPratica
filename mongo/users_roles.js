// =====================================================================
// UA4 - MongoDB | Controle de acesso (principio do menor privilegio)
//
// IMPORTANTE: No MongoDB Atlas FREE TIER (M0) o comando db.createUser
// NAO e permitido via shell. Os usuarios devem ser criados no painel:
//   Atlas -> Security -> Database Access -> "Add New Database User"
//   - analista_readwrite : role "readWrite" no database ua4_pratica
//   - viewer            : role "read"      no database ua4_pratica
//
// Este script funciona em MongoDB self-hosted / Enterprise / M10+.
// Boa pratica: nunca versionar senhas reais. Use variaveis/secret manager.
// =====================================================================
use ua4_pratica;

db.createUser({
  user: "analista_readwrite",
  pwd: passwordPrompt(),   // evita senha em texto plano no arquivo
  roles: [{ role: "readWrite", db: "ua4_pratica" }]
});

db.createUser({
  user: "viewer",
  pwd: passwordPrompt(),
  roles: [{ role: "read", db: "ua4_pratica" }]
});

// Verificacao
printjson(db.getUsers());
