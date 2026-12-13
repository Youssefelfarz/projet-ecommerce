const express = require('express');
const uploadController = require('../controllers/uploadController');
const { authenticate, requireAdmin } = require('../middleware/authMiddleware');
const { recevoirImage } = require('../utils/imageUpload');

const router = express.Router();

router.post(
    '/personnalisation',
    authenticate,
    recevoirImage,
    uploadController.imagePersonnalisation
);

router.post(
    '/produit',
    authenticate,
    requireAdmin,
    recevoirImage,
    uploadController.imageProduit
);

module.exports = router;