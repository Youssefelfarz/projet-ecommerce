const express = require('express');
const commandeController = require('../controllers/commandeController');
const { authenticate } = require('../middleware/authMiddleware');

const router = express.Router();

router.use(authenticate);

router.post('/', commandeController.createCommande);
router.get('/', commandeController.listMesCommandes);
router.get('/:id', commandeController.getMaCommande);
router.post('/:id/annuler', commandeController.annulerMaCommande);

module.exports = router;