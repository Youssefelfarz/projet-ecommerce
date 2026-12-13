const multer = require('multer');
const crypto = require('crypto');
const fs = require('fs/promises');
const path = require('path');

const UPLOADS_DIR = path.join(__dirname, '..', 'uploads');
const TAILLE_MAXIMALE = 5 * 1024 * 1024;

const upload = multer({
    storage: multer.memoryStorage(),
    limits: { fileSize: TAILLE_MAXIMALE, files: 1 }
}).single('image');

function detecterType(buffer) {
    const signaturePng = Buffer.from([
        0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a
    ]);

    if (buffer.length >= 8 && buffer.subarray(0, 8).equals(signaturePng)) {
        return 'png';
    }

    if (buffer.length >= 3
        && buffer[0] === 0xff
        && buffer[1] === 0xd8
        && buffer[2] === 0xff) {
        return 'jpg';
    }

    if (buffer.length >= 12
        && buffer.toString('ascii', 0, 4) === 'RIFF'
        && buffer.toString('ascii', 8, 12) === 'WEBP') {
        return 'webp';
    }

    return null;
}

function recevoirImage(req, res, next) {
    upload(req, res, (erreur) => {
        if (erreur) {
            if (erreur.code === 'LIMIT_FILE_SIZE') {
                return res.status(413).json({
                    success: false,
                    message: 'Image trop lourde (5 Mo maximum)'
                });
            }

            return res.status(400).json({
                success: false,
                message: 'Fichier invalide'
            });
        }

        if (!req.file) {
            return res.status(400).json({
                success: false,
                message: 'Image obligatoire (champ image)'
            });
        }

        next();
    });
}

async function enregistrerImage(buffer, dossier, prefixe) {
    const extension = detecterType(buffer);

    if (!extension) {
        return null;
    }

    const nomFichier = `${prefixe}${crypto.randomUUID()}.${extension}`;
    const dossierComplet = path.join(UPLOADS_DIR, dossier);

    await fs.mkdir(dossierComplet, { recursive: true });
    await fs.writeFile(path.join(dossierComplet, nomFichier), buffer);

    return `/uploads/${dossier}/${nomFichier}`;
}

module.exports = { recevoirImage, enregistrerImage };