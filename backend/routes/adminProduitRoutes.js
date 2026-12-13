const express = require('express');
const adminProduitController = require('../controllers/adminProduitController');
const { authenticate, requireAdmin } = require('../middleware/authMiddleware');

const router = express.Router();

router.use(authenticate, requireAdmin);

router.post('/', adminProduitController.createProduit);

module.exports = router;