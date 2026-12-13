const pool = require('../config/db');

const STATUTS = [
    'En attente',
    'En préparation',
    'Expédiée',
    'Livrée',
    'Annulée'
];

const SEUIL_STOCK_FAIBLE = 5;

exports.getDashboard = async (req, res) => {
    try {
        const [parStatut, chiffre, clients, produits, alertes] =
            await Promise.all([
                pool.query(
                    `SELECT statut, COUNT(*)::int AS nombre
                     FROM commandes
                     GROUP BY statut`
                ),
                pool.query(
                    `SELECT COALESCE(SUM(total), 0) AS chiffre_affaires
                     FROM commandes
                     WHERE statut <> $1`,
                    ['Annulée']
                ),
                pool.query(
                    `SELECT COUNT(*)::int AS nombre
                     FROM utilisateurs
                     WHERE role = 'client'`
                ),
                pool.query(
                    'SELECT COUNT(*)::int AS nombre FROM produits'
                ),
                pool.query(
                    `SELECT id, nom, stock, disponible
                     FROM produits
                     WHERE stock <= $1 OR disponible = FALSE
                     ORDER BY stock, id`,
                    [SEUIL_STOCK_FAIBLE]
                )
            ]);

        const commandesParStatut = {};

        STATUTS.forEach((statut) => {
            commandesParStatut[statut] = 0;
        });

        parStatut.rows.forEach((ligne) => {
            commandesParStatut[ligne.statut] = ligne.nombre;
        });

        const totalCommandes = Object.values(commandesParStatut)
            .reduce((somme, nombre) => somme + nombre, 0);

        res.json({
            success: true,
            data: {
                commandesParStatut,
                totalCommandes,
                chiffreAffaires: Number(chiffre.rows[0].chiffre_affaires),
                nombreClients: clients.rows[0].nombre,
                nombreProduits: produits.rows[0].nombre,
                seuilStockFaible: SEUIL_STOCK_FAIBLE,
                produitsASurveiller: alertes.rows.map((ligne) => ({
                    id: ligne.id,
                    nom: ligne.nom,
                    stock: ligne.stock,
                    disponible: ligne.disponible
                }))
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