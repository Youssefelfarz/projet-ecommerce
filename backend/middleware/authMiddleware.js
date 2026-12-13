const jwt = require('jsonwebtoken');
const pool = require('../config/db');

exports.authenticate = async (req, res, next) => {
    const header = req.headers.authorization || '';
    const [type, token] = header.split(' ');

    if (type !== 'Bearer' || !token) {
        return res.status(401).json({
            success: false,
            message: 'Authentification requise'
        });
    }

    let payload;

    try {
        payload = jwt.verify(token, process.env.JWT_SECRET, {
            algorithms: ['HS256']
        });
    } catch (error) {
        return res.status(401).json({
            success: false,
            message: 'Jeton invalide ou expire'
        });
    }

    try {
        const result = await pool.query(
            `SELECT id, nom, email, role, telephone, adresse
             FROM utilisateurs
             WHERE id = $1`,
            [payload.id]
        );

        if (result.rows.length === 0) {
            return res.status(401).json({
                success: false,
                message: 'Utilisateur introuvable'
            });
        }

        req.user = result.rows[0];
        next();
    } catch (error) {
        console.error(error.message);
        res.status(500).json({
            success: false,
            message: 'Erreur du serveur'
        });
    }
};

exports.requireAdmin = (req, res, next) => {
    if (!req.user || req.user.role !== 'admin') {
        return res.status(403).json({
            success: false,
            message: 'Acces reserve aux administrateurs'
        });
    }

    next();
};