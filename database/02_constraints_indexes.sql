BEGIN;

ALTER TABLE utilisateurs
ADD CONSTRAINT chk_utilisateurs_email
CHECK (email ~ '^[^@\s]+@[^@\s]+\.[^@\s]+$');

ALTER TABLE utilisateurs
ADD CONSTRAINT chk_utilisateurs_password
CHECK (TRIM(mot_de_passe_hash) <> '');

ALTER TABLE categories
ADD CONSTRAINT chk_categories_nom
CHECK (TRIM(nom) <> '');

ALTER TABLE couleurs
ADD CONSTRAINT chk_couleurs_nom
CHECK (TRIM(nom) <> '');

ALTER TABLE tailles
ADD CONSTRAINT chk_tailles_nom
CHECK (TRIM(nom) <> '');

ALTER TABLE produits
ADD CONSTRAINT chk_produits_prix_fini
CHECK (prix <> 'NaN'::NUMERIC);

ALTER TABLE commandes
ADD CONSTRAINT chk_commandes_nom_client
CHECK (TRIM(nom_client) <> '');

ALTER TABLE commandes
ADD CONSTRAINT chk_commandes_telephone
CHECK (telephone ~ '^\+?[0-9]{8,15}$');

ALTER TABLE commandes
ADD CONSTRAINT chk_commandes_adresse
CHECK (TRIM(adresse) <> '');

ALTER TABLE commandes
ADD CONSTRAINT chk_commandes_total_fini
CHECK (total <> 'NaN'::NUMERIC);

ALTER TABLE lignes_commande
ADD CONSTRAINT chk_lignes_nom_produit
CHECK (TRIM(nom_produit) <> '');

ALTER TABLE lignes_commande
ADD CONSTRAINT chk_lignes_prix_fini
CHECK (prix_unitaire <> 'NaN'::NUMERIC);

CREATE INDEX idx_produits_categorie
ON produits(categorie_id);

CREATE INDEX idx_produits_nom
ON produits(LOWER(nom));

CREATE INDEX idx_produits_disponibles
ON produits(categorie_id)
WHERE disponible = TRUE AND stock > 0;

CREATE INDEX idx_commandes_utilisateur_date
ON commandes(utilisateur_id, date_commande DESC);

CREATE INDEX idx_commandes_statut
ON commandes(statut);

CREATE INDEX idx_commandes_date
ON commandes(date_commande DESC);

CREATE INDEX idx_lignes_commande
ON lignes_commande(commande_id);

CREATE INDEX idx_lignes_produit
ON lignes_commande(produit_id);

CREATE INDEX idx_produit_couleurs_couleur
ON produit_couleurs(couleur_id);

CREATE INDEX idx_produit_tailles_taille
ON produit_tailles(taille_id);

COMMIT;
