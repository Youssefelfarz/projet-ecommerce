const pool = require('../config/db');
const { SELECT_PRODUITS, formatProduit } = require('./produitController');

function listeUnique(valeurs) {
    if (!Array.isArray(valeurs)) {
        return [];
    }

    const nettoyees = valeurs
        .map((valeur) => String(valeur).trim())
        .filter((valeur) => valeur !== '');

    return [...new Set(nettoyees)];
}

function texteOptionnel(valeur, maximum) {
    const texte = String(valeur || '').trim();

    if (texte.length > maximum) {
        return { erreur: true };
    }

    return { texte: texte || null };
}

function validerProduit(body) {
    const nom = String(body.nom || '').trim();
    const categorie = String(body.categorie || '').trim();
    const description = String(body.description || '').trim();
    const prix = Number(body.prix);
    const stock = body.stock === undefined ? 0 : Number(body.stock);
    const disponible = body.disponible === undefined ? true : body.disponible;

    if (!nom || nom.length > 150) {
        return { error: 'Nom invalide' };
    }

    if (!categorie) {
        return { error: 'Categorie obligatoire' };
    }

    if (!Number.isFinite(prix) || prix <= 0 || prix > 99999999) {
        return { error: 'Prix invalide' };
    }

    if (!Number.isInteger(stock) || stock < 0 || stock > 1000000) {
        return { error: 'Stock invalide' };
    }

    if (typeof disponible !== 'boolean') {
        return { error: 'Disponibilite invalide' };
    }

    const matiere = texteOptionnel(body.matiere, 100);
    const coupe = texteOptionnel(body.coupe, 100);
    const image = texteOptionnel(body.imageAsset, 500);

    if (matiere.erreur || coupe.erreur || image.erreur) {
        return { error: 'Matiere, coupe ou image trop longue' };
    }
    if (image.texte
    && (image.texte.includes('..')
        || !/^(assets\/images\/[\w\-./]+|\/uploads\/produits\/p-[0-9a-f-]{36}\.(png|jpg|webp))$/.test(image.texte))) {
        return { error: 'Image invalide' };
    }

    let couleurs = listeUnique(body.couleurs);

    if (couleurs.length === 0 && body.couleur) {
        couleurs = listeUnique([body.couleur]);
    }

    const tailles = listeUnique(body.tailles);

    if (categorie === 'T-shirts') {
        if (couleurs.length < 1 || tailles.length < 1) {
            return { error: 'Un T-shirt a besoin de couleurs et de tailles' };
        }
    } else if (couleurs.length !== 1 || tailles.length !== 0) {
        return { error: 'Ce produit a une couleur fixe et aucune taille' };
    }

    return {
        value: {
            nom,
            categorie,
            description,
            prix: Math.round(prix * 100) / 100,
            stock,
            disponible,
            image: image.texte,
            matiere: matiere.texte,
            coupe: coupe.texte,
            couleurs,
            tailles
        }
    };
}

async function trouverIdsCouleurs(client, noms) {
    if (noms.length === 0) {
        return [];
    }

    const result = await client.query(
        'SELECT id FROM couleurs WHERE nom = ANY($1::text[])',
        [noms]
    );

    return result.rows.length === noms.length
        ? result.rows.map((row) => row.id)
        : null;
}

async function trouverIdsTailles(client, noms) {
    if (noms.length === 0) {
        return [];
    }

    const result = await client.query(
        'SELECT id FROM tailles WHERE nom = ANY($1::text[])',
        [noms]
    );

    return result.rows.length === noms.length
        ? result.rows.map((row) => row.id)
        : null;
}

