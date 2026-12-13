const pool = require('../config/db');

const SELECT_PRODUITS = `
    SELECT p.id, p.nom, c.nom AS categorie, p.description, p.prix,
           p.image, p.stock, p.disponible, p.matiere, p.coupe,
           COALESCE((
               SELECT array_agg(co.nom ORDER BY co.id)
               FROM produit_couleurs pc
               JOIN couleurs co ON co.id = pc.couleur_id
               WHERE pc.produit_id = p.id
           ), '{}') AS couleurs,
           COALESCE((
               SELECT array_agg(t.nom ORDER BY t.id)
               FROM produit_tailles pt
               JOIN tailles t ON t.id = pt.taille_id
               WHERE pt.produit_id = p.id
           ), '{}') AS tailles
    FROM produits p
    JOIN categories c ON c.id = p.categorie_id
`;

function formatProduit(row) {
    const aDesTailles = row.tailles.length > 0;

    return {
        id: row.id,
        nom: row.nom,
        categorie: row.categorie,
        description: row.description || '',
        prix: Number(row.prix),
        imageAsset: row.image,
        stock: row.stock,
        disponible: row.disponible,
        coupe: row.coupe,
        matiere: row.matiere,
        couleur: aDesTailles ? null : (row.couleurs[0] || null),
        couleurs: aDesTailles ? row.couleurs : [],
        tailles: row.tailles
    };
}

exports.listProduits = async (req, res) => {
    try {
        const result = await pool.query(`${SELECT_PRODUITS} ORDER BY p.id`);

        res.json({
            success: true,
            data: {
                produits: result.rows.map(formatProduit)
            }
        });
    } catch (error) {
        console.error(error.message);
        res.status(500).json({
            success: false,
            message: 'Erreur du serveur'
        });
    }
};

exports.getProduit = async (req, res) => {
    const id = Number(req.params.id);

    if (!Number.isInteger(id) || id <= 0) {
        return res.status(400).json({
            success: false,
            message: 'Identifiant invalide'
        });
    }

    try {
        const result = await pool.query(
            `${SELECT_PRODUITS} WHERE p.id = $1`,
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
                produit: formatProduit(result.rows[0])
            }
        });
    } catch (error) {
        console.error(error.message);
        res.status(500).json({
            success: false,
            message: 'Erreur du serveur'
        });
    }
};
exports.SELECT_PRODUITS = SELECT_PRODUITS;
exports.formatProduit = formatProduit;