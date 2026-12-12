BEGIN;

CREATE TABLE utilisateurs (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nom VARCHAR(150) NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    mot_de_passe_hash TEXT NOT NULL,
    telephone VARCHAR(20),
    adresse TEXT,
    role VARCHAR(20) NOT NULL DEFAULT 'client',
    date_creation TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CHECK (role IN ('client', 'admin')),
    CHECK (email = LOWER(TRIM(email))),
    CHECK (TRIM(nom) <> '')
);

CREATE TABLE categories (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nom VARCHAR(150) NOT NULL UNIQUE
);

CREATE TABLE couleurs (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nom VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE tailles (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nom VARCHAR(10) NOT NULL UNIQUE
);

CREATE TABLE produits (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    categorie_id INTEGER NOT NULL,
    nom VARCHAR(150) NOT NULL,
    description TEXT DEFAULT '',
    prix NUMERIC(10,2) NOT NULL,
    stock INTEGER NOT NULL DEFAULT 0,
    disponible BOOLEAN NOT NULL DEFAULT TRUE,
    image TEXT,
    matiere VARCHAR(100),
    coupe VARCHAR(100),
    FOREIGN KEY (categorie_id)
        REFERENCES categories(id)
        ON DELETE RESTRICT,
    CHECK (prix > 0),
    CHECK (stock >= 0),
    CHECK (TRIM(nom) <> '')
);

CREATE TABLE produit_couleurs (
    produit_id INTEGER NOT NULL,
    couleur_id INTEGER NOT NULL,
    PRIMARY KEY (produit_id, couleur_id),
    FOREIGN KEY (produit_id)
        REFERENCES produits(id)
        ON DELETE CASCADE,
    FOREIGN KEY (couleur_id)
        REFERENCES couleurs(id)
        ON DELETE RESTRICT
);

CREATE TABLE produit_tailles (
    produit_id INTEGER NOT NULL,
    taille_id INTEGER NOT NULL,
    PRIMARY KEY (produit_id, taille_id),
    FOREIGN KEY (produit_id)
        REFERENCES produits(id)
        ON DELETE CASCADE,
    FOREIGN KEY (taille_id)
        REFERENCES tailles(id)
        ON DELETE RESTRICT
);

CREATE TABLE commandes (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    utilisateur_id INTEGER NOT NULL,
    nom_client VARCHAR(150) NOT NULL,
    telephone VARCHAR(20) NOT NULL,
    adresse TEXT NOT NULL,
    date_commande TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    statut VARCHAR(30) NOT NULL DEFAULT 'En attente',
    total NUMERIC(12,2) NOT NULL DEFAULT 0,
    FOREIGN KEY (utilisateur_id)
        REFERENCES utilisateurs(id)
        ON DELETE RESTRICT,
    CHECK (total >= 0),
    CHECK (statut IN (
        'En attente',
        'En préparation',
        'Expédiée',
        'Livrée',
        'Annulée'
    ))
);

CREATE TABLE lignes_commande (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    commande_id INTEGER NOT NULL,
    produit_id INTEGER,
    nom_produit VARCHAR(150) NOT NULL,
    categorie VARCHAR(150) NOT NULL,
    prix_unitaire NUMERIC(10,2) NOT NULL,
    quantite INTEGER NOT NULL,
    couleur VARCHAR(50),
    taille VARCHAR(10),
    image_produit TEXT,
    texte_personnalise TEXT,
    image_personnalisee TEXT,
    FOREIGN KEY (commande_id)
        REFERENCES commandes(id)
        ON DELETE CASCADE,
    FOREIGN KEY (produit_id)
        REFERENCES produits(id)
        ON DELETE SET NULL,
    CHECK (prix_unitaire > 0),
    CHECK (quantite > 0)
);

COMMIT;