exports.createProduit = async (req, res) => {
    const { error, value } = validerProduit(req.body);

    if (error) {
        return res.status(400).json({
            success: false,
            message: error
        });
    }

    const client = await pool.connect();

    try {
        await client.query('BEGIN');

        const categorie = await client.query(
            'SELECT id FROM categories WHERE nom = $1',
            [value.categorie]
        );

        if (categorie.rows.length === 0) {
            await client.query('ROLLBACK');
            return res.status(400).json({
                success: false,
                message: 'Categorie inconnue'
            });
        }

        const couleurIds = await trouverIdsCouleurs(client, value.couleurs);
        const tailleIds = await trouverIdsTailles(client, value.tailles);

        if (!couleurIds || !tailleIds) {
            await client.query('ROLLBACK');
            return res.status(400).json({
                success: false,
                message: 'Couleur ou taille inconnue'
            });
        }

        const insertion = await client.query(
            `INSERT INTO produits
                (categorie_id, nom, description, prix, stock,
                 disponible, image, matiere, coupe)
             VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9)
             RETURNING id`,
            [
                categorie.rows[0].id,
                value.nom,
                value.description,
                value.prix,
                value.stock,
                value.disponible,
                value.image,
                value.matiere,
                value.coupe
            ]
        );

        const produitId = insertion.rows[0].id;

        await client.query(
            `INSERT INTO produit_couleurs (produit_id, couleur_id)
             SELECT $1, UNNEST($2::int[])`,
            [produitId, couleurIds]
        );

        if (tailleIds.length > 0) {
            await client.query(
                `INSERT INTO produit_tailles (produit_id, taille_id)
                 SELECT $1, UNNEST($2::int[])`,
                [produitId, tailleIds]
            );
        }

        const resultat = await client.query(
            `${SELECT_PRODUITS} WHERE p.id = $1`,
            [produitId]
        );

        await client.query('COMMIT');

        res.status(201).json({
            success: true,
            data: {
                produit: formatProduit(resultat.rows[0])
            }
        });
    } catch (erreur) {
        await client.query('ROLLBACK');
        console.error(erreur.message);
        res.status(500).json({
            success: false,
            message: 'Erreur du serveur'
        });
    } finally {
        client.release();
    }
};
async function resoudreReferences(client, value) {
    const categorie = await client.query(
        'SELECT id FROM categories WHERE nom = $1',
        [value.categorie]
    );

    if (categorie.rows.length === 0) {
        return { error: 'Categorie inconnue' };
    }

    const couleurIds = await trouverIdsCouleurs(client, value.couleurs);
    const tailleIds = await trouverIdsTailles(client, value.tailles);

    if (!couleurIds || !tailleIds) {
        return { error: 'Couleur ou taille inconnue' };
    }

    return {
        categorieId: categorie.rows[0].id,
        couleurIds,
        tailleIds
    };
}

function lireIdProduit(req) {
    const id = Number(req.params.id);
    return Number.isInteger(id) && id > 0 ? id : null;
}

exports.updateProduit = async (req, res) => {
    const id = lireIdProduit(req);

    if (!id) {
        return res.status(400).json({
            success: false,
            message: 'Identifiant invalide'
        });
    }

    const { error, value } = validerProduit(req.body);

    if (error) {
        return res.status(400).json({
            success: false,
            message: error
        });
    }

    const client = await pool.connect();

    try {
        await client.query('BEGIN');

        const verrou = await client.query(
            'SELECT id FROM produits WHERE id = $1 FOR UPDATE',
            [id]
        );

        if (verrou.rows.length === 0) {
            await client.query('ROLLBACK');
            return res.status(404).json({
                success: false,
                message: 'Produit introuvable'
            });
        }

        const references = await resoudreReferences(client, value);

        if (references.error) {
            await client.query('ROLLBACK');
            return res.status(400).json({
                success: false,
                message: references.error
            });
        }

        await client.query(
            `UPDATE produits
             SET categorie_id = $1, nom = $2, description = $3,
                 prix = $4, stock = $5, disponible = $6,
                 image = $7, matiere = $8, coupe = $9
             WHERE id = $10`,
            [
                references.categorieId,
                value.nom,
                value.description,
                value.prix,
                value.stock,
                value.disponible,
                value.image,
                value.matiere,
                value.coupe,
                id
            ]
        );

        await client.query(
            'DELETE FROM produit_couleurs WHERE produit_id = $1',
            [id]
        );
        await client.query(
            'DELETE FROM produit_tailles WHERE produit_id = $1',
            [id]
        );

        await client.query(
            `INSERT INTO produit_couleurs (produit_id, couleur_id)
             SELECT $1, UNNEST($2::int[])`,
            [id, references.couleurIds]
        );

        if (references.tailleIds.length > 0) {
            await client.query(
                `INSERT INTO produit_tailles (produit_id, taille_id)
                 SELECT $1, UNNEST($2::int[])`,
                [id, references.tailleIds]
            );
        }

        const resultat = await client.query(
            `${SELECT_PRODUITS} WHERE p.id = $1`,
            [id]
        );

        await client.query('COMMIT');

        res.json({
            success: true,
            data: {
                produit: formatProduit(resultat.rows[0])
            }
        });
    } catch (erreur) {
        await client.query('ROLLBACK');
        console.error(erreur.message);
        res.status(500).json({
            success: false,
            message: 'Erreur du serveur'
        });
    } finally {
        client.release();
    }
};

exports.deleteProduit = async (req, res) => {
    const id = lireIdProduit(req);

    if (!id) {
        return res.status(400).json({
            success: false,
            message: 'Identifiant invalide'
        });
    }

    try {
        const result = await pool.query(
            'DELETE FROM produits WHERE id = $1 RETURNING id',
            [id]
        );

        if (result.rows.length === 0) {
            return res.status(404).json({
                success: false,
                message: 'Produit introuvable'
            });
        }

        res.json({
            success: true,
            data: {
                id: result.rows[0].id
            }
        });
    } catch (erreur) {
        console.error(erreur.message);
        res.status(500).json({
            success: false,
            message: 'Erreur du serveur'
        });
    }
};