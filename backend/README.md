# Backend - Projet E-commerce

API REST Node.js / Express pour l'application Flutter.

Architecture : Flutter -> API Node.js -> PostgreSQL.
Flutter ne se connecte jamais directement à PostgreSQL.

## Prérequis

- Node.js et npm
- PostgreSQL avec la base `projet_ecommerce` créée avec les scripts
  `database/01` à `06` (voir `database/README.md`)
- Le mot de passe du compte `ecommerce_app` défini dans PostgreSQL

## Installation

Dans le dossier `backend` :

    npm install
    copy .env.example .env

Sous PowerShell, utiliser `npm.cmd` à la place de `npm` en cas d'erreur.

Remplir ensuite `.env` : le mot de passe de `ecommerce_app` et une clé
secrète JWT. Pour générer une clé :

    node -e "console.log(require('crypto').randomBytes(48).toString('hex'))"

Ne jamais publier `.env` sur GitHub.

## Lancement

    npm run dev

Test : http://localhost:3000/api/health/db doit renvoyer
`{"status":"OK","produits":20}`.

## Format des réponses

Succès :

    { "success": true, "data": { ... } }

Erreur :

    { "success": false, "message": "..." }

Codes : 400 données invalides, 401 non authentifié, 403 rôle insuffisant,
404 introuvable, 409 conflit, 413 fichier trop lourd, 500 erreur serveur.

## Authentification

Après connexion ou inscription, envoyer le jeton dans chaque requête
protégée :

    Authorization: Bearer <token>

Le rôle est toujours lu dans la base, jamais dans la requête. Les comptes
créés par l'API sont toujours `client`. Un compte administrateur est créé
en passant un compte existant au rôle `admin` avec le compte PostgreSQL
`postgres` :

    UPDATE utilisateurs SET role = 'admin' WHERE email = '...';

## Routes

### Général

| Méthode | Route | Accès |
|---|---|---|
| GET | /api/health | public |
| GET | /api/health/db | public |

### Authentification et profil

| Méthode | Route | Accès | Corps |
|---|---|---|---|
| POST | /api/auth/register | public | nom, email, motDePasse (6 à 72), telephone, adresse |
| POST | /api/auth/login | public | email, motDePasse |
| GET | /api/auth/me | connecté | |
| GET | /api/profil | connecté | |
| PUT | /api/profil | connecté | nom, email, telephone, adresse |

Réponse : `data.token` (inscription et connexion) et `data.user` :

    { "id": "3", "nom": "...", "email": "...", "role": "client",
      "telephone": "", "adresse": "" }

### Produits

| Méthode | Route | Accès |
|---|---|---|
| GET | /api/produits | public |
| GET | /api/produits/:id | public |

Format d'un produit (compatible avec `Produit.fromMap`) :

    { "id": 1, "nom": "T-shirt Classique", "categorie": "T-shirts",
      "description": "", "prix": 99, "imageAsset": "assets/images/...",
      "stock": 30, "disponible": true, "coupe": "Classique",
      "matiere": "Coton", "couleur": null,
      "couleurs": ["Noir", "Lavande"], "tailles": ["S", "M", "L", "XL"] }

T-shirts : `couleurs` et `tailles` remplis, `couleur` vide.
Mugs et sacs : `couleur` fixe, `couleurs` et `tailles` vides.

### Commandes (client)

| Méthode | Route | Description |
|---|---|---|
| POST | /api/commandes | créer une commande |
| GET | /api/commandes | historique du client connecté |
| GET | /api/commandes/:id | détail d'une de ses commandes |
| POST | /api/commandes/:id/annuler | annuler avant expédition |

Corps de création :

    { "client": "...", "telephone": "...", "adresse": "...",
      "items": [ { "productId": "1", "quantity": 2, "color": "Noir",
                   "size": "M", "printText": "Hello",
                   "printImage": "/uploads/personnalisations/..." } ] }

Les prix et le total sont calculés par PostgreSQL. Le serveur n'accepte
jamais de prix, de rôle ou d'identifiant utilisateur venant de Flutter.

Format d'une commande : `id`, `userId` (texte), `client`, `telephone`,
`adresse`, `date` (ISO), `statut`, `total` (nombre) et `items`
(`lineId`, `productId`, `productName`, `unitPrice`, `category`, `size`,
`color`, `imageAsset`, `printText`, `printImage`, `quantity`).

Statuts : En attente, En préparation, Expédiée, Livrée, Annulée.
Ordre : En attente -> En préparation -> Expédiée -> Livrée.
Annulation possible uniquement avant l'expédition (le stock est restauré
une seule fois).

### Images

| Méthode | Route | Accès |
|---|---|---|
| POST | /api/uploads/personnalisation | client |
| POST | /api/uploads/produit | admin |

Envoi en `multipart/form-data`, champ `image`. Formats PNG, JPEG, WEBP,
5 Mo maximum. Réponse : `data.image` (chemin à utiliser dans la commande
ou le produit, accessible à `http://serveur` + chemin).

### Administration (rôle admin)

| Méthode | Route | Description |
|---|---|---|
| POST | /api/admin/produits | ajouter un produit |
| PUT | /api/admin/produits/:id | modifier un produit |
| DELETE | /api/admin/produits/:id | supprimer un produit |
| GET | /api/admin/commandes | toutes les commandes (?statut=...) |
| GET | /api/admin/commandes/:id | détail d'une commande |
| PATCH | /api/admin/commandes/:id/statut | corps : { "statut": "..." } |
| GET | /api/admin/dashboard | statistiques |

Règles produit : T-shirts = au moins une couleur et une taille.
Mugs et sacs = une seule couleur, aucune taille. L'image est un chemin
`assets/images/...` ou une image envoyée via /api/uploads/produit.

## Structure

    backend/
      config/        connexion PostgreSQL
      controllers/   logique des routes
      middleware/    authentification et rôles
      routes/        définition des routes
      utils/         fonctions communes
      uploads/       images envoyées (ignoré par Git)
      server.js