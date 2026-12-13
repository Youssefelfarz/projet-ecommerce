const { enregistrerImage } = require('../utils/imageUpload');

async function repondre(res, buffer, dossier, prefixe) {
    try {
        const chemin = await enregistrerImage(buffer, dossier, prefixe);

        if (!chemin) {
            return res.status(400).json({
                success: false,
                message: 'Format non accepte (PNG, JPEG ou WEBP)'
            });
        }

        res.status(201).json({
            success: true,
            data: { image: chemin }
        });
    } catch (erreur) {
        console.error(erreur.message);
        res.status(500).json({
            success: false,
            message: 'Erreur du serveur'
        });
    }
}

exports.imagePersonnalisation = (req, res) => {
    if (req.user.role !== 'client') {
        return res.status(403).json({
            success: false,
            message: 'Reserve aux clients'
        });
    }

    return repondre(res, req.file.buffer, 'personnalisations', `${req.user.id}-`);
};

exports.imageProduit = (req, res) => {
    return repondre(res, req.file.buffer, 'produits', 'p-');
};