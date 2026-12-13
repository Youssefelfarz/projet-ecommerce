const express = require('express');
const adminCommandeController = require('../controllers/adminCommandeController');
const { authenticate, requireAdmin } = require('../middleware/authMiddleware');

const router = express.Router();

router.use(authenticate, requireAdmin);

router.get('/', adminCommandeController.listCommandes);
router.get('/:id', adminCommandeController.getCommande);
router.patch('/:id/statut', adminCommandeController.modifierStatut);

module.exports = router;