const express = require('express');
const cors = require('cors');
require('dotenv').config();
const pool = require('./config/db');
const path = require('path');

const app = express();

app.use(cors());
app.use(express.json());
app.use('/api/auth', require('./routes/authRoutes'));
app.use('/api/produits', require('./routes/produitRoutes'));
app.use('/api/profil', require('./routes/profilRoutes'));
app.use('/api/admin/produits', require('./routes/adminProduitRoutes'));app.use('/api/commandes', require('./routes/commandeRoutes'));
app.use('/api/admin/commandes', require('./routes/adminCommandeRoutes'));
app.use('/api/admin/dashboard', require('./routes/dashboardRoutes'));
app.use(
    '/uploads',
    express.static(path.join(__dirname, 'uploads'), {
        index: false,
        dotfiles: 'deny',
        setHeaders: (res) => {
            res.setHeader('X-Content-Type-Options', 'nosniff');
        }
    })
);
app.use('/api/uploads', require('./routes/uploadRoutes'));


app.get('/api/health', (req, res) => {
    res.json({
        message: 'Backend is running!',
        status: 'OK'
    });
});

app.get('/api/health/db', async (req, res) => {
    try {
        const result = await pool.query(
            'SELECT COUNT(*)::int AS produits FROM produits'
        );
        res.json({
            status: 'OK',
            produits: result.rows[0].produits
        });
    } catch (error) {
        console.error(error.message);
        res.status(500).json({
            status: 'ERROR',
            message: 'Connexion a la base impossible'
        });
    }
});

const PORT = process.env.PORT || 3000;

app.listen(PORT, () => {
    console.log(`Server running on port ${PORT}`);
});
