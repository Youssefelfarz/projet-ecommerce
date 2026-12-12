BEGIN;

CREATE OR REPLACE FUNCTION calculer_total_commande(
    p_commande_id INTEGER
)
RETURNS NUMERIC
LANGUAGE SQL
AS $$
    SELECT COALESCE(SUM(prix_unitaire * quantite), 0)
    FROM lignes_commande
    WHERE commande_id = p_commande_id;
$$;

CREATE OR REPLACE FUNCTION creer_commande(
    p_utilisateur_id INTEGER,
    p_nom_client TEXT,
    p_telephone TEXT,
    p_adresse TEXT,
    p_lignes JSONB
)
RETURNS INTEGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_commande_id INTEGER;
    v_ligne JSONB;
    v_produit RECORD;
    v_produit_id INTEGER;
    v_quantite INTEGER;
    v_couleur TEXT;
    v_taille TEXT;
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM utilisateurs
        WHERE id = p_utilisateur_id
        AND role = 'client'
    ) THEN
        RAISE EXCEPTION 'Client invalide';
    END IF;

    IF p_lignes IS NULL
       OR jsonb_typeof(p_lignes) <> 'array' THEN
        RAISE EXCEPTION 'Panier invalide';
    END IF;

    IF jsonb_array_length(p_lignes) = 0 THEN
        RAISE EXCEPTION 'Le panier est vide';
    END IF;

    PERFORM id
    FROM produits
    WHERE id IN (
        SELECT (element->>'produit_id')::INTEGER
        FROM jsonb_array_elements(p_lignes) AS element
    )
    ORDER BY id
    FOR UPDATE;

    INSERT INTO commandes (
        utilisateur_id,
        nom_client,
        telephone,
        adresse
    )
    VALUES (
        p_utilisateur_id,
        p_nom_client,
        p_telephone,
        p_adresse
    )
    RETURNING id INTO v_commande_id;

    FOR v_ligne IN
        SELECT value
        FROM jsonb_array_elements(p_lignes)
    LOOP
        v_produit_id := (v_ligne->>'produit_id')::INTEGER;
        v_quantite := (v_ligne->>'quantite')::INTEGER;
        v_couleur := NULLIF(TRIM(v_ligne->>'couleur'), '');
        v_taille := NULLIF(TRIM(v_ligne->>'taille'), '');

        IF v_quantite IS NULL OR v_quantite <= 0 THEN
            RAISE EXCEPTION 'Quantite invalide';
        END IF;

        SELECT p.*, c.nom AS categorie
        INTO v_produit
        FROM produits p
        JOIN categories c ON p.categorie_id = c.id
        WHERE p.id = v_produit_id;

        IF NOT FOUND THEN
            RAISE EXCEPTION 'Produit inexistant';
        END IF;

        IF NOT v_produit.disponible THEN
            RAISE EXCEPTION 'Produit indisponible : %',
                v_produit.nom;
        END IF;

        IF v_produit.stock < v_quantite THEN
            RAISE EXCEPTION 'Stock insuffisant : %',
                v_produit.nom;
        END IF;

        IF v_couleur IS NULL OR NOT EXISTS (
            SELECT 1
            FROM produit_couleurs pc
            JOIN couleurs co ON pc.couleur_id = co.id
            WHERE pc.produit_id = v_produit_id
            AND co.nom = v_couleur
        ) THEN
            RAISE EXCEPTION 'Couleur invalide : %',
                v_produit.nom;
        END IF;

        IF EXISTS (
            SELECT 1
            FROM produit_tailles
            WHERE produit_id = v_produit_id
        ) THEN
            IF v_taille IS NULL OR NOT EXISTS (
                SELECT 1
                FROM produit_tailles pt
                JOIN tailles t ON pt.taille_id = t.id
                WHERE pt.produit_id = v_produit_id
                AND t.nom = v_taille
            ) THEN
                RAISE EXCEPTION 'Taille invalide : %',
                    v_produit.nom;
            END IF;
        ELSIF v_taille IS NOT NULL THEN
            RAISE EXCEPTION 'Ce produit ne possede pas de taille';
        END IF;

        INSERT INTO lignes_commande (
            commande_id,
            produit_id,
            nom_produit,
            categorie,
            prix_unitaire,
            quantite,
            couleur,
            taille,
            image_produit,
            texte_personnalise,
            image_personnalisee
        )
        VALUES (
            v_commande_id,
            v_produit_id,
            v_produit.nom,
            v_produit.categorie,
            v_produit.prix,
            v_quantite,
            v_couleur,
            v_taille,
            v_produit.image,
            NULLIF(TRIM(v_ligne->>'texte_personnalise'), ''),
            NULLIF(TRIM(v_ligne->>'image_personnalisee'), '')
        );

        UPDATE produits
        SET stock = stock - v_quantite
        WHERE id = v_produit_id;

    END LOOP;

    UPDATE commandes
    SET total = calculer_total_commande(v_commande_id)
    WHERE id = v_commande_id;

    RETURN v_commande_id;
