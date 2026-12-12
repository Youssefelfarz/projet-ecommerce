BEGIN;

DO $$
DECLARE
    v_client_id INTEGER;
    v_client2_id INTEGER;
    v_tshirt_id INTEGER;
    v_mug_id INTEGER;
    v_commande_id INTEGER;
    v_commande2_id INTEGER;
    v_stock_tshirt INTEGER;
    v_stock_mug INTEGER;
    v_stock_avant INTEGER;
    v_nombre_commandes INTEGER;
    v_rejete BOOLEAN;
BEGIN
    SELECT id, stock
    INTO STRICT v_tshirt_id, v_stock_tshirt
    FROM produits
    WHERE nom = 'T-shirt Classique';

    SELECT id, stock
    INTO STRICT v_mug_id, v_stock_mug
    FROM produits
    WHERE nom = 'Mug Noir';

    INSERT INTO utilisateurs (
        nom, email, mot_de_passe_hash,
        telephone, adresse, role
    )
    VALUES (
        'Client Test',
        'test.database@example.com',
        'TEST_ONLY_NOT_A_REAL_HASH',
        '0612345678',
        'Rabat, Maroc',
        'client'
    )
    RETURNING id INTO v_client_id;

    INSERT INTO utilisateurs (
        nom, email, mot_de_passe_hash, role
    )
    VALUES (
        'Client Test 2',
        'test.database2@example.com',
        'TEST_ONLY_NOT_A_REAL_HASH',
        'client'
    )
    RETURNING id INTO v_client2_id;

    RAISE NOTICE 'TEST 01 : OK - Creation client';

    v_commande_id := creer_commande(
        v_client_id,
        'Client Test',
        '0612345678',
        'Rabat, Maroc',
        jsonb_build_array(
            jsonb_build_object(
                'produit_id', v_tshirt_id,
                'quantite', 2,
                'couleur', 'Noir',
                'taille', 'M',
                'texte_personnalise', 'Hello World'
            ),
            jsonb_build_object(
                'produit_id', v_mug_id,
                'quantite', 1,
                'couleur', 'Noir',
                'image_personnalisee', 'test/image.png'
            )
        )
    );

    IF NOT EXISTS (
        SELECT 1 FROM commandes
        WHERE id = v_commande_id
        AND statut = 'En attente'
    ) THEN
        RAISE EXCEPTION 'TEST 02 : ECHEC';
    END IF;

    RAISE NOTICE 'TEST 02 : OK - Creation commande';

    IF (SELECT total FROM commandes
        WHERE id = v_commande_id) <> 247
        OR calculer_total_commande(v_commande_id) <> 247 THEN
        RAISE EXCEPTION 'TEST 03 : ECHEC';
    END IF;

    RAISE NOTICE 'TEST 03 : OK - Total 247 MAD';

    IF (SELECT stock FROM produits
        WHERE id = v_tshirt_id) <> v_stock_tshirt - 2
        OR (SELECT stock FROM produits
        WHERE id = v_mug_id) <> v_stock_mug - 1 THEN
        RAISE EXCEPTION 'TEST 04 : ECHEC';
    END IF;

    RAISE NOTICE 'TEST 04 : OK - Deduction du stock';

    IF NOT EXISTS (
        SELECT 1 FROM lignes_commande
        WHERE commande_id = v_commande_id
        AND produit_id = v_tshirt_id
        AND texte_personnalise = 'Hello World'
    ) OR NOT EXISTS (
        SELECT 1 FROM lignes_commande
        WHERE commande_id = v_commande_id
        AND produit_id = v_mug_id
        AND image_personnalisee = 'test/image.png'
    ) THEN
        RAISE EXCEPTION 'TEST 05 : ECHEC';
    END IF;

    RAISE NOTICE 'TEST 05 : OK - Personnalisation';

    v_rejete := FALSE;

    BEGIN
        PERFORM creer_commande(
            v_client_id, 'Client Test',
            '0612345678', 'Rabat, Maroc',
            jsonb_build_array(
                jsonb_build_object(
                    'produit_id', v_tshirt_id,
                    'quantite', v_stock_tshirt + 1,
                    'couleur', 'Noir',
                    'taille', 'M'
                )
            )
        );
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM NOT LIKE 'Stock insuffisant%' THEN
            RAISE;
        END IF;
        v_rejete := TRUE;
    END;

    IF NOT v_rejete THEN
        RAISE EXCEPTION 'TEST 06 : ECHEC';
    END IF;

    RAISE NOTICE 'TEST 06 : OK - Stock insuffisant';

    v_rejete := FALSE;

    BEGIN
        PERFORM creer_commande(
            v_client_id, 'Client Test',
            '0612345678', 'Rabat, Maroc',
            jsonb_build_array(
                jsonb_build_object(
                    'produit_id', v_tshirt_id,
                    'quantite', -2,
                    'couleur', 'Noir',
                    'taille', 'M'
                )
            )
        );
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM <> 'Quantite invalide' THEN
            RAISE;
        END IF;
        v_rejete := TRUE;
    END;

    IF NOT v_rejete THEN
        RAISE EXCEPTION 'TEST 07 : ECHEC';
    END IF;

    RAISE NOTICE 'TEST 07 : OK - Quantite invalide';

    v_rejete := FALSE;

    BEGIN
        PERFORM creer_commande(
            v_client_id, 'Client Test',
            '0612345678', 'Rabat, Maroc',
            jsonb_build_array(
                jsonb_build_object(
                    'produit_id', v_tshirt_id,
                    'quantite', 1,
                    'couleur', 'Orange',
                    'taille', 'M'
                )
            )
        );
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM NOT LIKE 'Couleur invalide%' THEN
            RAISE;
        END IF;
        v_rejete := TRUE;
    END;

    IF NOT v_rejete THEN
        RAISE EXCEPTION 'TEST 08 : ECHEC';
    END IF;

    RAISE NOTICE 'TEST 08 : OK - Couleur invalide';

    v_rejete := FALSE;

    BEGIN
        PERFORM creer_commande(
            v_client_id, 'Client Test',
            '0612345678', 'Rabat, Maroc',
            jsonb_build_array(
                jsonb_build_object(
                    'produit_id', v_tshirt_id,
                    'quantite', 1,
                    'couleur', 'Noir',
                    'taille', 'XXXL'
                )
            )
        );
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM NOT LIKE 'Taille invalide%' THEN
            RAISE;
        END IF;
        v_rejete := TRUE;
    END;

    IF NOT v_rejete THEN
        RAISE EXCEPTION 'TEST 09 : ECHEC';
    END IF;

    RAISE NOTICE 'TEST 09 : OK - Taille invalide';

    v_rejete := FALSE;

    BEGIN
        PERFORM creer_commande(
            v_client_id, 'Client Test',
            '0612345678', 'Rabat, Maroc',
            '[]'::JSONB
        );
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM <> 'Le panier est vide' THEN
            RAISE;
        END IF;
        v_rejete := TRUE;
    END;

    IF NOT v_rejete THEN
        RAISE EXCEPTION 'TEST 10 : ECHEC';
    END IF;

    RAISE NOTICE 'TEST 10 : OK - Panier vide';

    PERFORM annuler_commande(v_commande_id);

    IF (SELECT statut FROM commandes
        WHERE id = v_commande_id) <> 'Annulée'
        OR (SELECT stock FROM produits
        WHERE id = v_tshirt_id) <> v_stock_tshirt
        OR (SELECT stock FROM produits
        WHERE id = v_mug_id) <> v_stock_mug THEN
        RAISE EXCEPTION 'TEST 11 : ECHEC';
    END IF;

    RAISE NOTICE 'TEST 11 : OK - Annulation et restauration';

    PERFORM annuler_commande(v_commande_id);

    IF (SELECT stock FROM produits
        WHERE id = v_tshirt_id) <> v_stock_tshirt
        OR (SELECT stock FROM produits
        WHERE id = v_mug_id) <> v_stock_mug THEN
        RAISE EXCEPTION 'TEST 12 : ECHEC';
    END IF;

    RAISE NOTICE 'TEST 12 : OK - Double annulation';

    v_rejete := FALSE;

    BEGIN
        PERFORM modifier_statut_commande(
            v_commande_id, 'En attente'
        );
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM <> 'Cette commande est terminee' THEN
            RAISE;
        END IF;
        v_rejete := TRUE;
    END;

    IF NOT v_rejete THEN
        RAISE EXCEPTION 'TEST 13 : ECHEC';
    END IF;

    RAISE NOTICE 'TEST 13 : OK - Reactivation interdite';

    v_commande2_id := creer_commande(
        v_client_id, 'Client Test',
        '0612345678', 'Rabat, Maroc',
        jsonb_build_array(
            jsonb_build_object(
                'produit_id', v_tshirt_id,
                'quantite', 1,
                'couleur', 'Lavande',
                'taille', 'L'
            )
        )
    );

    PERFORM modifier_statut_commande(
        v_commande2_id, 'En préparation'
    );

    PERFORM modifier_statut_commande(
        v_commande2_id, 'Expédiée'
    );

    IF (SELECT statut FROM commandes
        WHERE id = v_commande2_id) <> 'Expédiée' THEN
        RAISE EXCEPTION 'TEST 14 : ECHEC';
    END IF;

    RAISE NOTICE 'TEST 14 : OK - Modification statut';

    v_rejete := FALSE;

    BEGIN
        PERFORM annuler_commande(v_commande2_id);
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM <> 'Cette commande ne peut pas etre annulee' THEN
            RAISE;
        END IF;
        v_rejete := TRUE;
    END;

    IF NOT v_rejete THEN
        RAISE EXCEPTION 'TEST 15 : ECHEC';
    END IF;

    RAISE NOTICE 'TEST 15 : OK - Annulation expedition interdite';

    IF (SELECT COUNT(*) FROM commandes
        WHERE utilisateur_id = v_client_id) <> 2
        OR EXISTS (
            SELECT 1 FROM commandes
            WHERE utilisateur_id = v_client2_id
        ) THEN
        RAISE EXCEPTION 'TEST 16 : ECHEC';
    END IF;

    RAISE NOTICE 'TEST 16 : OK - Association client commande';

    UPDATE produits
    SET prix = 150
    WHERE id = v_tshirt_id;

    IF (SELECT prix_unitaire FROM lignes_commande
        WHERE commande_id = v_commande2_id
        AND produit_id = v_tshirt_id) <> 99
        OR calculer_total_commande(v_commande_id) <> 247 THEN
        RAISE EXCEPTION 'TEST 17 : ECHEC';
    END IF;

    RAISE NOTICE 'TEST 17 : OK - Prix historique conserve';

    SELECT stock INTO v_stock_avant
    FROM produits
    WHERE id = v_tshirt_id;

    SELECT COUNT(*) INTO v_nombre_commandes
    FROM commandes;

    v_rejete := FALSE;

    BEGIN
        PERFORM creer_commande(
            v_client_id, 'Client Test',
            '0612345678', 'Rabat, Maroc',
            jsonb_build_array(
                jsonb_build_object(
                    'produit_id', v_tshirt_id,
                    'quantite', v_stock_avant,
                    'couleur', 'Noir',
                    'taille', 'M'
                ),
                jsonb_build_object(
                    'produit_id', v_tshirt_id,
                    'quantite', 1,
                    'couleur', 'Lavande',
                    'taille', 'L'
                )
            )
        );
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM NOT LIKE 'Stock insuffisant%' THEN
            RAISE;
        END IF;
        v_rejete := TRUE;
    END;

    IF NOT v_rejete
        OR (SELECT stock FROM produits
        WHERE id = v_tshirt_id) <> v_stock_avant
        OR (SELECT COUNT(*) FROM commandes)
            <> v_nombre_commandes THEN
        RAISE EXCEPTION 'TEST 18 : ECHEC';
    END IF;

    RAISE NOTICE 'TEST 18 : OK - Stock cumule et rollback';

    RAISE NOTICE '18/18 TESTS REUSSIS';
END;
$$;

ROLLBACK;
