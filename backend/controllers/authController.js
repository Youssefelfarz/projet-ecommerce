const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const pool = require('../config/db');
const DUMMY_HASH = bcrypt.hashSync('mot-de-passe-factice', 10);

function formatUser(row) {
    return {
        id: String(row.id),
        nom: row.nom,
        email: row.email,
        role: row.role,
        telephone: row.telephone || '',
        adresse: row.adresse || ''
    };
}

function createToken(user) {
    return jwt.sign(
        { id: user.id, role: user.role },
        process.env.JWT_SECRET,
        { expiresIn: process.env.JWT_EXPIRES_IN }
    );
}

exports.register = async (req, res) => {
    const nom = String(req.body.nom || '').trim();
    const email = String(req.body.email || '').trim().toLowerCase();
    const motDePasse = String(req.body.motDePasse || '');
    const telephone = String(req.body.telephone || '').trim();
    const adresse = String(req.body.adresse || '').trim();

    if (!nom || !email || !motDePasse) {
        return res.status(400).json({
            success: false,
            message: 'Nom, email et mot de passe obligatoires'
        });
    }

    if (nom.length > 150) {
        return res.status(400).json({
            success: false,
            message: 'Nom trop long'
        });
    }

    if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) {
        return res.status(400).json({
            success: false,
            message: 'Email invalide'
        });
    }

    if (motDePasse.length < 8 || motDePasse.length > 72) {
        return res.status(400).json({
            success: false,
            message: 'Le mot de passe doit contenir entre 8 et 72 caracteres'
        });
    }

    if (telephone.length > 20) {
        return res.status(400).json({
            success: false,
            message: 'Telephone invalide'
        });
    }

    try {
        const hash = await bcrypt.hash(motDePasse, 10);

        const result = await pool.query(
            `INSERT INTO utilisateurs
                (nom, email, mot_de_passe_hash, telephone, adresse)
             VALUES ($1, $2, $3, $4, $5)
             RETURNING id, nom, email, role, telephone, adresse`,
            [nom, email, hash, telephone || null, adresse || null]
        );

        const user = result.rows[0];

        res.status(201).json({
            success: true,
            data: {
                token: createToken(user),
                user: formatUser(user)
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
exports.login = async (req, res) => {
    const email = String(req.body.email || '').trim().toLowerCase();
    const motDePasse = String(req.body.motDePasse || '');

    if (!email || !motDePasse) {
        return res.status(400).json({
            success: false,
            message: 'Email et mot de passe obligatoires'
        });
    }

    try {
        const result = await pool.query(
            `SELECT id, nom, email, role, telephone, adresse,
                    mot_de_passe_hash
             FROM utilisateurs
             WHERE email = $1`,
            [email]
        );

        const user = result.rows[0];
        const hash = user ? user.mot_de_passe_hash : DUMMY_HASH;
        const valide = await bcrypt.compare(motDePasse, hash);

        if (!user || !valide) {
            return res.status(401).json({
                success: false,
                message: 'Email ou mot de passe incorrect'
            });
        }

        res.json({
            success: true,
            data: {
                token: createToken(user),
                user: formatUser(user)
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
exports.me = (req, res) => {
    res.json({
        success: true,
        data: {
            user: formatUser(req.user)
        }
    });
};