END;
$$;

CREATE OR REPLACE FUNCTION annuler_commande(
    p_commande_id INTEGER
)
RETURNS VOID
LANGUAGE plpgsql
AS $$
DECLARE
    v_statut VARCHAR(30);
BEGIN
    SELECT statut
    INTO v_statut
    FROM commandes
    WHERE id = p_commande_id
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Commande inexistante';
    END IF;

    IF v_statut = 'Annulée' THEN
        RETURN;
    END IF;

    IF v_statut NOT IN ('En attente', 'En préparation') THEN
        RAISE EXCEPTION 'Cette commande ne peut pas etre annulee';
    END IF;

    PERFORM id
    FROM produits
    WHERE id IN (
        SELECT produit_id
        FROM lignes_commande
        WHERE commande_id = p_commande_id
    )
    ORDER BY id
    FOR UPDATE;

    UPDATE produits p
    SET stock = p.stock + lc.quantite_totale
    FROM (
        SELECT produit_id, SUM(quantite) AS quantite_totale
        FROM lignes_commande
        WHERE commande_id = p_commande_id
        GROUP BY produit_id
    ) lc
    WHERE p.id = lc.produit_id;

    UPDATE commandes
    SET statut = 'Annulée'
    WHERE id = p_commande_id;
END;
$$;

CREATE OR REPLACE FUNCTION modifier_statut_commande(
    p_commande_id INTEGER,
    p_nouveau_statut VARCHAR
)
RETURNS VOID
LANGUAGE plpgsql
AS $$
DECLARE
    v_statut VARCHAR(30);
BEGIN
    SELECT statut
    INTO v_statut
    FROM commandes
    WHERE id = p_commande_id
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Commande inexistante';
    END IF;

    IF p_nouveau_statut IS NULL OR p_nouveau_statut NOT IN (
        'En attente',
        'En préparation',
        'Expédiée',
        'Livrée',
        'Annulée'
    ) THEN
        RAISE EXCEPTION 'Statut invalide';
    END IF;

    IF v_statut = p_nouveau_statut THEN
        RETURN;
    END IF;

    IF v_statut IN ('Annulée', 'Livrée') THEN
        RAISE EXCEPTION 'Cette commande est terminee';
    END IF;

    IF p_nouveau_statut = 'Annulée' THEN
        PERFORM annuler_commande(p_commande_id);
        RETURN;
    END IF;

    IF NOT (
        (v_statut = 'En attente'
            AND p_nouveau_statut = 'En préparation')
        OR
        (v_statut = 'En préparation'
            AND p_nouveau_statut = 'Expédiée')
        OR
        (v_statut = 'Expédiée'
            AND p_nouveau_statut = 'Livrée')
    ) THEN
        RAISE EXCEPTION 'Transition de statut invalide';
    END IF;

    UPDATE commandes
    SET statut = p_nouveau_statut
    WHERE id = p_commande_id;
END;
$$;

COMMIT;
