const pool = require('../config/db');
const { chargerCommandes } = require('../utils/commandes');

function lireId(req) {
    const id = Number(req.params.id);
    return Number.isInteger(id) && id > 0 ? id : null;
}

function validerCommande(body, utilisateurId) {
    const client = String(body.client || '').trim();
    const telephone = String(body.telephone || '').trim();
    const adresse = String(body.adresse || '').trim();

    if (!client || client.length > 150) {
        return { error: 'Nom du client invalide' };
    }

    if (!telephone || telephone.length > 20) {
        return { error: 'Telephone invalide' };
    }

    if (!adresse || adresse.length > 500) {
        return { error: 'Adresse invalide' };
    }

    if (!Array.isArray(body.items)
        || body.items.length === 0
        || body.items.length > 50) {
        return { error: 'Panier invalide' };
    }

    const lignes = [];

    for (const item of body.items) {
        if (typeof item !== 'object' || item === null) {
            return { error: 'Panier invalide' };
        }

        const produitId = Number(item.productId);
        const quantite = Number(item.quantity);

        if (!Number.isInteger(produitId) || produitId <= 0) {
            return { error: 'Produit invalide' };
        }

        if (!Number.isInteger(quantite) || quantite <= 0 || quantite > 1000) {
            return { error: 'Quantite invalide' };
        }

        const texte = String(item.printText || '').trim();
        const image = String(item.printImage || '').trim();

        if (texte.length > 500 || image.length > 500) {
            return { error: 'Personnalisation trop longue' };
        }
        const motifImage = new RegExp(
        `^/uploads/personnalisations/${utilisateurId}-[0-9a-f-]{36}\\.(png|jpg|webp)$`
        );

        if (image && !motifImage.test(image)) {
            return { error: 'Image de personnalisation invalide' };
        }

        lignes.push({
            produit_id: produitId,
            quantite,
            couleur: String(item.color || '').trim() || null,
            taille: String(item.size || '').trim() || null,
            texte_personnalise: texte || null,
            image_personnalisee: image || null
        });
    }

    return { value: { client, telephone, adresse, lignes } };
}

exports.createCommande = async (req, res) => {
    if (req.user.role !== 'client') {
        return res.status(403).json({
            success: false,
            message: 'Seuls les clients peuvent passer commande'
        });
    }

    const { error, value } = validerCommande(req.body, req.user.id);

    if (error) {
        return res.status(400).json({
            success: false,
            message: error
        });
    }

    try {
        const result = await pool.query(
            'SELECT creer_commande($1, $2, $3, $4, $5::jsonb) AS id',
            [
                req.user.id,
                value.client,
                value.telephone,
                value.adresse,
                JSON.stringify(value.lignes)
            ]
        );

        const commandes = await chargerCommandes(
            'WHERE id = $1',
            [result.rows[0].id]
        );

        res.status(201).json({
            success: true,
            data: {
                commande: commandes[0]
            }
        });
    } catch (erreur) {
        if (erreur.code === 'P0001') {
            return res.status(400).json({
                success: false,
                message: erreur.message
            });
        }

        console.error(erreur.message);
        res.status(500).json({
            success: false,
            message: 'Erreur du serveur'
        });
    }
};

exports.listMesCommandes = async (req, res) => {
    try {
        const commandes = await chargerCommandes(
            'WHERE utilisateur_id = $1',
            [req.user.id]
        );

        res.json({
            success: true,
            data: { commandes }
        });
    } catch (erreur) {
        console.error(erreur.message);
        res.status(500).json({
            success: false,
            message: 'Erreur du serveur'
        });
    }
};

exports.getMaCommande = async (req, res) => {
    const id = lireId(req);

    if (!id) {
        return res.status(400).json({
            success: false,
            message: 'Identifiant invalide'
        });
    }

    try {
        const commandes = await chargerCommandes(
            'WHERE id = $1 AND utilisateur_id = $2',
            [id, req.user.id]
        );

        if (commandes.length === 0) {
            return res.status(404).json({
                success: false,
                message: 'Commande introuvable'
            });
        }

        res.json({
            success: true,
            data: { commande: commandes[0] }
        });
    } catch (erreur) {
        console.error(erreur.message);
        res.status(500).json({
            success: false,
            message: 'Erreur du serveur'
        });
    }
};

exports.annulerMaCommande = async (req, res) => {
    const id = lireId(req);

    if (!id) {
        return res.status(400).json({
            success: false,
            message: 'Identifiant invalide'
        });
    }

    try {
        const existante = await pool.query(
            'SELECT id FROM commandes WHERE id = $1 AND utilisateur_id = $2',
            [id, req.user.id]
        );

        if (existante.rows.length === 0) {
            return res.status(404).json({
                success: false,
                message: 'Commande introuvable'
            });
        }

        await pool.query('SELECT annuler_commande($1)', [id]);

        const commandes = await chargerCommandes('WHERE id = $1', [id]);

        res.json({
            success: true,
            data: { commande: commandes[0] }
        });
    } catch (erreur) {
        if (erreur.code === 'P0001') {
            return res.status(409).json({
                success: false,
                message: erreur.message
            });
        }

        console.error(erreur.message);
        res.status(500).json({
            success: false,
            message: 'Erreur du serveur'
        });
    }
};