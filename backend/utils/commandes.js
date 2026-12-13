const pool = require('../config/db');

function formatCommande(commande, lignes) {
    return {
        id: String(commande.id),
        userId: String(commande.utilisateur_id),
        client: commande.nom_client,
        telephone: commande.telephone,
        adresse: commande.adresse,
        date: commande.date_commande.toISOString(),
        statut: commande.statut,
        total: Number(commande.total),
        items: lignes.map((ligne) => ({
            lineId: String(ligne.id),
            productId: ligne.produit_id === null ? '' : String(ligne.produit_id),
            productName: ligne.nom_produit,
            unitPrice: Number(ligne.prix_unitaire),
            category: ligne.categorie,
            size: ligne.taille,
            color: ligne.couleur,
            imageAsset: ligne.image_produit,
            printText: ligne.texte_personnalise,
            printImage: ligne.image_personnalisee,
            quantity: ligne.quantite
        }))
    };
}

async function chargerCommandes(condition, params) {
    const commandes = await pool.query(
        `SELECT id, utilisateur_id, nom_client, telephone, adresse,
                date_commande, statut, total
         FROM commandes
         ${condition}
         ORDER BY date_commande DESC, id DESC`,
        params
    );

    if (commandes.rows.length === 0) {
        return [];
    }

    const ids = commandes.rows.map((commande) => commande.id);

    const lignes = await pool.query(
        `SELECT id, commande_id, produit_id, nom_produit, categorie,
                prix_unitaire, quantite, couleur, taille,
                image_produit, texte_personnalise, image_personnalisee
         FROM lignes_commande
         WHERE commande_id = ANY($1::int[])
         ORDER BY id`,
        [ids]
    );

    return commandes.rows.map((commande) =>
        formatCommande(
            commande,
            lignes.rows.filter((ligne) => ligne.commande_id === commande.id)
        )
    );
}

module.exports = { formatCommande, chargerCommandes };