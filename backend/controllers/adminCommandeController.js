const pool = require('../config/db');
const { chargerCommandes } = require('../utils/commandes');

const STATUTS = [
    'En attente',
    'En préparation',
    'Expédiée',
    'Livrée',
    'Annulée'
];

function lireId(req) {
    const id = Number(req.params.id);
    return Number.isInteger(id) && id > 0 ? id : null;
}

exports.listCommandes = async (req, res) => {
    const statut = req.query.statut;

    if (statut !== undefined && !STATUTS.includes(statut)) {
        return res.status(400).json({
            success: false,
            message: 'Statut invalide'
        });
    }

    try {
        const commandes = statut === undefined
            ? await chargerCommandes('', [])
            : await chargerCommandes('WHERE statut = $1', [statut]);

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

exports.getCommande = async (req, res) => {
    const id = lireId(req);

    if (!id) {
        return res.status(400).json({
            success: false,
            message: 'Identifiant invalide'
        });
    }

    try {
        const commandes = await chargerCommandes('WHERE id = $1', [id]);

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

exports.modifierStatut = async (req, res) => {
    const id = lireId(req);

    if (!id) {
        return res.status(400).json({
            success: false,
            message: 'Identifiant invalide'
        });
    }

    const statut = String(req.body.statut || '').trim();

    if (!STATUTS.includes(statut)) {
        return res.status(400).json({
            success: false,
            message: 'Statut invalide'
        });
    }

    try {
        const existante = await pool.query(
            'SELECT id FROM commandes WHERE id = $1',
            [id]
        );

        if (existante.rows.length === 0) {
            return res.status(404).json({
                success: false,
                message: 'Commande introuvable'
            });
        }

        await pool.query(
            'SELECT modifier_statut_commande($1, $2)',
            [id, statut]
        );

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