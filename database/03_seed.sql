BEGIN;

INSERT INTO categories (nom)
VALUES
    ('T-shirts'),
    ('Mugs'),
    ('Sacs');

INSERT INTO couleurs (nom)
VALUES
    ('Noir'),
    ('Marron chocolat'),
    ('Bleu marine'),
    ('Vert sapin'),
    ('Rose poudré'),
    ('Lavande'),
    ('Bleu ciel'),
    ('Vert sauge');

INSERT INTO tailles (nom)
VALUES
    ('S'),
    ('M'),
    ('L'),
    ('XL');

INSERT INTO produits (
    categorie_id, nom, description, prix,
    stock, disponible, image, matiere, coupe
)
VALUES
(
    (SELECT id FROM categories WHERE nom = 'T-shirts'),
    'T-shirt Classique', '', 99.00, 30, TRUE,
    'assets/images/produits/T-shirt_classique.png',
    'Coton', 'Classique'
),
(
    (SELECT id FROM categories WHERE nom = 'T-shirts'),
    'T-shirt Oversize', '', 119.00, 30, TRUE,
    'assets/images/produits/T-shirt_oversize.png',
    'Coton', 'Oversize'
),
(
    (SELECT id FROM categories WHERE nom = 'T-shirts'),
    'T-shirt Manches longues', '', 129.00, 30, TRUE,
    'assets/images/produits/T-shirt_manches_longues.png',
    'Coton', 'Manches longues'
),
(
    (SELECT id FROM categories WHERE nom = 'T-shirts'),
    'T-shirt Ajusté', '', 99.00, 30, TRUE,
    'assets/images/produits/T-shirt_ajuste.png',
    'Coton', 'Ajusté'
);

INSERT INTO produits (
    categorie_id, nom, description, prix,
    stock, disponible, image, matiere
)
SELECT
    c.id,
    'Mug ' || v.couleur,
    '',
    49.00,
    20,
    TRUE,
    'assets/images/produits/Mug_' || v.fichier || '.webp',
    'Verre'
FROM categories c
CROSS JOIN (
    VALUES
        ('Noir', 'Noir'),
        ('Marron chocolat', 'Marron_chocolat'),
        ('Bleu marine', 'Bleu_marine'),
        ('Vert sapin', 'Vert_sapin'),
        ('Rose poudré', 'Rose_poudre'),
        ('Lavande', 'Lavande'),
        ('Bleu ciel', 'Bleu_ciel'),
        ('Vert sauge', 'Vert_sauge')
) AS v(couleur, fichier)
WHERE c.nom = 'Mugs';

INSERT INTO produits (
    categorie_id, nom, description, prix,
    stock, disponible, image, matiere
)
SELECT
    c.id,
    'Sac ' || v.couleur,
    '',
    149.00,
    20,
    TRUE,
    'assets/images/produits/Sac_' || v.fichier || '.webp',
    'Toile'
FROM categories c
CROSS JOIN (
    VALUES
        ('Noir', 'Noir'),
        ('Marron chocolat', 'Marron_chocolat'),
        ('Bleu marine', 'Bleu_marine'),
        ('Vert sapin', 'Vert_sapin'),
        ('Rose poudré', 'Rose_poudre'),
        ('Lavande', 'Lavande'),
        ('Bleu ciel', 'Bleu_ciel'),
        ('Vert sauge', 'Vert_sauge')
) AS v(couleur, fichier)
WHERE c.nom = 'Sacs';

INSERT INTO produit_couleurs (produit_id, couleur_id)
SELECT p.id, co.id
FROM produits p
JOIN categories c ON p.categorie_id = c.id
CROSS JOIN couleurs co
WHERE c.nom = 'T-shirts'
AND co.nom IN (
    'Noir',
    'Lavande',
    'Vert sauge',
    'Rose poudré'
);

INSERT INTO produit_couleurs (produit_id, couleur_id)
SELECT p.id, co.id
FROM produits p
JOIN categories c ON p.categorie_id = c.id
JOIN couleurs co ON p.nom = 'Mug ' || co.nom
WHERE c.nom = 'Mugs';

INSERT INTO produit_couleurs (produit_id, couleur_id)
SELECT p.id, co.id
FROM produits p
JOIN categories c ON p.categorie_id = c.id
JOIN couleurs co ON p.nom = 'Sac ' || co.nom
WHERE c.nom = 'Sacs';

INSERT INTO produit_tailles (produit_id, taille_id)
SELECT p.id, t.id
FROM produits p
JOIN categories c ON p.categorie_id = c.id
CROSS JOIN tailles t
WHERE c.nom = 'T-shirts';

COMMIT;
