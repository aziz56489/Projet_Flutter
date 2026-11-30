// API locale : lit et enregistre les produits dans db.json.
// Lancement, à la racine du projet : node api/server.js
const http = require('http');
const fs = require('fs');
const path = require('path');

const PORT = process.env.PORT || 3000;
const FICHIER = process.env.DB_FILE || path.join(__dirname, 'db.json');
const TEXTES = ['nom', 'categorie', 'marche', 'unite', 'date_maj'];

const lire = () => JSON.parse(fs.readFileSync(FICHIER, 'utf8'));

// On écrit dans un fichier temporaire puis on le renomme : db.json n'est
// jamais à moitié écrit, même si le serveur s'arrête.
function enregistrer(db) {
  const temporaire = `${FICHIER}.tmp`;
  fs.writeFileSync(temporaire, JSON.stringify(db, null, 2) + '\n');
  fs.renameSync(temporaire, FICHIER);
}

function repondre(res, code, corps) {
  res.writeHead(code, { 'Content-Type': 'application/json; charset=utf-8' });
  res.end(JSON.stringify(corps));
}

const normaliser = (texte) => texte.trim().toLowerCase();

function ajouter(res, corps) {
  let recu;
  try {
    recu = JSON.parse(corps);
  } catch {
    return repondre(res, 400, { erreur: 'JSON invalide.' });
  }
  const textesValides = TEXTES.every(
    (c) => typeof recu?.[c] === 'string' && recu[c].trim() !== '',
  );
  if (!textesValides) {
    return repondre(res, 400, { erreur: 'Tous les champs sont obligatoires.' });
  }
  if (!Number.isFinite(recu.prix_moyen_tnd) || recu.prix_moyen_tnd <= 0) {
    return repondre(res, 400, { erreur: 'Le prix doit être supérieur à 0.' });
  }

  const db = lire();
  const existe = db.produits.some(
    (p) =>
      normaliser(p.nom) === normaliser(recu.nom) &&
      normaliser(p.marche) === normaliser(recu.marche),
  );
  if (existe) {
    return repondre(res, 409, {
      erreur: 'Ce produit existe déjà dans ce marché.',
    });
  }

  // Une catégorie déjà connue garde son orthographe ; sinon elle est nouvelle.
  const categorie =
    db.produits.find(
      (p) => normaliser(p.categorie) === normaliser(recu.categorie),
    )?.categorie ?? recu.categorie.trim();

  const produit = {
    id: Math.max(0, ...db.produits.map((p) => Number(p.id))) + 1,
    nom: recu.nom.trim(),
    categorie,
    marche: recu.marche.trim(),
    unite: recu.unite.trim(),
    prix_moyen_tnd: recu.prix_moyen_tnd,
    date_maj: recu.date_maj.trim(),
  };
  db.produits.push(produit);
  enregistrer(db);
  repondre(res, 201, produit);
}

const serveur = http.createServer((req, res) => {
  // Nécessaire pour la version web de l'application.
  res.setHeader('Access-Control-Allow-Origin', '*');
  res.setHeader('Access-Control-Allow-Methods', 'GET, POST, OPTIONS');
  res.setHeader('Access-Control-Allow-Headers', 'Content-Type');

  if (req.method === 'OPTIONS') return res.writeHead(204).end();
  if (req.url !== '/produits') {
    return repondre(res, 404, { erreur: 'Adresse inconnue.' });
  }
  if (req.method !== 'GET' && req.method !== 'POST') {
    return repondre(res, 405, { erreur: 'Méthode non autorisée.' });
  }

  const morceaux = [];
  let taille = 0;
  req.on('data', (m) => {
    taille += m.length;
    if (taille > 10000) return req.destroy();
    morceaux.push(m);
  });
  req.on('end', () => {
    try {
      if (req.method === 'GET') repondre(res, 200, lire().produits);
      else ajouter(res, Buffer.concat(morceaux).toString('utf8'));
    } catch (e) {
      console.error(e);
      if (!res.headersSent) {
        repondre(res, 500, { erreur: 'Impossible de lire ou écrire db.json.' });
      }
    }
  });
});

serveur.on('error', (e) => {
  console.error(
    e.code === 'EADDRINUSE' ? `Le port ${PORT} est déjà utilisé.` : e.message,
  );
  process.exit(1);
});
serveur.listen(PORT, () =>
  console.log(`API prête : http://localhost:${PORT}/produits`),
);
