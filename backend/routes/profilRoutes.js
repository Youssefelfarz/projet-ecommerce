const express = require('express');
const profilController = require('../controllers/profilController');
const { authenticate } = require('../middleware/authMiddleware');

const router = express.Router();

router.use(authenticate);

router.get('/', profilController.getProfil);
router.put('/', profilController.updateProfil);

module.exports = router;