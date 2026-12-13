const express = require('express');
const produitController = require('../controllers/produitController');

const router = express.Router();

router.get('/', produitController.listProduits);
router.get('/:id', produitController.getProduit);

module.exports = router;