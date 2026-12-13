module.exports = function formatUser(row) {
    return {
        id: String(row.id),
        nom: row.nom,
        email: row.email,
        role: row.role,
        telephone: row.telephone || '',
        adresse: row.adresse || ''
    };
};