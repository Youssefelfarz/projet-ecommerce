const pool = require('../config/db');
const formatUser = require('../utils/formatUser');

exports.getProfil = (req, res) => {
    res.json({
        success: true,
        data: {
            user: formatUser(req.user)
        }
    });
};

exports.updateProfil = async (req, res) => {
    const nom = String(req.body.nom || '').trim();
    const email = String(req.body.email || '').trim().toLowerCase();
    const telephone = String(req.body.telephone || '').trim();
    const adresse = String(req.body.adresse || '').trim();

    if (!nom || nom.length > 150) {
        return res.status(400).json({
            success: false,
            message: 'Nom invalide'
        });
    }

    if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) {
        return res.status(400).json({
            success: false,
            message: 'Email invalide'
        });
    }

    if (telephone.length > 20) {
        return res.status(400).json({
            success: false,
            message: 'Telephone invalide'
        });
    }

    try {
        const result = await pool.query(
            `UPDATE utilisateurs
             SET nom = $1, email = $2, telephone = $3, adresse = $4
             WHERE id = $5
             RETURNING id, nom, email, role, telephone, adresse`,
            [nom, email, telephone || null, adresse || null, req.user.id]
        );

        res.json({
            success: true,
            data: {
                user: formatUser(result.rows[0])
            }
        });
    } catch (error) {
        if (error.code === '23505') {
            return res.status(409).json({
                success: false,
                message: 'Cet email est deja utilise'
            });
        }

        console.error(error.message);
        res.status(500).json({
            success: false,
            message: 'Erreur du serveur'
        });
    }
};