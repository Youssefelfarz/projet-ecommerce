BEGIN;

DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM pg_roles
        WHERE rolname = 'ecommerce_app'
    ) THEN
        CREATE ROLE ecommerce_app LOGIN
        NOSUPERUSER NOCREATEDB NOCREATEROLE;
    END IF;
END;
$$;

GRANT CONNECT ON DATABASE projet_ecommerce
TO ecommerce_app;

REVOKE CREATE ON SCHEMA public FROM PUBLIC;

GRANT USAGE ON SCHEMA public
TO ecommerce_app;

GRANT SELECT ON ALL TABLES IN SCHEMA public
TO ecommerce_app;

GRANT INSERT (nom, email, mot_de_passe_hash, telephone, adresse)
ON utilisateurs TO ecommerce_app;

GRANT UPDATE (nom, email, mot_de_passe_hash, telephone, adresse)
ON utilisateurs TO ecommerce_app;

GRANT INSERT, UPDATE, DELETE
ON produits TO ecommerce_app;

GRANT INSERT, DELETE
ON produit_couleurs, produit_tailles
TO ecommerce_app;

GRANT USAGE, SELECT
ON SEQUENCE utilisateurs_id_seq, produits_id_seq
TO ecommerce_app;

ALTER FUNCTION creer_commande(INTEGER, TEXT, TEXT, TEXT, JSONB)
SECURITY DEFINER;

ALTER FUNCTION annuler_commande(INTEGER)
SECURITY DEFINER;

ALTER FUNCTION modifier_statut_commande(INTEGER, VARCHAR)
SECURITY DEFINER;

ALTER FUNCTION creer_commande(INTEGER, TEXT, TEXT, TEXT, JSONB)
SET search_path = pg_catalog, public, pg_temp;

ALTER FUNCTION annuler_commande(INTEGER)
SET search_path = pg_catalog, public, pg_temp;

ALTER FUNCTION modifier_statut_commande(INTEGER, VARCHAR)
SET search_path = pg_catalog, public, pg_temp;

REVOKE ALL ON FUNCTION calculer_total_commande(INTEGER)
FROM PUBLIC;

REVOKE ALL ON FUNCTION creer_commande(INTEGER, TEXT, TEXT, TEXT, JSONB)
FROM PUBLIC;

REVOKE ALL ON FUNCTION annuler_commande(INTEGER)
FROM PUBLIC;

REVOKE ALL ON FUNCTION modifier_statut_commande(INTEGER, VARCHAR)
FROM PUBLIC;

GRANT EXECUTE ON FUNCTION calculer_total_commande(INTEGER)
TO ecommerce_app;

GRANT EXECUTE ON FUNCTION creer_commande(INTEGER, TEXT, TEXT, TEXT, JSONB)
TO ecommerce_app;

GRANT EXECUTE ON FUNCTION annuler_commande(INTEGER)
TO ecommerce_app;

GRANT EXECUTE ON FUNCTION modifier_statut_commande(INTEGER, VARCHAR)
TO ecommerce_app;

COMMIT;